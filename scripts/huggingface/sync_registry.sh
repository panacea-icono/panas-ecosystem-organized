#!/usr/bin/env bash
set -euo pipefail

SPACE_DIR="${1:-huggingface-spaces/panacea-icono-sicronizada-automatizada}"
SRC_JSON="config/resources/RESOURCE_REGISTRY.json"
DST_JSON="$SPACE_DIR/ecosystem-snapshot/registry/registry.json"

if [ ! -f "$SRC_JSON" ]; then
  echo "[ERROR] Not found: $SRC_JSON" >&2
  exit 1
fi

mkdir -p "$(dirname "$DST_JSON")"
install -m 0644 "$SRC_JSON" "$DST_JSON"

pushd "$SPACE_DIR" >/dev/null
git add ecosystem-snapshot/registry/registry.json || true
git commit -m "Sync: update registry (RESOURCE_REGISTRY.json)" || true
git push
popd >/dev/null

echo "[OK] Registry synced to $DST_JSON"

