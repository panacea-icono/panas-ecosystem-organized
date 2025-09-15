#!/usr/bin/env bash
set -euo pipefail

SRC="config/credentials/master.env.example"
DST="config/credentials/master.env.template"

if [ ! -f "$SRC" ]; then
  echo "[ERROR] Not found: $SRC" >&2
  exit 1
fi

mkdir -p "$(dirname "$DST")"
awk '
  BEGIN{FS=OFS="="}
  /^[[:space:]]*#/ {print; next}
  /^[[:space:]]*$/ {print; next}
  /^[A-Za-z_][A-Za-z0-9_]*=/ {print $1"="; next}
  {print}
' "$SRC" > "$DST"

echo "[OK] Wrote sanitized template to $DST"

