#!/usr/bin/env bash
# Trailer beat 2, ONE TAKE: raw/tb_b2b_one_take.mp4 (tests/clips/tb_b2b_one_take.gd, one real-time round from
# Setup to the Summary) time-remapped into raw/tb_b2b_take.mp4 with no cut: real time through the place and the
# launch, a ramp up to a fast-forward through the combo's climb, real time for the meltdown and its cash, fast again
# through the clean-up, and real time from the clear through the cash-out and the Summary's count-up. The cut
# (chapter 2 of tests/media/trailer/main.txt) plays it at speed 1 with its captions.
#
#   MEDIA=/abs/docs/business/media tests/media/beats/b2b.sh
#
# KNOTS is master second:speed; the speed is eased between knots (1/speed changes linearly, so the remap is smooth).
# The game's own sound plays where the speed is 1 at both ends of a span and is silent in between (the music bed
# carries it).
set -euo pipefail
cd "$(dirname "$0")/../../.."
command -v ffmpeg >/dev/null || exec nix develop -c "$0" "$@"
MEDIA=${MEDIA:-docs/business/media}
IN=$MEDIA/raw/tb_b2b_one_take.mp4 OUTFILE=$MEDIA/raw/tb_b2b_take.mp4
# ponytail: read off one recording by eye (Start at 2.95 s, launch 3.4, meltdown 12.0, its cash lands 13.9, the clear
# 17.1, the Summary 18.3 and its count-up done 19.6); re-read them if the clip changes.
KNOTS=${KNOTS:-"0:1 3.6:1 4.3:10 11.6:10 12.4:1 13.9:1 14.4:8 16.6:8 17.2:1 20.7:1"}
# Prints the setpts expression, then each real-time span as master_in:master_out:out_at, then the take's length.
plan=$(awk -v k="$KNOTS" 'BEGIN {
	n = split(k, p, " "); for (i = 1; i <= n; i++) { split(p[i], q, ":"); t[i] = q[1]; x[i] = 1 / q[2] }
	tau = 0
	for (i = 1; i < n; i++) { o[i] = tau; d = t[i+1] - t[i]; tau += d * (x[i] + x[i+1]) / 2 }
	e = sprintf("%.6f+(T-%s)", tau, t[n])
	for (i = n - 1; i >= 1; i--)
		e = sprintf("if(lt(T,%s),%.6f+%.6f*(T-%s)+%.6f*(T-%s)*(T-%s),%s)", t[i+1], o[i], x[i], t[i], (x[i+1] - x[i]) / (2 * (t[i+1] - t[i])), t[i], t[i], e)
	print e
	s = ""; for (i = 1; i < n; i++) if (x[i] == 1 && x[i+1] == 1) s = s sprintf(" %s:%s:%.6f", t[i], t[i+1], o[i])
	print s; printf "%.3f\n", tau }')
pts=$(sed -n 1p <<<"$plan"); spans=$(sed -n 2p <<<"$plan"); len=$(sed -n 3p <<<"$plan")
# The game's sound: each real-time span, faded at its ends and laid at its place in the take.
fa="[0:a]asplit=$(wc -w <<<"$spans")"; mix="" i=0
for s in $spans; do fa+="[s$i]"; i=$((i + 1)); done; fa+=";"; i=0
for s in $spans; do
	IFS=: read -r a b at <<<"$s"
	ms=$(awk -v t="$at" 'BEGIN { printf "%d", t * 1000 }')
	fa+="[s$i]atrim=$a:$b,asetpts=PTS-STARTPTS,afade=t=in:d=0.15,afade=t=out:st=$(awk -v a="$a" -v b="$b" 'BEGIN { print b - a - 0.15 }'):d=0.15,adelay=$ms|$ms[a$i];"
	mix+="[a$i]"; i=$((i + 1))
done
echo "b2b.sh: $len s of take; real time at$spans" >&2
ffmpeg -v error -y -i "$IN" -filter_complex "
	[0:v]setpts='($pts)/TB',fps=60[v];
	$fa ${mix}amix=inputs=$i:normalize=0:duration=longest,apad,atrim=0:$len[a]" \
	-map '[v]' -map '[a]' -t "$len" -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p -colorspace bt709 \
	-color_primaries bt709 -color_trc bt709 -c:a aac -b:a 192k -ar 48000 -movflags +faststart "$OUTFILE"
echo "$OUTFILE"
