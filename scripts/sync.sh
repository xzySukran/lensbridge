#!/usr/bin/env bash
# Tarik commit terbaru dari ketiga repo komponen dan catat di repo induk.
#   ./scripts/sync.sh
set -euo pipefail
cd "$(dirname "$0")/.."
git submodule update --init --remote
git add iphone-web download-web system
if git diff --cached --quiet; then
  echo "Semua submodule sudah terbaru."
else
  git commit -m "sync: $(git submodule status | awk '{printf "%s@%s ", $2, substr($1,1,7)}')"
  git push
fi
