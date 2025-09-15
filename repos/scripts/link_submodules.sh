#!/usr/bin/env bash
set -euo pipefail

# === Configurable ===
TARGET_ROOT="repos"   # dónde viven los submódulos dentro del super-repo

# === Tu lista de repos (puedes editar/añadir aquí o pasar por args) ===
REPOSITORIES=(
  "https://github.com/https-panacea-icono-org/Panas-atable-token-app-index"
  "https://github.com/https-panacea-icono-org/GPT-MAESTRO-PANACEA"
  "https://github.com/https-panacea-icono-org/HUGGING_FACE"
  "https://github.com/https-panacea-icono-org/modelos_civitai"
)

# === Helpers ===
trim_url () {
  # quita comillas, espacios y punto final colgando
  local s="${1//\"/}"
  s="${s//\'/}"
  s="${s//  / }"
  s="${s## }"; s="${s%% }"
  s="${s%%.}"
  echo "$s"
}

derive_dirname () {
  # toma el nombre del repo del path final de la URL, normalizado
  # ej: https://github.com/org/Nombre-Repo.git -> nombre-repo
  local url="$1"
  local base="${url##*/}"     # Nombre-Repo(.git)
  base="${base%%.git}"        # Nombre-Repo
  # normaliza a kebab por si vienen mayúsculas/espacios raros
  base="$(echo "$base" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9._-]+/-/g')"
  echo "$base"
}

ensure_clean_index () {
  if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "⚠️  Hay cambios sin commit en la raíz. Hago un commit de checkpoint..."
    git add -A
    git commit -m "chore: checkpoint before linking submodules $(date +%F_%H%M%S)" || true
  fi
}

is_gitlink () {
  # retorna 0 si el path está indexado como submódulo (modo 160000)
  local p="$1"
  git ls-files -s -- "$p" 2>/dev/null | awk '$1==160000{ok=1} END{exit ok?0:1}'
}

to_submodule () {
  local url="$1"
  local dest="$2"

  # 0) Verificación rápida de alcance
  if ! git ls-remote "$url" >/dev/null 2>&1; then
    echo "⚠️  No pude acceder a: $url  (¿URL privada o mal escrita?)"
  fi

  # 1) Si es repo embebido (tiene .git dentro), convertirlo a submódulo
  if [ -d "$dest/.git" ]; then
    echo "🔁 Convirtiendo repo embebido en submódulo: $dest"
    git rm --cached -r -- "$dest" || true
    rm -rf ".git/modules/$dest" 2>/dev/null || true
    # retirar control de versiones interno pero conservar archivos
    rm -rf "$dest/.git"
  fi

  # 2) Si quedó como gitlink pero .gitmodules no mapea, limpiar
  if is_gitlink "$dest" && [ ! -f .gitmodules ]; then
    echo "🧹 Limpieza de gitlink huérfano (sin .gitmodules): $dest"
    git rm --cached -r -- "$dest" || true
    rm -rf ".git/modules/$dest" 2>/dev/null || true
  fi

  # 3) Si .gitmodules ya tiene entrada pero con otra URL, actualizarla
  if [ -f .gitmodules ] && git config -f .gitmodules --get-regexp "submodule\.$dest\.url" >/dev/null 2>&1; then
    old=$(git config -f .gitmodules "submodule.$dest.url" || true)
    if [ "${old:-}" != "$url" ]; then
      echo "♻️  Actualizando URL de submódulo $dest"
      git submodule set-url "$dest" "$url" || true
      git add .gitmodules
    fi
  fi

  # 4) Si todavía no es submódulo, crearlo
  if ! is_gitlink "$dest"; then
    echo "➕ git submodule add -f $url $dest"
    mkdir -p "$(dirname "$dest")"
    git submodule add -f "$url" "$dest"
  else
    echo "✅ Ya es submódulo: $dest"
  fi

  # 5) Inicializar/actualizar contenido
  echo "🔽 Inicializando/actualizando $dest"
  git submodule update --init --recursive "$dest"

  # 6) Asegurar staging de .gitmodules + puntero
  git add .gitmodules "$dest" || true
}

main () {
  ensure_clean_index
  mkdir -p "$TARGET_ROOT"

  for raw in "${REPOSITORIES[@]}"; do
    url="$(trim_url "$raw")"
    if [[ ! "$url" =~ ^https?://github\.com/[^/]+/[^/]+$ ]] && [[ ! "$url" =~ ^https?://github\.com/[^/]+/[^/]+\.git$ ]]; then
      echo "⚠️  URL sospechosa: '$raw' → '$url' (revísala por favor)"
    fi

    name="$(derive_dirname "$url")"
    dest="$TARGET_ROOT/$name"
    echo -e "\n=== Procesando ===\nURL:  $url\nDest: $dest\n"

    # Si existe carpeta vacía, bien. Si existe con contenido no repo, se mantiene.
    # Si existía como repo embebido, to_submodule lo convierte.
    to_submodule "$url" "$dest"
  done

  # Commit único de la tanda (si hay cambios)
  if ! git diff --cached --quiet; then
    git commit -m "chore: link/update submodules $(date +%F_%H%M%S)"
  else
    echo "🤷 No hubo cambios que commitear en el super-repo."
  fi

  echo "✨ Listo. Recuerda: git push origin main"
}

main "$@"
