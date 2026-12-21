#!/usr/bin/env bash
# Short-form pieces cut from the recorded masters in $MEDIA/raw (see docs/business/demo-release.md item 27):
#
#   tests/media/shorts.sh [vertical|loop|gif|web ...]    all four when no argument is given
#
#   vertical   $MEDIA/video/vertical_<n>.mp4   1080x1920, 10 to 15 s, with sound: the game full width in the middle,
#              a hook line above it and the title/CTA zone below it (empty unless TITLE or CTA is set)
#   loop       $MEDIA/video/loop_6s.mp4        1920x1080, 6 s, silent; its last second crossfades into its first
#   gif        $MEDIA/gif/*.gif                email, web_fill, fresh_vs_maxed and one per mechanic, each under 5 MB
#   web        $MEDIA/video/web_fill_fast.mp4  the web filling in, 55.7 s sped up to 15 s, silent
#
# MEDIA   the media folder; by default this checkout's docs/business/media
# TITLE   the game's name, drawn in each vertical's bottom zone; empty (the default) draws nothing. The name is not
#         final, so no asset carries one until it is: after the rename, TITLE="..." tests/media/shorts.sh vertical
# CTA     a line under the title, such as "WISHLIST NOW"; empty by default
#
# The game is rendered on llvmpipe for now; rerecord the masters on a real GPU and rerun this to remake everything.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
# ffmpeg is in the dev shell after the Rig step; until then take it from nixpkgs. Inside the dev shell its
# LD_LIBRARY_PATH breaks nixpkgs' ffmpeg, hence the env -u.
command -v ffmpeg >/dev/null || exec nix shell nixpkgs#ffmpeg -c env -u LD_LIBRARY_PATH bash "$0" "$@"

MEDIA=${MEDIA:-$root/docs/business/media}
TITLE=${TITLE:-}
CTA=${CTA:-}
raw=$MEDIA/raw video=$MEDIA/video gif=$MEDIA/gif
mkdir -p "$video" "$gif"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

jersey=$root/assets/fonts/jersey10/Jersey10-Regular.ttf
chakra=$root/assets/fonts/chakrapetch/ChakraPetch-SemiBold.ttf
# docs/palette.md: the base, primary text, secondary text, coins and the player's cyan
base=0x0e071b text=0xc7cfdd dim=0x92a1b9 gold=0xffc825 cyan=0x0cf1ff

ff() { ffmpeg -nostdin -hide_banner -loglevel error -y "$@"; }
mp4=(-c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -movflags +faststart)

# drawtext reads each line from a file, so commas, colons and quotes need no escaping.
# text <words> <font> <size> <colour> <y of the line's centre>
text() {
	local f=$tmp/$(printf '%s' "$1" | md5sum | cut -c1-12)
	printf '%s' "$1" >"$f"
	printf "drawtext=textfile=%s:fontfile=%s:fontsize=%s:fontcolor=%s:x=(w-text_w)/2:y=%s-text_h/2" "$f" "$2" "$3" "$4" "$5"
}

# The bottom zone of a vertical: the title and the CTA centred at y <title y> and <cta y> (1440 and 1580 by
# default), drawn only when set.
# The zone runs from the game's bottom edge (y 1264) to 1920; keep the title inside x 90..990 and above y 1700,
# where TikTok and Reels lay their caption and buttons.
title_zone() {
	local f=null
	[[ -n $TITLE ]] && f=$(text "$TITLE" "$jersey" 149 "$cyan" "${1:-1440}")
	[[ -n $CTA ]] && f="$f,$(text "$CTA" "$chakra" 48 "$text" "${2:-1580}")"
	printf '%s' "$f"
}

# vertical <n> <clip> <start> <length> <hook line> <gold line> [seconds to hold the last frame]
vertical() {
	local out=$video/vertical_$1.mp4 hold=${7:-0}
	local len=$(awk "BEGIN{print $4 + $hold}")
	ff -ss "$3" -t "$4" -i "$raw/$2.mp4" -filter_complex "
		[0:v]scale=1080:608:flags=lanczos,tpad=stop_mode=clone:stop_duration=$hold,
			pad=1080:1920:0:656:color=$base,
			$(text "$5" "$jersey" 93 "$text" 420),
			$(text "$6" "$jersey" 93 "$gold" 530),
			$(title_zone)[v];
		[0:a]apad,atrim=0:$len,afade=t=out:st=$(awk "BEGIN{print $len - 0.5}"):d=0.5[a]" \
		-map '[v]' -map '[a]' -r 60 "${mp4[@]}" -c:a aac -b:a 192k -t "$len" "$out"
	echo "$out"
}

# Early upgrades above, every node owned below: the same level, seed and layout (fresh_l2 and maxed_l2), with
# the maxed half's sound.
vertical_stacked() {
	local out=$video/vertical_$1.mp4
	ff -i "$raw/fresh_l2.mp4" -i "$raw/maxed_l2.mp4" -filter_complex "
		[0:v]scale=1080:608:flags=lanczos[a];
		[1:v]scale=1080:608:flags=lanczos[b];
		[a]pad=1080:1920:0:260:color=$base[pa];
		[pa][b]overlay=0:940,
			$(text "SAME LEVEL. SAME SEED." "$jersey" 75 "$text" 110),
			$(text "EARLY UPGRADES" "$chakra" 40 "$dim" 230),
			$(text "EVERY NODE OWNED" "$chakra" 40 "$text" 910),
			$(title_zone 1620 1720)[v];
		[1:a]afade=t=out:st=9.5:d=0.5[a]" \
		-map '[v]' -map '[a]' -t 10 -r 60 "${mp4[@]}" -c:a aac -b:a 192k "$out"
	echo "$out"
}

# The GIF palette: 64 colours and no dither. The CRT's grain changes every pixel every frame, so dithering or more
# colours cost more than they show; at 640 px and 20 fps a busy 5 s comes to about 4 MB.
pal="split[c][d];[c]palettegen=max_colors=64[p];[d][p]paletteuse=dither=none:diff_mode=rectangle"
size() { local kb=$(($(stat -c %s "$1") / 1024)); echo "$1 $kb KB"; ((kb < 5000)) || echo "  over 5 MB: lower its fps, width or length" >&2; }

# gif <name> <clip> <start> <length> <width> <fps> [extra filters first, such as a speed-up]
gif() {
	ff -ss "$3" -t "$4" -i "$raw/$2.mp4" -filter_complex "[0:v]${7:+$7,}fps=$6,scale=$5:-1:flags=lanczos,$pal" "$gif/$1.gif"
	size "$gif/$1.gif"
}

(($#)) || set -- vertical loop gif web
for job in "$@"; do case $job in
vertical)
	vertical 1 cash_out_l3 1.5 12 "EVERY UPGRADE MAXED" "34,542 COINS, ONE COMBO"
	vertical 2 l3_chaos 0 10 "DOZENS OF BALLS" "x48 COMBO, 62,016 COINS"
	vertical_stacked 3
	vertical 4 first_clear 0 9 "LAST BRICKS ON LEVEL 3" "21,955 COINS + 5 KEYS" 1.5
	;;
loop)
	# 7 s of l3_chaos from 3 s in; the last second fades into the first, so frame 6 s is frame 0 again.
	# ponytail: a crossfade, so the HUD's numbers and the bricks blend for a second; a true loop needs a clip
	# recorded to start and end on the same board.
	ff -ss 3 -t 7 -i "$raw/l3_chaos.mp4" -filter_complex "
		[0:v]split[m][h];
		[m]trim=1:7,setpts=PTS-STARTPTS[main];
		[h]trim=0:1,setpts=PTS-STARTPTS[head];
		[main][head]xfade=transition=fade:duration=1:offset=5[v]" \
		-map '[v]' -an -r 60 "${mp4[@]}" "$video/loop_6s.mp4"
	echo "$video/loop_6s.mp4"
	;;
gif)
	gif email cash_out_l3 5.5 5 640 20
	gif web_fill web_fill 0 55.7 640 20 "setpts=PTS/4"
	gif black_hole black_hole_release 0 5.5 640 20
	gif splitter splitter 0.5 6 640 20
	gif wormhole wormhole 1.5 5.5 640 20
	# Two 400 px halves with a label strip above each.
	ff -t 8 -i "$raw/fresh_l2.mp4" -t 8 -i "$raw/maxed_l2.mp4" -filter_complex "
		[0:v]fps=20,scale=400:-1:flags=lanczos,pad=400:261:0:36:color=$base,
			$(text "EARLY UPGRADES" "$chakra" 22 "$dim" 18)[a];
		[1:v]fps=20,scale=400:-1:flags=lanczos,pad=400:261:0:36:color=$base,
			$(text "EVERY NODE OWNED" "$chakra" 22 "$text" 18)[b];
		[a][b]hstack,$pal" "$gif/fresh_vs_maxed.gif"
	size "$gif/fresh_vs_maxed.gif"
	;;
web)
	ff -i "$raw/web_fill.mp4" -vf "setpts=PTS/3.72" -an -r 60 "${mp4[@]}" "$video/web_fill_fast.mp4"
	echo "$video/web_fill_fast.mp4"
	;;
*) echo "unknown job: $job" >&2; exit 1 ;;
esac; done
