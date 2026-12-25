#!/usr/bin/env bash
# Fetches the site's own media and makes small copies for the drafts.
# Usage: bash drafts/innovate/assets.sh   (needs curl, ffmpeg, node)
set -euo pipefail
cd "$(dirname "$0")"
out="$PWD/assets"
r2="https://assets.joshmu.dev/sites/joshmu-dev-website"
tmp="$(mktemp -d)"
mkdir -p "$out"

clip() { # source name start seconds crf
  curl -fsS -o "$tmp/$2.mp4" "$r2/videos/$1.mp4"
  ffmpeg -v error -y -ss "$3" -t "$4" -i "$tmp/$2.mp4" -an -vf "scale=720:-2,fps=15" \
    -c:v libx264 -profile:v main -crf "$5" -preset veryslow -pix_fmt yuv420p -movflags +faststart "$out/$2.mp4"
}
still() { # source name width
  curl -fsS -o "$tmp/$2.webp" "$r2/images/$1.webp"
  ffmpeg -v error -y -i "$tmp/$2.webp" -vf "scale=$3:-1" -q:v 78 "$out/$2.webp"
}
font() { # query name
  curl -fsS -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 Chrome/140.0.0.0 Safari/537.36" \
    "https://fonts.googleapis.com/css2?family=$1" -o "$tmp/$2.css"
  curl -fsS -o "$out/$2.woff2" "$(node -e 'const s=require("fs").readFileSync(process.argv[1],"utf8");console.log(s.match(/\/\* latin \*\/[^]*?url\((.*?)\)/)[1])' "$tmp/$2.css")"
}

pids=""
bg() { "$@" & pids="$pids $!"; }
bg clip videonote videonote 0 10 30
bg clip joshmu-dance-website dance 0 14 32
bg clip aid-online aid 2 26 30
bg still videonote-hero videonote 1100
bg still joshmu-hero dance 1600
bg still aidOnline-hero aid 1100
bg font "Archivo:wdth,wght@62..125,100..900" archivo
bg font "Newsreader:opsz,wght@6..72,300..700" newsreader
bg ffmpeg -v error -y -i ../../public/assets/avatar.jpg -q:v 82 "$out/avatar.webp"
for pid in $pids; do wait "$pid"; done

curl -fsS https://joshmu.dev/api/github |
  node -e 'process.stdout.write(JSON.parse(require("fs").readFileSync(0,"utf8")).map((d)=>d.grade).join(""))' >"$out/grades.txt"
ls -l "$out"
