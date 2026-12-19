#!/usr/bin/env bash
# Trailer chapter 4, THE WIPE (plan/171; b4c.sh's recipe on today's game): level 1 on a fresh save full screen, then
# a sky-blue line sweeps left to right and reveals the same level, seed and player with every node owned underneath
# (tests/clips/tb2_ch4_fresh.gd and tb2_ch4_maxed.gd, from the launch on). Arena Size makes the after's arena hold
# more of the field, so the board changes under the line as well as what is in it. Labels ride the line on the
# caption band (FRESH to its right, EVERY UPGRADE to its left). Writes $MEDIA/raw/tb2_ch4_wipe.mp4.
#
#   MEDIA=/abs/docs/business/media tests/media/beats/tb2_ch4_wipe.sh
#   IN=2.4 W0=4 W1=10 ... the same with other timings
set -euo pipefail
cd "$(dirname "$0")/../../.."
command -v ffmpeg >/dev/null || exec nix develop -c "$0" "$@"

MEDIA=${MEDIA:-docs/business/media}
RAW=$MEDIA/raw
SILK=assets/fonts/silkscreen/Silkscreen-Regular.ttf
BASE=0x0e071b TEXT2=0x92a1b9 CYAN=0x00cdf9  # docs/palette.md: level 1's background (Violet), secondary text, player (sky)
IN=${IN:-2.4}    # into both masters
LEN=${LEN:-6.5}  # a little over the shot's 16 beats (5.85 s)
BEAT=0.365854  # 164 bpm
W0=$(awk "BEGIN { print ${W0:-4} * $BEAT }")   # the wipe starts on beat W0 ...
W1=$(awk "BEGIN { print ${W1:-10} * $BEAT }")  # ... and lands on beat W1
P="clip((t-$W0)/($W1-$W0),0,1)"
X="(1920*$P*$P*(3-2*$P))"  # the line's x, smoothstep eased

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf 'FRESH' >"$tmp/l.txt"
printf 'EVERY UPGRADE' >"$tmp/r.txt"
# The line: a 4 px sky core in a 120 px falloff, so it reads as lit like the game's glow.
magick -size 120x1 'xc:#00cdf9' -alpha set -channel A -fx 'abs(i-60)<2 ? 1 : 0.5*exp(-6*((i-60)/60)^2)' +channel -scale 120x1080! "$tmp/line.png"

lab="fontfile=$SILK:fontsize=48:y=1010-text_h/2"
ffmpeg -v error -y -ss "$IN" -t "$LEN" -i "$RAW/tb2_ch4_fresh.mp4" -ss "$IN" -t "$LEN" -i "$RAW/tb2_ch4_maxed.mp4" \
	-loop 1 -framerate 60 -i "$tmp/line.png" -f lavfi -i "color=c=white:s=1920x1080:r=60" -f lavfi -i "color=c=black:s=1920x1080:r=60" \
	-filter_complex "
[0:v]setpts=PTS-STARTPTS,fps=60[f];
[1:v]setpts=PTS-STARTPTS,fps=60,format=rgba[m];
[4:v][3:v]overlay=x='$X-1920':y=0:eval=frame,format=gray[mask];
[m][mask]alphamerge[mm];
[f][mm]overlay=0:0[w];
[2:v]format=rgba,fade=t=in:st=$W0:d=0.2:alpha=1,fade=t=out:st=$(awk "BEGIN { print $W1 - 0.2 }"):d=0.2:alpha=1[ln];
[w][ln]overlay=x='$X-60':y=0:eval=frame,
drawtext=$lab:textfile=$tmp/l.txt:fontcolor=$TEXT2:x='$X+32':box=1:boxcolor=$BASE:boxborderw=24|96|24|24,
drawtext=$lab:textfile=$tmp/r.txt:fontcolor=$CYAN:x='$X-32-text_w':box=1:boxcolor=$BASE:boxborderw=24,
format=yuv420p[v];
[0:a]asetpts=PTS-STARTPTS,volume='1-$P':eval=frame[fa];
[1:a]asetpts=PTS-STARTPTS,volume='$P':eval=frame[ma];
[fa][ma]amix=inputs=2:normalize=0[a]" \
	-map '[v]' -map '[a]' -t "$LEN" -c:v libx264 -crf 16 -preset medium -pix_fmt yuv420p -r 60 \
	-c:a aac -b:a 192k -ar 48000 -movflags +faststart "$RAW/tb2_ch4_wipe.mp4"
echo "$RAW/tb2_ch4_wipe.mp4"
