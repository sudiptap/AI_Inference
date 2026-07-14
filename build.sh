#!/usr/bin/env bash
# Regenerate HTML + PDF from every Markdown file in the curriculum.
# Requires: pandoc, Google Chrome. Outputs mirror the source tree under exports/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
CSS="$ROOT/assets/style.css"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
PROFILE="$(mktemp -d)"   # isolated Chrome profile so it won't clash with a running instance

command -v pandoc >/dev/null || { echo "pandoc not found"; exit 1; }
[ -x "$CHROME" ] || { echo "Chrome not found at $CHROME"; exit 1; }

find "$ROOT" -name '*.md' -not -path '*/exports/*' | while read -r md; do
  rel="${md#"$ROOT"/}"                       # e.g. modules/00-foundations.md
  title="$(basename "$md" .md)"
  html="$ROOT/exports/html/${rel%.md}.html"
  pdf="$ROOT/exports/pdf/${rel%.md}.pdf"
  mkdir -p "$(dirname "$html")" "$(dirname "$pdf")"

  echo "→ $rel"
  pandoc "$md" -f gfm --standalone --embed-resources \
    --css "$CSS" --metadata title="$title" -o "$html"

  # Chrome headless sometimes writes the PDF but won't exit, blocking the loop.
  # So: run it backgrounded, wait until the PDF size stabilizes, then kill it.
  "$CHROME" --headless --disable-gpu --no-pdf-header-footer \
    --user-data-dir="$PROFILE" --print-to-pdf="$pdf" \
    "file://$html" >/dev/null 2>&1 &
  cpid=$!
  last=-1
  for _ in $(seq 1 60); do
    sz=$(stat -f%z "$pdf" 2>/dev/null || echo 0)
    [ "$sz" -gt 0 ] && [ "$sz" = "$last" ] && break
    last=$sz; sleep 0.4
  done
  kill "$cpid" 2>/dev/null || true; wait "$cpid" 2>/dev/null || true
done

rm -rf "$PROFILE"
echo "Done. HTML → exports/html/  |  PDF → exports/pdf/"
