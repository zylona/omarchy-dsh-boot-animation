#!/usr/bin/env bash
set -Eeuo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
project_root=$(cd -- "$script_dir/.." && pwd)
input=${1:-"$project_root/assets/harness-splash.webm"}
output=${2:-"$project_root/assets/first-frame.gif"}

command -v ffmpeg >/dev/null || { echo "ffmpeg is required" >&2; exit 1; }
[[ -f "$input" ]] || { echo "Input video not found: $input" >&2; exit 1; }
mkdir -p "$(dirname -- "$output")"

ffmpeg -y -i "$input" \
  -vf 'select=eq(n\,0),scale=1280:720:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=256[p];[s1][p]paletteuse=dither=sierra2_4a' \
  -frames:v 1 "$output" -loglevel error

file "$output"
