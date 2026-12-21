#!/usr/bin/env bash
# The brand stills (docs/business/demo-release.md, item 27) into docs/business/media/brand/: the icon at every size and as a
# Windows .ico, the Discord emoji, the palette sheet, the Steam library hero and the capsule brief (each Steam capsule
# and the itch.io cover, as a crop of a real 4K frame, clean and with its title zone outlined), and the logo set in
# logo/: each capsule with the logo, the Steam library logo, an avatar and banners, from the logo renders.
#
#   tests/media/brand.sh                   remake every still from the 4K frames in brand/4k/ (not committed: run render first)
#   tests/media/brand.sh render            render the 4K frames again first (tests/shots/brand.gd; minutes under llvmpipe)
#   TITLE="SOME NAME" tests/media/brand.sh the same with the title drawn in each capsule's zone, in Jersey 10
#
# The name is not final, so TITLE is empty by default and nothing draws a title. Run it again after the rename.
# Needs ImageMagick (magick); the render step uses the Nix dev shell for Godot and xvfb-run.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
out=$root/docs/business/media/brand
k4=$out/4k
render=$root/docs/business/media/render/logo  # tests/run.sh render logo
TITLE=${TITLE:-}
TITLE_COLOR=${TITLE_COLOR:-#c7cfdd}  # primary text, as the game's screen titles (Palette.TEXT)
BASE='#0e071b'
CYAN='#0cf1ff'
fonts=$root/assets/fonts
jersey=$fonts/jersey10/Jersey10-Regular.ttf
silk=$fonts/silkscreen/Silkscreen-Regular.ttf
chakra=$fonts/chakrapetch/ChakraPetch-SemiBold.ttf
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$out/icon" "$out/emoji" "$out/capsule" "$out/logo" "$k4"

# --- 4K frames: the shot list on a virtual display as big as the window, then the frames picked by eye.
if [[ ${1:-} == render ]]; then
	shots=$root/tests/out/shots/brand
	rm -rf "$shots"
	shell=()
	command -v godot >/dev/null || shell=(nix develop "$root" -c)
	XDG_DATA_HOME=$root/tests/out/user "${shell[@]}" xvfb-run -a -s "-screen 0 3840x2160x24" \
		godot --path "$root" --display-driver x11 --fixed-fps 60 res://tests/shots.tscn -- brand | grep -E 'ERROR|picture'
	# ponytail: picked by frame number from the strip; if a rerender (another GPU, a balance change) plays out
	# differently, look at tests/out/shots/brand/ and pick again. 00 is early and has no text in the arena (for the
	# hero), 27 is the busiest (a "+15s" pop-up sits right of centre, so the crops below keep clear of it).
	cp "$shots/l3_busy_00.png" "$k4/play_l3_early.png"
	cp "$shots/l3_busy_27.png" "$k4/play_l3_busy.png"
	cp "$shots/web.png" "$k4/web.png"
fi

# --- Icon: icon.svg is a 16 x 16 pixel grid, so it is read at 16 px and scaled by whole pixels.
magick -background none "$root/icon.svg" -sample 16x16! "$tmp/icon16.png"
for s in 16 32 48 64 128 256 512 1024; do
	magick "$tmp/icon16.png" -sample "${s}x$s" "PNG32:$out/icon/icon_$s.png"
done
# Steam's community icon is 184, not a whole multiple of 16: 11 px a unit is 176, padded with the base colour.
magick "$tmp/icon16.png" -sample 176x176 -background "$BASE" -gravity center -extent 184x184 "PNG32:$out/icon/icon_184.png"
magick "$out/icon/icon_"{16,32,48,256}.png "$out/icon/icon.ico"
rm "$out/icon/icon_48.png"  # only the .ico needs 48

# --- Discord emoji, 128 x 128 on transparent, each with a base-colour rim (as the coin pop-ups have) so it reads on
# Discord's light theme too. Flat shapes in the palette, squares never circles (docs/art.md, docs/palette.md).
emoji() {  # name, then the magick drawing arguments; the rim is the shape's alpha grown by 5 px in the base colour
	local name=$1; shift
	magick -size 128x128 xc:none "$@" \( +clone -fill "$BASE" -colorize 100 -channel A -morphology Dilate Square:5 +channel \) \
		+swap -composite "PNG32:$out/emoji/$name.png"
}
# The ball (white, it alone is) with its trail of fading squares behind it.
emoji ball -fill '#ffffff80' -draw 'rectangle 12,100 23,111' -fill '#ffffffb0' -draw 'rectangle 28,82 43,97' \
	-fill white -draw 'rectangle 52,28 99,75'
# A brick: 14 x 62 in the game, here 26 x 116 so its rim fits, in the 1 HP magenta.
emoji brick -fill '#ca52c9' -draw 'rectangle 51,6 76,121'
# The coin glyph: an amber square turned 45°.
emoji coin -fill '#ffa214' -draw 'polygon 64,8 120,64 64,120 8,64'
# The combo's ×N as the HUD draws it: Jersey 10 in the numbers' fire at its cap (f99414, Palette.fire_text).
magick -background none -font "$jersey" -fill '#f99414' -size 116x116 -gravity center label:'×8' -gravity center \
	-extent 128x128 "$tmp/combo.png"
emoji combo "$tmp/combo.png" -composite
# A booster: the brick's size, its dim sky body and three lit sky chevrons pointing away from the paddle (156's
# T Bare; bolder than the game's 6 x 10 at stroke 2, so they read at emoji size).
chevron() { echo "polygon $(($1 - 7)),$(($2 - 12)) $(($1 - 2)),$(($2 - 12)) $(($1 + 7)),$2 $(($1 - 2)),$(($2 + 12)) $(($1 - 7)),$(($2 + 12)) $(($1 + 2)),$2"; }
emoji booster -fill '#0069aa' -draw 'rectangle 51,6 76,121' -fill '#00cdf9' -draw "$(chevron 64 35)" \
	-draw "$(chevron 64 64)" -draw "$(chevron 64 93)"
# The key glyph (KEY_RECTS in src/ui/coin.gd, its 14 x 8 grid at 8 px a step) in the boss's and keys' violet.
emoji key -fill '#7a09fa' -draw 'rectangle 8,32 71,51' -draw 'rectangle 8,76 71,95' -draw 'rectangle 8,52 27,75' \
	-draw 'rectangle 52,52 71,75' -draw 'rectangle 72,56 119,71' -draw 'rectangle 96,72 111,87'

# --- Palette sheet: every colour in docs/palette.md with its hex and meaning. Kept in step with that file by hand.
palette=(
	"=NEUTRALS"
	"0e071b|Background (never pure black)"
	"1a1932|Backdrop grid, panel fill"
	"2a2f4e|Walls, disabled buttons, the web's frame and dots"
	"424c6e|Panel borders, unlit connections, a preview node's border"
	"657392|Paddle body"
	"92a1b9|Secondary text"
	"c7cfdd|Primary text"
	"=LEVEL TINTS (level 1 is the neutrals)"
	"050f1c|Sea (level 2): background"
	"0c2e44|Sea: light (vignette, motif); a booster's spent chevron"
	"123448|Sea: speck (dust, clusters, walls)"
	"120909|Rust (level 3): background"
	"391f21|Rust: light (vignette, motif)"
	"44261f|Rust: speck (dust, clusters, walls)"
	"=MEANINGS (lit, then dim)"
	"ffffff|Ball: the ball and its trail, nothing else"
	"00cdf9|Player: paddle stripe, cursor, buttons, Shield, splitters, boosters, procs"
	"0069aa|Player, dim: a booster's body, the Return Lane, the Shield charging"
	"0cf1ff|Logo: its \"BUST THE\", and nothing in play"
	"ffa214|Coins: counter, pop-ups, prices; the combo's cool end"
	"8a4836|Coins and combo, dim: the x1 at no combo, the window bar's empty part"
	"ed7614|Combo heat: second stop; Burn"
	"ea323c|Combo heat: hot end (never for numbers)"
	"f99414|Combo numbers: where their fire stops"
	"ff0040|Danger: loss line, lost ball, a crossing brick (never for numbers)"
	"891e2b|Danger, dim"
	"ca52c9|Bricks: every plain level brick, a Vault's ring"
	"622461|Bricks, dim"
	"c64524|Explosive bricks"
	"7a09fa|Boss and keys"
	"ffc825|Gold: a Vault's core, the gold it pays, Gold nodes"
	"5d2c28|Gold, dim"
	"f5555d|Damage nodes"
	"571c27|Damage, dim"
	"ffeb57|Speed nodes"
	"bf6f4a|Speed, dim"
	"99e65f|Survival nodes, shove bricks"
	"1e6f50|Survival, dim"
)
rows=()
for i in "${!palette[@]}"; do
	entry=${palette[$i]}
	if [[ $entry == =* ]]; then
		magick -size 1200x64 xc:"$BASE" -font "$silk" -pointsize 20 -fill '#92a1b9' -annotate +32+46 "${entry#=}" "$tmp/row$i.png"
	else
		magick -size 1200x52 xc:"$BASE" -fill "#${entry%%|*}" -stroke '#424c6e' -draw 'rectangle 32,4 151,47' -stroke none \
			-font "$chakra" -pointsize 22 -fill '#c7cfdd' -annotate +176+34 "${entry%%|*}" -annotate +300+34 "${entry#*|}" "$tmp/row$i.png"
	fi
	rows+=("$tmp/row$i.png")
done
magick "${rows[@]}" -append +repage -bordercolor "$BASE" -border 0x24 -depth 8 "$out/palette.png"

# --- Library hero, 3840 x 1240: the early frame's arena at full size, with no text and no title (Steam puts the
# library logo over it).
magick "$k4/play_l3_early.png" -crop 3840x1240+0+420 +repage "$out/capsule/library_hero_3840x1240.png"

# --- The logo over art: a render from render/logo/ (tests/renders/logo.gd, at 4x) fitted in a box and centred in it,
# over a soft shadow in the base colour, as the game rims its pop-ups, so the words read over lit bricks.
place() {  # background logo box_x box_y box_w box_h out
	local bx=$3 by=$4 bw=$5 bh=$6 lw lh
	magick "$render/$2@4x.png" -resize "${bw}x$bh" "$tmp/lg.png"
	read -r lw lh < <(magick identify -format '%w %h\n' "$tmp/lg.png")
	local x=$((bx + (bw - lw) / 2)) y=$((by + (bh - lh) / 2)) r=$((lh / 8 + 2))
	magick "$tmp/lg.png" -alpha extract -threshold 25% -bordercolor black -border $((3 * r)) \
		-morphology Dilate "Disk:$r" -blur "0x$r" -evaluate multiply 0.85 -background "$BASE" -alpha shape "$tmp/sh.png"
	magick "$1" "$tmp/sh.png" -geometry "+$((x - 3 * r))+$((y - 3 * r))" -composite \
		"$tmp/lg.png" -geometry "+$x+$y" -composite "PNG24:$7"
}

# --- Capsules: a crop of a 4K frame at the capsule's aspect, scaled to its size. The title zone is in the capsule's
# own pixels. <name>.png is the clean one (with TITLE drawn in the zone when set), <name>_zone.png has the zone
# outlined and labelled for the capsule artist, and logo/<name>.png has the logo placed in its own box (wider than the
# zone: the zones were sized for a short word).
capsule() {  # name frame crop_x crop_y crop_w width height zone_x zone_y zone_w zone_h [logo box_x box_y box_w box_h]
	local name=$1 frame=$2 x=$3 y=$4 w=$5 tw=$6 th=$7 zx=$8 zy=$9 zw=${10} zh=${11}
	local file=$out/capsule/${name}_${tw}x$th
	magick "$k4/$frame.png" -crop "${w}x$((w * th / tw))+$x+$y" +repage -resize "${tw}x$th!" "$tmp/c.png"
	[[ -z ${12:-} ]] || place "$tmp/c.png" "${12}" "${13}" "${14}" "${15}" "${16}" "$out/logo/${name}_${tw}x$th.png"
	if [[ -n $TITLE ]]; then
		magick -background none -font "$jersey" -fill "$TITLE_COLOR" -size "$((zw - 16))x$((zh - 16))" -gravity center \
			label:"$TITLE" \( +clone -fill "$BASE" -colorize 100 -channel A -morphology Dilate Square:4 +channel \) \
			+swap -composite "$tmp/t.png"
		magick "$tmp/c.png" "$tmp/t.png" -geometry "+$((zx + 8))+$((zy + 8))" -composite "$tmp/c.png"
	fi
	cp "$tmp/c.png" "$file.png"
	local pt=$((zh / 6 < 28 ? zh / 6 : 28))
	magick -background none -font "$silk" -fill "$CYAN" -pointsize "$pt" -size "${zw}x$zh" -gravity center \
		label:"TITLE ZONE\n${zw} x $zh" "$tmp/l.png"
	magick "$tmp/c.png" -fill '#0e071b99' -stroke "$CYAN" -strokewidth 2 \
		-draw "stroke-dasharray 10 6 rectangle $zx,$zy $((zx + zw - 1)),$((zy + zh - 1))" \
		"$tmp/l.png" -geometry "+$zx+$zy" -composite "${file}_zone.png"
}
# Steam: header, small, main, vertical and library capsules; then the itch.io cover. The wide ones are the early
# frame (no text in the arena), the tall ones the busy frame, clear of its "+15s", with the action at the top and
# the title zone over the quieter bottom of the arena.
# The wide ones take the logo on one line, the tall ones stacked.
capsule header     play_l3_early  700 560 2400   920  430   40 115 400 200   logo   30 110  860 210
capsule small      play_l3_early  700 700 2400   462  174   16  32 430 110   logo   10  10  442 154
capsule main       play_l3_early  700 330 2722  1232  706   60 220 560 266   logo   60 190 1112 320
capsule vertical   play_l3_busy  1370 322 1300   748  896   54 640 640 220   stack  44 600  660 270
capsule library    play_l3_busy  1560 322 1040   600  900   40 650 520 210   stack  30 620  540 250
capsule itch_cover play_l3_busy   780 340 1900   630  500   40 360 550 120   logo   30 330  570 150

# --- The rest of the logo set, in logo/. Steam's library logo: transparent, 1280 x 720 at most, laid over the library
# hero by Steam. The avatar: the mark on the base colour, inside the circle every platform crops avatars to.
# The banners: a crop of the early frame (the arena, no HUD) with the logo in each platform's safe area (X puts the avatar over the bottom
# left; YouTube shows only the middle 1546 x 423 on every device).
magick "$render/logo@4x.png" -resize 1280x720 -background none -gravity center -extent 1280x720 \
	"PNG32:$out/logo/library_logo_1280x720.png"
magick -size 1000x1000 "xc:$BASE" \( "$render/mark@4x.png" -resize 600x600 \) -gravity center -composite \
	"PNG24:$out/logo/avatar_1000.png"
banner() {  # name frame crop_x crop_y crop_w width height logo box_x box_y box_w box_h
	magick "$k4/$2.png" -crop "$5x$(($5 * $7 / $6))+$3+$4" +repage -resize "$6x$7!" "$tmp/c.png"
	place "$tmp/c.png" "$8" "$9" "${10}" "${11}" "${12}" "$out/logo/$1_$6x$7.png"
}
banner bluesky_banner play_l3_early 0 440 3840  3000 1000  logo 500 290 2000 420
magick "$out/logo/bluesky_banner_3000x1000.png" -resize 1500x500 "PNG24:$out/logo/x_header_1500x500.png"
banner youtube_banner play_l3_early 700 330 2722 2560 1440  logo 507 508 1546 423
banner discord_banner play_l3_early 700 330 2722  960  540  logo  80 160  800 220

ls -R "$out"
