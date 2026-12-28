#!/usr/bin/env bash
# Draws the two films again and writes them to theme/petals/. Needs electron, and ffmpeg with libsvtav1. A small window opens while it works.
#   tools/petals/render.sh [all|gust|dance|river|dream] [SECONDS]     all needs 60, the others 36
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; out="$here/../../theme/petals"; look="${1:-all}"; secs="${2:-60}"
# Full range from start to end: otherwise black becomes dark grey, and a veil lies over the whole window.
full='scale=in_range=full:out_range=full,format=yuv420p,setparams=range=pc:colorspace=bt709:color_primaries=bt709:color_trc=iec61966-2-1'
job="$(python3 -c '
import json, sys
here, look, secs, out, full = sys.argv[1:]
film = lambda name: ["-c:v", "libsvtav1", "-preset", "7", "-crf", "39", "-svtav1-params", "tune=0:keyint=-1:fast-decode=1", "-loop", "0", "-f", "avif", f"{out}/{name}.avif"]
graph = f"[0:v]split[a][b];[a]extractplanes=r,{full}[c];[b]extractplanes=g,scale=960:540:flags=area:in_range=full:out_range=full,{full}[d]"
cmd = ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", "1920x1080", "-r", "24", "-i", "-", "-filter_complex", graph, "-map", "[c]"] + film("petals") + ["-map", "[d]"] + film("dust")
print(json.dumps(dict(dir=here, look=look, T=int(secs), fps=24, seed=3, w=1920, h=1080, cmd=cmd)))
' "$here" "$look" "$secs" "$out" "$full")"
PETALS="$job" "${ELECTRON:-electron}" ${ELECTRON_FLAGS:-} "$here"
