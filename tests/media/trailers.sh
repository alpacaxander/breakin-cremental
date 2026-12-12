#!/usr/bin/env bash
# The trailer cuts (docs/demo-release.md, item 27), cut from the recorded masters in $MEDIA/raw/ (tests/run.sh clip)
# into $MEDIA/video/, all 1920 x 1080 at 60 fps, H.264 CRF 16 with AAC:
#   trailer_main      ~70 s: a cold open on a cash-out, the web filling in, Setup -> play -> cash-out, the mechanics,
#                     escalation (fresh against maxed, the three levels, a first clear), the end card
#   trailer_teaser    ~16 s: the same story in ten bars
#   trailer_gameplay  ~2:50: mostly uncut play in the order a player meets it, then the end card
#
#   tests/media/trailers.sh [main|teaser|gameplay ...]     all three by default
#   TITLE="Some Name" tests/media/trailers.sh              draws the title on the end card in Jersey 10
#   MEDIA=/abs/path/docs/business/media tests/media/trailers.sh    from a worktree, point it at the main checkout's
#   CUT=b1 SHOTS=list.txt [OUT=dir] tests/media/trailers.sh shots   any shot list (format below), cut as main to $OUT/trailer_b1.mp4
#
# The name is not final, so TITLE is empty by default and the end card leaves its title zone blank (TITLE_ZONE below,
# 1200 x 320 px above "FREE DEMO"); re-run with TITLE set after the rename. No shot shows the main menu, which carries
# the placeholder title.
#
# A cut is a list of shots, one per line: master|in (s)|length in beats|speed|music layers|caption
#   master   a file in raw/ without .mp4; a+b puts two masters side by side (caption "left / right" labels them);
#            card is the end card
#   length   in beats of the cut's music, so every cut lands on a beat (gameplay runs at 60 bpm: a beat is a second)
#   speed    1 for real time; above 1 the shot is sped up and its own sound muted
#   layers   which music stems play under the shot: b h d l = the level's bed, hat, drums and lead,
#            1 2 3 4 = the Firestorm heat (arp, arp_high, fire_front, near_blaze), - = none.
#            The card also plays the Jackpot payoff (MELTDOWN). See assets/audio/music/manifest.json.
#   caption  a label on a band at the bottom centre, over the HUD's legend; empty for none
#
# The masters carry the game's own sound, its music included, so CLIP sets how far they sit under the bed.
# The mix goes through a limiter at LIMIT (-2.6 dBFS) and the script fails if the encoded true peak is over -1 dBTP.
set -euo pipefail
cd "$(dirname "$0")/../.."
# ponytail: ffmpeg joins the dev shell with the clip harness (media/rig); until then borrow it from nixpkgs.
if ! command -v ffmpeg >/dev/null; then
	exec env -u LD_LIBRARY_PATH nix shell nixpkgs#ffmpeg -c "$0" "$@"
fi

MEDIA=${MEDIA:-docs/business/media}
TITLE=${TITLE:-}
RAW=$MEDIA/raw
OUT=${OUT:-$MEDIA/video}
MUSIC=assets/audio/music
JERSEY=assets/fonts/jersey10/Jersey10-Regular.ttf
SILK=assets/fonts/silkscreen/Silkscreen-Regular.ttf
LIMIT=0.74  # -2.6 dBFS; AAC adds a little on top
TITLE_ZONE=(360 180 1200 320)  # x y w h of the end card's title, in 1080p pixels
# Palette (docs/palette.md): background, backdrop grid, primary and secondary text, player cyan, coins gold.
BG=0x0e071b GRID=0x1a1932 TEXT=0xc7cfdd TEXT2=0x92a1b9 CYAN=0x0cf1ff GOLD=0xffc825

MAIN='l3_chaos|2.0|20|1|bhdl123|
web_fill|0|16|9.5|bh|UPGRADE
setup_drag|1.3|8|1|bh|PLACE
launch|1.6|8|1|bhd|LAUNCH
level_columns|3.6|8|1|bhdl|BREAK
gold_break|1.4|12|1|bhdl1|CASH OUT
pierce|1.2|4|1|bhdl1|PIERCE
catch|2.6|4|1|bhdl1|CATCH
cannon|0.8|4|1|bhdl1|CANNON
valve|4.6|4|1|bhdl1|VALVE
black_hole_release|2.6|4|1|bhdl1|BLACK HOLE
wormhole|4.4|4|1|bhdl1|WORMHOLE
splitter|3.8|4|1|bhdl1|SPLITTER
booster|1.0|4|1|bhdl1|BOOSTER
shockwave|2.2|4|1|bhdl1|SHOCKWAVE
rear_paddle|1.3|4|1|bhdl1|REAR PADDLE
fresh_l2+maxed_l2|2.5|16|1|bhdl12|FRESH / EVERY UPGRADE
level_columns|0.3|8|1|bhdl123|COLUMNS
level_pairs|2.5|8|1|bhdl123|PAIRS
level_checkerboard|3.5|8|1|bhdl123|CHECKERBOARD
cash_out_l3|2.5|8|1|bhdl1234|
first_clear|2.0|8|1|bhdl1234|
first_clear|4.927|8|1|bh|
card|0|16|1|b|'

TEASER='l3_chaos|2.0|12|1|bhdl123|
shockwave|2.2|4|1|bhdl12|
splitter|3.8|4|1|bhdl12|
web_fill|0|4|34|bh|
maxed_l2|3.0|8|1|bhdl1234|
card|0|8|1|b|'

GAMEPLAY='setup_drag|0|6|1|-|
setup_brick|0|5.4|1|-|
paddle_return|0|6|1|-|
level_columns|0|9|1|-|
retry|0|11.7|1|-|
web_buy|0|6|1|-|
web_key|0|6|1|-|
launch|0|5.9|1|-|
level_pairs|0|9|1|-|
ability_pick|0|9|1|-|
fresh_l2|0|10|1|-|
timer_summary|0|9.5|1|-|
web_fill|0|27.8|2|bh|2X SPEED
level_checkerboard|0|8|1|-|
cash_out_l3|0|15.2|1|-|
first_clear|0|9|1|-|
l3_chaos|0|10|1|-|
card|0|6|1|b|'

calc() { awk "BEGIN { printf \"%.6f\", $* }"; }

# A caption at the bottom centre: a band over the HUD's legend (the level name and the score at the sides stay
# visible), then the text. Prints the ,filters for $1 (a text file), or nothing. On the web ($2 = web_...) the band
# stays narrower, clear of the side panel's PLAY LEVEL button.
caption() {
	[[ -s $1 ]] || return 0
	local band="x=400:y=966:w=1120:h=88"
	[[ $2 == web_* ]] && band="x=580:y=966:w=760:h=88"
	printf ',drawbox=%s:color=%s:t=fill,drawtext=fontfile=%s:textfile=%s:fontsize=48:fontcolor=%s:x=(w-text_w)/2:y=1010-text_h/2' \
		"$band" "$BG" "$SILK" "$1" "$CYAN"
}

# The end card: flat, the backdrop grid, the title zone (empty unless TITLE), FREE DEMO and a Wishlist button.
card_filter() {
	local tmp=$1 f
	f="color=c=$BG:s=1920x1080:r=60,drawgrid=w=48:h=48:t=2:c=$GRID"
	if [[ -n $TITLE ]]; then
		printf '%s' "$TITLE" >"$tmp/title.txt"
		local x=${TITLE_ZONE[0]} y=${TITLE_ZONE[1]} w=${TITLE_ZONE[2]} h=${TITLE_ZONE[3]} size
		# ponytail: Jersey 10 runs ~0.4 em a character, so a long title shrinks to fit the zone by its length; set
		# TITLE_SIZE to override if a name with many wide or narrow letters misses.
		size=${TITLE_SIZE:-$(awk -v n=${#TITLE} -v w="$w" 'BEGIN { s = int(w / (0.41 * n) / 28) * 28; print (s > 224 ? 224 : s) }')}
		f+=",drawtext=fontfile=$JERSEY:textfile=$tmp/title.txt:fontsize=$size:fontcolor=$TEXT:x=$x+($w-text_w)/2:y=$y+($h-text_h)/2"
	fi
	printf 'FREE DEMO' >"$tmp/demo.txt"
	printf 'WISHLIST ON STEAM' >"$tmp/wish.txt"
	f+=",drawtext=fontfile=$JERSEY:textfile=$tmp/demo.txt:fontsize=112:fontcolor=$GOLD:x=(w-text_w)/2:y=610-text_h/2"
	f+=",drawbox=x=600:y=724:w=720:h=104:color=$CYAN:t=fill"
	f+=",drawtext=fontfile=$JERSEY:textfile=$tmp/wish.txt:fontsize=56:fontcolor=$BG:x=(w-text_w)/2:y=776-text_h/2"
	printf '%s' "$f"
}

# Cut $1 (main, teaser or gameplay) from its shot list $2, over level $3's music at $4 bpm, the masters' sound at $5.
cut() {
	local name=$1 shots=$2 level=$3 bpm=$4 clip=$5
	local tmp; tmp=$(mktemp -d)
	trap 'rm -rf "$tmp"' RETURN
	local beats=0 f0=0 i=0 card_at=""
	declare -A on=()  # layer -> volume expression terms
	: >"$tmp/list.txt"
	while IFS="|" read -r -u 3 master in len speed layers text; do
		[[ -n $master ]] || continue
		i=$((i + 1))
		beats=$(calc "$beats + $len")
		local f1; f1=$(awk "BEGIN { printf \"%d\", $beats * 60 / $bpm * 60 + 0.5 }")
		local n=$((f1 - f0)) t0; t0=$(calc "$f0 / 60")
		local d; d=$(calc "$n / 60")
		f0=$f1
		printf '%s' "$text" >"$tmp/cap$i.txt"
		local seg=$tmp/seg$i.mkv enc=(-c:v libx264 -crf 12 -preset veryfast -pix_fmt yuv420p -c:a pcm_s16le -ar 48000 -ac 2)
		local fade="afade=t=in:d=0.005,afade=t=out:st=$(calc "$d - 0.005"):d=0.005"
		if [[ $master == card ]]; then
			card_at=$t0
			ffmpeg -v error -y -f lavfi -i "$(card_filter "$tmp")" -f lavfi -i anullsrc=r=48000:cl=stereo \
				-frames:v "$n" -t "$d" "${enc[@]}" "$seg"
		elif [[ $master == *+* ]]; then
			local a=${master%+*} b=${master#*+}
			printf '%s' "${text% / *}" >"$tmp/l$i.txt"
			printf '%s' "${text#* / }" >"$tmp/r$i.txt"
			local lab="fontfile=$SILK:fontsize=36:y=200-text_h/2"
			ffmpeg -v error -y -ss "$in" -t "$(calc "$d + 0.5")" -i "$RAW/$a.mp4" -ss "$in" -t "$(calc "$d + 0.5")" -i "$RAW/$b.mp4" \
				-filter_complex "[0:v]setpts=PTS-STARTPTS,scale=960:540[l];[1:v]setpts=PTS-STARTPTS,scale=960:540[r];[l][r]hstack,pad=1920:1080:0:270:color=$BG,fps=60,tpad=stop_mode=clone:stop_duration=5,drawtext=$lab:textfile=$tmp/l$i.txt:fontcolor=$TEXT2:x=480-text_w/2,drawtext=$lab:textfile=$tmp/r$i.txt:fontcolor=$CYAN:x=1440-text_w/2[v];[1:a]asetpts=PTS-STARTPTS,apad,atrim=0:$d,$fade[a]" \
				-map '[v]' -map '[a]' -frames:v "$n" "${enc[@]}" "$seg"
		else
			local src=$RAW/$master.mp4 have
			have=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$src")
			awk "BEGIN { exit !($in + $d * $speed > $have + 0.02) }" &&
				echo "trailers.sh: $name shot $i ($master) runs past the master's end; its last frame is held" >&2
			local au="[0:a]asetpts=PTS-STARTPTS,apad,atrim=0:$d,$fade[a]"
			[[ $speed == 1 ]] || au="[0:a]volume=0,apad,atrim=0:$d[a]"
			ffmpeg -v error -y -ss "$in" -t "$(calc "$d * $speed + 0.5")" -i "$src" \
				-filter_complex "[0:v]setpts=(PTS-STARTPTS)/$speed,fps=60,tpad=stop_mode=clone:stop_duration=5$(caption "$tmp/cap$i.txt" "$master")[v];$au" \
				-map '[v]' -map '[a]' -frames:v "$n" "${enc[@]}" "$seg"
		fi
		echo "file '$seg'" >>"$tmp/list.txt"
		# 20 ms ramps at each end; a layer held across shots gets one term per shot, which sum to a flat 1.
		local t1 k; t1=$(calc "$t0 + $d")
		for k in b h d l 1 2 3 4; do
			[[ $layers == *$k* ]] && on[$k]+="+clip((t-$t0)/0.02,0,1)*clip(($t1-t)/0.02,0,1)*between(t,$t0,$t1)"
		done
	done 3<<<"$shots"  # fd 3: ffmpeg reads stdin
	local total; total=$(calc "$f0 / 60")
	ffmpeg -v error -y -f concat -safe 0 -i "$tmp/list.txt" -c copy "$tmp/body.mkv"

	# The music bed: the level's stems and heat layers, each switched by its shots, plus the payoff on the card.
	local -a ins=() chains=() mixes=()
	local -A file=([b]=bed [h]=hat [d]=drums [l]=lead [1]=arp [2]=arp_high [3]=fire_front [4]=near_blaze)
	local j=0 k
	for k in b h d l 1 2 3 4; do
		[[ -n ${on[$k]:-} ]] || continue
		ins+=(-stream_loop -1 -i "$MUSIC/music_${level}_${file[$k]}.ogg")
		chains+=("[$j:a]aresample=48000,asetnsamples=240,volume='0${on[$k]}':eval=frame[m$j]")
		mixes+=("[m$j]")
		j=$((j + 1))
	done
	if [[ -n $card_at ]]; then
		local ms; ms=$(awk "BEGIN { printf \"%d\", $card_at * 1000 }")
		ins+=(-i "$MUSIC/payoff_meltdown.ogg")
		chains+=("[$j:a]aresample=48000,adelay=$ms[m$j]")
		mixes+=("[m$j]")
		j=$((j + 1))
	fi
	local graph; graph=$(IFS=';'; echo "${chains[*]}")
	ffmpeg -v error -y "${ins[@]}" -filter_complex "$graph;$(IFS=; echo "${mixes[*]}")amix=inputs=$j:normalize=0:duration=longest,aformat=channel_layouts=stereo,apad,atrim=0:$total[a]" \
		-map '[a]' -t "$total" -c:a pcm_s16le "$tmp/bed.wav"

	mkdir -p "$OUT"
	local out=$OUT/trailer_$name.mp4
	ffmpeg -v error -y -i "$tmp/body.mkv" -i "$tmp/bed.wav" \
		-filter_complex "[0:a]volume=$clip[c];[c][1:a]amix=inputs=2:normalize=0:duration=first,alimiter=limit=$LIMIT:level=0:attack=2:release=60,afade=t=out:st=$(calc "$total - 1.5"):d=1.5[a]" \
		-map 0:v -map '[a]' -c:v libx264 -preset medium -crf 16 -pix_fmt yuv420p \
		-colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart -c:a aac -b:a 192k -ar 48000 "$out"
	local loud peak
	loud=$(ffmpeg -nostats -i "$out" -af ebur128=peak=true -f null - 2>&1 | awk '/Integrated loudness/ { s = 1 } s && /I:/ { i = $2 } /True peak/ { p = 1 } p && /Peak:/ { tp = $2 } END { print i, tp }')
	peak=${loud#* }
	printf '%s: %.1f s, %s LUFS, true peak %s dBTP\n' "$out" "$total" "${loud% *}" "$peak"
	awk "BEGIN { exit !($peak > -1.0) }" && { echo "trailers.sh: $out peaks over -1 dBTP" >&2; return 1; }
	return 0
}

for which in "${@:-main teaser gameplay}"; do
	for w in $which; do
		case $w in
		main) cut main "$MAIN" 3 164 0.45 ;;      # Checkerboard
		teaser) cut teaser "$TEASER" 2 148 0.45 ;; # Pairs
		gameplay) cut gameplay "$GAMEPLAY" 1 60 1 ;; # Columns, only under the sped-up web and the card
		shots) cut "${CUT:?trailers.sh: shots needs CUT=name}" "$(<"${SHOTS:?trailers.sh: shots needs SHOTS=file}")" 3 164 0.45 ;; # any shot list, as main
		*) echo "trailers.sh: no cut named $w (main, teaser, gameplay, shots)" >&2; exit 2 ;;
		esac
	done
done
