#!/usr/bin/env bash
# Generates every figure PDF (vector, scalable) from its TikZ .tex source in this folder.
# Output: ../figures/uml/<name>.pdf   Usage: bash Documentation/Architecture/diagrams/build-diagrams.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/../figures/uml"
mkdir -p "$OUT"
TMP="$(mktemp -d)"
for f in "$HERE"/*.tex; do
  n="$(basename "$f" .tex)"
  pdflatex -interaction=nonstopmode -halt-on-error -output-directory "$TMP" "$f" >"$TMP/$n.out" 2>&1 \
    || { echo "FAILED: $n"; tail -20 "$TMP/$n.out"; exit 1; }
  cp "$TMP/$n.pdf" "$OUT/$n.pdf"
  echo "built figures/uml/$n.pdf"
done
rm -rf "$TMP"
