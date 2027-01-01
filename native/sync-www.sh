#!/usr/bin/env bash
# Refresh native/www/ from the master web build (repo root = hiroshima-kokusai/repo/).
# MIKATA flight checklist A3: copy EVERY file index.html loads.
# Exclusions (Capacitor does not use them): sw.js, manifest.webmanifest.
# Abort if any source file is missing — never build with a silent gap.
# SRC is the parent of this native/ dir INSIDE the repo (no repo-external refs).
set -euo pipefail
APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
NATIVE_DIR="$(cd "$(dirname "$0")" && pwd)"
WWW_DIR="$NATIVE_DIR/www"
SRC="$APP_DIR"
FILES=(
  index.html terms.html privacy.html firebase-config.js
  categories.js courses-light.js courses-rich-1.js plan-meta.js
  splash.jpg
  map-higashihiroshima.jpg map-kure.jpg
)
missing=0
for f in "${FILES[@]}"; do
  if [ ! -f "$SRC/$f" ]; then echo "MISSING: $SRC/$f" >&2; missing=1; fi
done
if [ ! -d "$SRC/icons" ]; then echo "MISSING: $SRC/icons/" >&2; missing=1; fi
if [ "$missing" -ne 0 ]; then
  echo "sync-www: source assets incomplete; aborting" >&2
  exit 1
fi
rm -rf "$WWW_DIR"
mkdir -p "$WWW_DIR/icons"
for f in "${FILES[@]}"; do cp "$SRC/$f" "$WWW_DIR/$f"; done
for i in icon-180.png icon-192.png icon-512.png; do
  cp "$SRC/icons/$i" "$WWW_DIR/icons/$i"
done
echo "www/ refreshed from $SRC:"
ls "$WWW_DIR" "$WWW_DIR/icons"
md5sum "$WWW_DIR/index.html" 2>/dev/null || md5 "$WWW_DIR/index.html"
