#!/usr/bin/env bash
# Trailer chapter 3 held open (plan/174) until 175 records the upgrade spree on 176's web: the backdrop with the
# chapter's name, silent, so main.txt cuts end to end. Writes $MEDIA/raw/tb2_ch3_gap.mp4.
#
#   MEDIA=/abs/docs/business/media tests/media/beats/tb2_ch3_gap.sh
set -euo pipefail
cd "$(dirname "$0")/../../.."
command -v ffmpeg >/dev/null || exec env -u LD_LIBRARY_PATH nix shell nixpkgs#ffmpeg -c "$0" "$@"

RAW=${MEDIA:-docs/business/media}/raw
SILK=assets/fonts/silkscreen/Silkscreen-Regular.ttf
BG=0x0e071b GRID=0x1a1932 TEXT2=0x92a1b9  # docs/palette.md: background, backdrop grid, secondary text
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf 'CHAPTER 3: UPGRADE SPREE' >"$tmp/a.txt"
printf 'TO COME (175)' >"$tmp/b.txt"
ffmpeg -v error -y -f lavfi -i "color=c=$BG:s=1920x1080:r=60,drawgrid=w=48:h=48:t=2:c=$GRID,drawtext=fontfile=$SILK:textfile=$tmp/a.txt:fontsize=64:fontcolor=$TEXT2:x=(w-text_w)/2:y=500-text_h/2,drawtext=fontfile=$SILK:textfile=$tmp/b.txt:fontsize=40:fontcolor=$TEXT2:x=(w-text_w)/2:y=600-text_h/2" \
	-f lavfi -i anullsrc=r=48000:cl=stereo -t 8 -c:v libx264 -crf 16 -preset medium -pix_fmt yuv420p \
	-c:a aac -b:a 192k -movflags +faststart "$RAW/tb2_ch3_gap.mp4"
echo "$RAW/tb2_ch3_gap.mp4"
