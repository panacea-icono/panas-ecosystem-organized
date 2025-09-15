#!/usr/bin/env bash
set -euo pipefail

# Syncs a sanitized ecosystem snapshot into the local clone of the HF Space
# Usage: scripts/huggingface/sync_space_snapshot.sh [SPACE_DIR]

SPACE_DIR="${1:-huggingface-spaces/panacea-icono-sicronizada-automatizada}"
SNAP_DIR="$SPACE_DIR/ecosystem-snapshot"

if [ ! -d "$SPACE_DIR/.git" ]; then
  echo "[ERROR] Space directory not found or not a git repo: $SPACE_DIR" >&2
  exit 1
fi

echo "[INFO] Preparing snapshot in $SNAP_DIR"
mkdir -p "$SNAP_DIR"

# Include top-level docs (adjust list as needed)
DOCS_INCLUDE=(
  'README.md'
  'COMPLETE_ECOSYSTEM_SUMMARY.md'
  'REPOSITORIOS_FINALES_PANACEA.md'
  'HOSTING_CONFIGURATION.md'
  'ECOSYSTEM_COMPLETE_AUDIT_AND_INTEGRATION.md'
  'ECOSYSTEM_INTEGRATION_COMPLETE.md'
  'PANAS_AUTOMATION_ECOSYSTEM.md'
  'PANAS_GOVERNANCE_DAO.md'
  'PANAS_ROADMAP.md'
  'PANAS_WHITEPAPER.md'
  'AUDITORIA_REPOS_FINALES.md'
)
for f in "${DOCS_INCLUDE[@]}"; do
  if [ -f "$f" ]; then
    install -m 0644 "$f" "$SNAP_DIR/" || true
  fi
done

# Copy docs/ tree
rsync -a --delete --exclude='.git/' docs/ "$SNAP_DIR/docs/" 2>/dev/null || true

# Copy config/ but exclude sensitive directories entirely
rsync -a --delete \
  --exclude='.git/' \
  --exclude='credentials/**' \
  --exclude='environments/**' \
  --exclude='**/*token*' \
  --exclude='**/*private*' \
  config/ "$SNAP_DIR/config/" 2>/dev/null || true

# Generate sanitized credentials template from local master.env.example
if [ -f "config/credentials/master.env.example" ]; then
  mkdir -p "$SNAP_DIR/config/credentials"
  awk '
    BEGIN{FS=OFS="="}
    /^[[:space:]]*#/ {print; next}
    /^[[:space:]]*$/ {print; next}
    /^[A-Za-z_][A-Za-z0-9_]*=/ {print $1"="; next}
    {print}
  ' config/credentials/master.env.example > "$SNAP_DIR/config/credentials/master.env.template"
fi

# Copy scripts/ excluding internal automation that may reference secrets
rsync -a --delete --exclude='.git/' --exclude='.codesight/' scripts/ "$SNAP_DIR/scripts/" 2>/dev/null || true

# Create repos index and extract minimal manifests
mkdir -p "$SNAP_DIR/repos-manifests"
{
  echo '# Repos Snapshot Index'
  echo
  echo '| Repo | Path | Git |'
  echo '|------|------|-----|'
  for d in repos/*; do
    [ -d "$d" ] || continue
    name=$(basename "$d")
    if [ -d "$d/.git" ]; then gitflag='✅'; else gitflag='—'; fi
    printf '| %s | %s | %s |\n' "$name" "$d" "$gitflag"

    # Collect lightweight manifests
    outdir="$SNAP_DIR/repos-manifests/$name"
    mkdir -p "$outdir"
    for mf in package.json requirements.txt Dockerfile docker-compose.yml .env.example; do
      if [ -f "$d/$mf" ]; then
        install -m 0644 "$d/$mf" "$outdir/" || true
      fi
    done
  done | sort
} > "$SNAP_DIR/REPOS_INDEX.md"

# About file
cat > "$SNAP_DIR/ABOUT_SNAPSHOT.md" << 'EOF'
Este snapshot evita subir contenido pesado o sensible al Space público.

Incluye documentación principal, configuraciones saneadas, scripts y manifiestos mínimos de cada repo.
Excluidos por tamaño o sensibilidad:
- repos/ (código completo) → reemplazado por REPOS_INDEX.md y repos-manifests/
- audit-results/, panacea-upload/
- datasets/ (potencialmente grande)
- archivos de credenciales reales (.env, keys, tokens)
EOF

# Scrub any accidental token-like strings
if command -v rg >/dev/null 2>&1; then
  # Patterns for common tokens (sanitization only in snapshot)
  PATTERNS='hf_[A-Za-z0-9]+'
  PATTERNS="$PATTERNS|ghp_[A-Za-z0-9]+|github_pat_[A-Za-z0-9_]+"
  PATTERNS="$PATTERNS|dckr_pat_[A-Za-z0-9]+|HRKU-[A-Za-z0-9_-]+"
  PATTERNS="$PATTERNS|[0-9]{8,}:[A-Za-z0-9_-]{20,}" # Telegram-like
  if rg -n --hidden -S -e "$PATTERNS" "$SNAP_DIR"; then
    echo "[WARN] Detected token-like strings; scrubbing placeholders..."
    if command -v gsed >/dev/null 2>&1; then SED=gsed; else SED=sed; fi
    for f in $(rg -l --hidden -S -e "$PATTERNS" "$SNAP_DIR"); do
      $SED -i '' -E "s#hf_[A-Za-z0-9]+#YOUR_HF_TOKEN#g; s#ghp_[A-Za-z0-9]+#YOUR_GH_TOKEN#g; s#github_pat_[A-Za-z0-9_]+#YOUR_GH_PAT#g; s#dckr_pat_[A-Za-z0-9]+#YOUR_DOCKER_PAT#g; s#HRKU-[A-Za-z0-9_-]+#YOUR_HEROKU_TOKEN#g; s#[0-9]{8,}:[A-Za-z0-9_-]{20,}#YOUR_TELEGRAM_BOT_TOKEN#g" "$f" || true
    done
  fi
fi

pushd "$SPACE_DIR" >/dev/null
git add ecosystem-snapshot || true
git commit -m "Sync: refresh ecosystem-snapshot (sanitized)" || true
git push
popd >/dev/null

echo "[OK] Snapshot synced to $SPACE_DIR"
