#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ARCHIVE="$ROOT/nano-wisp.tar.gz"

tar -czf "$ARCHIVE" \
    --exclude='./.git' \
    --exclude='./LICENSE' \
    --exclude='./nano-wisp.tar.gz' \
    -C "$ROOT" .

echo "Archive created: $ARCHIVE"
