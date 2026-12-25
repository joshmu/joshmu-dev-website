#!/usr/bin/env bash
# Prepares what the drafts need: media from the first round, one three.js bundle, a font and 3D letters.
# Usage: bash drafts/innovate-three/assets.sh
set -euo pipefail
cd "$(dirname "$0")"
root="$(cd ../.. && pwd)"
out="$PWD/assets"
mkdir -p "$out"
[ -f ../innovate/assets/grades.txt ] || bash ../innovate/assets.sh
cp ../innovate/assets/*.mp4 ../innovate/assets/*.webp ../innovate/assets/grades.txt "$out/"

esbuild="$(find "$root/node_modules/.pnpm" -path '*esbuild@*/node_modules/esbuild/bin/esbuild' | sort | tail -1)"
"$esbuild" three-entry.js --bundle --minify --format=iife --global-name=THREE --legal-comments=none --log-level=error --outfile="$out/three.js"

css="$(curl -fsS -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 Chrome/140.0.0.0 Safari/537.36" "https://fonts.googleapis.com/css2?family=Inter:wght@100..900")"
url="$(node -e 'console.log(process.argv[1].match(/\/\* latin \*\/[^]*?url\((.*?)\)/)[1])' "$css")"
curl -fsS -o "$out/inter.woff2" "$url"

# 3D letters: Inter ExtraBold outlines in three.js typeface format, only the glyphs the site uses
tmp="$(mktemp -d)"
ttf="$(curl -fsS "https://fonts.googleapis.com/css2?family=Inter:wght@800" | sed -n 's/.*url(\([^)]*\)).*/\1/p' | head -1)"
curl -fsS -o "$tmp/inter.ttf" "$ttf"
curl -fsS "$(npm view opentype.js@1.3.4 dist.tarball)" | tar -xz -C "$tmp"
node letters.cjs "$tmp/package/dist/opentype.js" "$tmp/inter.ttf" >"$out/letters.json"
ls -l "$out"
