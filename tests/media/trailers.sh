#!/usr/bin/env bash
# The trailer cuts (docs/business/demo-release.md, item 27), cut from the recorded masters in $MEDIA/raw/ (tests/run.sh clip)
# into $MEDIA/video/, all 1920 x 1080 at 60 fps, H.264 CRF 16 with AAC:
#   trailer_main      ~34 s, trailer 1 from tests/media/trailer/main.txt: chapters of cuts under one music thread (the
#                     hook, an upgrade spree, the combo climbing, the climax, the end card)
#   trailer_features  ~33 s, trailer 2 from tests/media/trailer/features.txt, the same way (the loop once, before and
#                     after, mechanics, the levels, the end card)
#   trailer_teaser    ~16 s: the same story in ten bars
#   trailer_gameplay  ~2:50: mostly uncut play in the order a player meets it, then the end card
#
#   tests/media/trailers.sh [main|features|teaser|gameplay ...]     all four by default
#   TITLE="Some Name" tests/media/trailers.sh              draws the title on the end card in Jersey 10
#   MEDIA=/abs/path/docs/business/media tests/media/trailers.sh    from a worktree, point it at the main checkout's
#   CUT=b1 SHOTS=list.txt [OUT=dir] tests/media/trailers.sh shots   any shot list (format below), cut as main to $OUT/trailer_b1.mp4
#   tests/media/trailers.sh trailer some/file.txt   any trailer file (format atop tests/media/trailer/main.txt), cut as
#                     main to $OUT/trailer_file.mp4; every trailer file also writes $OUT/trailer_<name>.tsv, a table
#                     of where each chapter, cut and music change lands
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
#   caption  a word that punches in, big and low in the centre, over the HUD's legend; empty for none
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

# A caption, punch-in: a big cyan word in Jersey 10 centred low over the HUD's legend (the level name and the score
# at the sides stay visible), with a thick base-colour rim that hides the legend under it; no band. It lands on the
# shot's first frame at 115% and eases to 100% over CAP_POP seconds, then holds. Prints the ,filters for $1 (a text
# file), or nothing. On the web ($2 = web_...) it centres on the web panel, clear of the side panel's PLAY LEVEL button.
CAP_SIZE=176 CAP_POP=0.1
caption() {
	[[ -s $1 ]] || return 0
	local cx=w/2
	[[ $2 == web_* ]] && cx=686
	printf ",drawtext=fontfile=%s:textfile=%s:fontsize='%s*(1+0.15*pow(max(0,1-t/%s),2))':fontcolor=%s:borderw=18:bordercolor=%s:x=%s-text_w/2:y=1006-text_h/2" \
		"$JERSEY" "$1" "$CAP_SIZE" "$CAP_POP" "$CYAN" "$BG" "$cx"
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
# $6, if given, is the music thread: lines of beat|layers, each layer set playing from its beat to the next line's,
# in place of the shots' own layers (which it then ignores), so the music can change mid-shot or hold across cuts.
# $7, if given, is a gain in dB on the whole mix before the limiter, to even out trailers' loudness.
cut() {
	local name=$1 shots=$2 level=$3 bpm=$4 clip=$5 thread=${6:-} gain=${7:-0}
	local tmp; tmp=$(mktemp -d)
	trap 'rm -rf "$tmp"; trap - RETURN' RETURN  # once: a RETURN trap outlives the function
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
			[[ -z $thread && $layers == *$k* ]] && on[$k]+="+clip((t-$t0)/0.02,0,1)*clip(($t1-t)/0.02,0,1)*between(t,$t0,$t1)"
		done
	done 3<<<"$shots"  # fd 3: ffmpeg reads stdin
	local total; total=$(calc "$f0 / 60")
	if [[ -n $thread ]]; then  # the same 20 ms ramps, per thread span instead of per shot
		local tb tl nb t0 t1 k
		while IFS="|" read -r tb tl nb; do
			t0=$(calc "$tb * 60 / $bpm") t1=$(calc "${nb:-$beats} * 60 / $bpm")
			for k in b h d l 1 2 3 4; do
				[[ $tl == *$k* ]] && on[$k]+="+clip((t-$t0)/0.02,0,1)*clip(($t1-t)/0.02,0,1)*between(t,$t0,$t1)"
			done
		done < <(awk -F'|' '{ b[NR] = $1; l[NR] = $2 } END { for (i = 1; i <= NR; i++) print b[i] "|" l[i] "|" (i < NR ? b[i + 1] : "") }' <<<"$thread")
	fi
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
		-filter_complex "[0:a]volume=$clip[c];[c][1:a]amix=inputs=2:normalize=0:duration=first,volume=${gain}dB,alimiter=limit=$LIMIT:level=0:attack=2:release=60,afade=t=out:st=$(calc "$total - 1.5"):d=1.5[a]" \
		-map 0:v -map '[a]' -c:v libx264 -preset medium -crf 16 -pix_fmt yuv420p \
		-colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart -c:a aac -b:a 192k -ar 48000 "$out"
	local loud peak
	loud=$(ffmpeg -nostats -i "$out" -af ebur128=peak=true -f null - 2>&1 | awk '/Integrated loudness/ { s = 1 } s && /I:/ { i = $2 } /True peak/ { p = 1 } p && /Peak:/ { tp = $2 } END { print i, tp }')
	peak=${loud#* }
	printf '%s: %.1f s, %s LUFS, true peak %s dBTP\n' "$out" "$total" "${loud% *}" "$peak"
	awk "BEGIN { exit !($peak > -1.0) }" && { echo "trailers.sh: $out peaks over -1 dBTP" >&2; return 1; }
	return 0
}

# A trailer file ($1, format atop tests/media/trailer/main.txt) flattened: the shot list into $2, the music thread
# (beat|layers, in order) into $3, and a table into $4: one row per chapter, cut and music change, with the beat and
# second each starts at (tab-separated: kind, id, beat, seconds, then the chapter's title, the cut's
# master|in|beats|speed|caption or the music's layers).
flatten() {
	awk -v shots="$2" -v thread="$3" -v table="$4" -v bpm=164 '
	BEGIN { beat = 0 }
	function die(m) { print "trailers.sh: " FILENAME ":" FNR ": " m > "/dev/stderr"; bad = 1; exit 1 }
	function at(where,   n, a, off) {  # a chapter, a cut, either +/- beats, or @beat
		if (where ~ /^@/) return substr(where, 2) + 0
		n = match(where, /[+-]/); a = n ? substr(where, 1, n - 1) : where; off = n ? substr(where, n) + 0 : 0
		if (a in cut) return cut[a] + off
		if (a in chap) return chap[a] + off
		die("music at " where ": no chapter or cut " a)
	}
	{ sub(/#.*/, ""); sub(/[ \t]+$/, "") }
	/^[ \t]*$/ { next }
	$1 == "chapter" { if ($2 in chap) die("chapter " $2 " twice"); chap[$2] = beat; line = $0; sub(/^[ \t]*chapter[ \t]+[^ \t]+[ \t]*/, "", line)
		row[++rows] = "chapter\t" $2 "\t" beat "\t%s\t" line; rb[rows] = beat; next }
	$1 == "music" { mw[++nm] = $2; ml[nm] = $3; mline[nm] = FNR; next }
	$1 == "gain" { next }  # read by trailer()
	{ id = $1; spec = $0; sub(/^[ \t]*[^ \t]+[ \t]+/, "", spec); n = split(spec, f, "|")
		if (id in cut) die("cut " id " twice")
		if (n != 5 || f[3] + 0 <= 0) die("a cut is: id master|in|beats|speed|caption")
		cut[id] = beat; print f[1] "|" f[2] "|" f[3] "|" f[4] "|-|" f[5] > shots
		row[++rows] = "cut\t" id "\t" beat "\t%s\t" spec; rb[rows] = beat; beat += f[3] }
	END { if (bad) exit 1
		for (i = 1; i <= nm; i++) { b = at(mw[i]); if (i > 1 && b < last) { FNR = mline[i]; die("music at " mw[i] " (beat " b ") comes before the line above it") }
			last = b; print b "|" ml[i] > thread; row[++rows] = "music\t" mw[i] "\t" b "\t%s\t" ml[i]; rb[rows] = b }
		for (i = 1; i <= rows; i++) printf row[i] "\n", sprintf("%.3f", rb[i] * 60 / bpm) > table
		printf "%d chapters, %d cuts, %d music changes, %g beats (%.1f s)\n", length(chap), length(cut), nm, beat, beat * 60 / bpm > "/dev/stderr" }' "$1"
}

# Cut the trailer file $1 over Checkerboard's music (164 bpm) to $OUT/trailer_<its name>.mp4, with its table beside it.
trailer() {
	local name d; name=$(basename "$1" .txt) d=$(mktemp -d)
	flatten "$1" "$d/shots" "$d/thread" "$d/table"
	mkdir -p "$OUT" && cp "$d/table" "$OUT/trailer_$name.tsv"
	cut "$name" "$(<"$d/shots")" 3 164 0.45 "$(<"$d/thread")" "$(awk '$1 == "gain" { g = $2 } END { print g + 0 }' "$1")"
	rm -rf "$d"
}

if [[ ${1:-} == trailer ]]; then
	trailer "${2:?trailers.sh: trailer needs a file}"
	exit
fi

for which in "${@:-main features teaser gameplay}"; do
	for w in $which; do
		case $w in
		main) trailer tests/media/trailer/main.txt ;; # Checkerboard
		features) trailer tests/media/trailer/features.txt ;; # Checkerboard
		teaser) cut teaser "$TEASER" 2 148 0.45 ;; # March
		gameplay) cut gameplay "$GAMEPLAY" 1 60 1 ;; # Columns, only under the sped-up web and the card
		shots) cut "${CUT:?trailers.sh: shots needs CUT=name}" "$(<"${SHOTS:?trailers.sh: shots needs SHOTS=file}")" 3 164 0.45 ;; # any shot list, as main
		*) echo "trailers.sh: no cut named $w (main, features, teaser, gameplay, shots)" >&2; exit 2 ;;
		esac
	done
done
