#!/usr/bin/env bash
# The trailer's end card "the break-in" (version ecc): tests/renders/tb_ecc.gd's frames played at 60 fps with its
# sound, to $MEDIA/raw/tb_ecc_card.mp4 (1920 x 1080, 8 s; the trailer cuts it at 16 beats).
#   tests/media/beats/ecc.sh           from the frames the last render left in tests/out/render/
#   tests/media/beats/ecc.sh render    renders them first (tests/run.sh render tb_ecc, a minute on a GPU)
# The sound, on the card's beats at 164 bpm: the Jackpot payoff (MELTDOWN) from the start, as the ffmpeg card plays
# it, peaking as the ball strikes the stem on beat 1 with the brick's break and an explosion; a brick hit as FREE
# DEMO lands on beat 4 and the buy chime as the Wishlist button lands on beat 6.
set -euo pipefail
cd "$(dirname "$0")/../../.."
command -v ffmpeg >/dev/null || exec nix develop -c "$0" "$@"
[[ ${1:-} == render ]] && tests/run.sh render tb_ecc
MEDIA=${MEDIA:-docs/business/media}
frames=tests/out/render/frames/tb_ecc/card@1.5x
at() { awk -v b="$1" 'BEGIN { printf "%d", b * 60000 / 164 }'; }  # beat -> ms
sfx=assets/audio/wav
ffmpeg -y -v error -framerate 60 -i "$frames/%04d.png" -i assets/audio/music/payoff_meltdown.ogg \
	-i $sfx/brick_break.wav -i $sfx/explosion.wav -i $sfx/brick_hit.wav -i $sfx/buy.wav \
	-filter_complex "[2:a]adelay=$(at 1):all=1[b];[3:a]adelay=$(at 1):all=1,volume=0.8[x];[4:a]adelay=$(at 4):all=1[d];[5:a]adelay=$(at 6):all=1[w];[1:a][b][x][d][w]amix=inputs=5:normalize=0,aresample=48000,aformat=channel_layouts=stereo,alimiter=limit=0.8:level=0,apad[a]" \
	-map 0:v -map '[a]' -shortest \
	-vf scale=out_range=tv:out_color_matrix=bt709,format=yuv420p -color_range tv -colorspace bt709 -color_primaries bt709 \
	-color_trc bt709 -c:v libx264 -preset slow -crf 16 -c:a aac -b:a 192k -movflags +faststart "$MEDIA/raw/tb_ecc_card.mp4"
echo "$MEDIA/raw/tb_ecc_card.mp4"
