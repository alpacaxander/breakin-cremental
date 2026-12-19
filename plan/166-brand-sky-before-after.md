---
id: 166
title: The brand stills in sky, before and after, for approval
status: done
kind: explore
parent: 133
---

## Original ask
> 2. Queue it up but make sure there is a validation where you show me the before and after of the brand for me to approve.

## Intent
`tests/media/brand.sh` still draws the old blue and the cut placeables. Show the brand stills as they are now and as they would be with 159's sky (`00cdf9`, dim `0069aa`) and today's meanings, side by side, so the user can approve before anything is committed.

## Done when
- A gallery round (`plan/mockups-ball/r/166-1-*.html`, linked from the index) shows each brand still before and after: the icon, the emoji, the palette sheet, the capsules and the logo set.
- Nothing in the repo changes but the gallery: the "after" is made in a scratch worktree or copy, and Notes give the exact changes to brand.sh for 167 to apply.

## Decided
- Sky `00cdf9`, dim `0069aa` (159). The logo's cyan stays (the user: "Keep").

## Your call
- What replaces the placeables' rows and the Black Hole emoji.

## Pointers
- `tests/media/brand.sh` (lines naming `0098dc`/`00396d`, the palette sheet's rows, the `black_hole` emoji), `docs/business/media/brand/`, `docs/business/media/README.md`.
- `docs/palette.md` (the meanings now), `src/ui/palette.gd`.
- Render only with `tests/run.sh render` and the brand script (xvfb); never run Godot with a display.

## Feedback
> 1. Approved
> - 2. Create booster brick & key
> - 3. Leave it

Closed into 167.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m166-1 (`plan/mockups-ball/r/166-1-brand-sky.html`, its pictures in `plan/mockups-ball/r/166-1/{before,after}/`, gallery version `1797645674-ba3f`; `index.html` lists it). All left in the tree, not committed.

- **How it was made:** `tests/media/brand.sh render` twice in a scratch worktree at db97bd1, nothing committed. Before: brand.sh as it is, on the game with `Palette.PLAYER`/`PLAYER_DIM` set back to `0098dc`/`00396d`, so the capsules and banners show the old blue. After: brand.sh with the diff below, on the game as it is (sky). Capsules and banners are real 4K frames both times; the two plays differ a little frame to frame.
- **What changes:** brand.sh draws no blue in the icon, the capsules or the logo set; there the change is only the game in the frames (paddle stripe, splitters, boosters, procs, Shield). The icon, the library logo and the avatar are unchanged. The logo and the title zone's outline keep the logo's cyan (Decided).
- **My calls:**
  - **The Black Hole emoji becomes a booster brick:** the brick emoji's size, its dim `0069aa` body and three lit `00cdf9` chevrons (156's T Bare), bolder than the game's so they read at emoji size. It takes the Black Hole's place as the blue thing in play. The key glyph (`7a09fa`) is shown beside it as the alternative.
  - **The coin emoji goes amber** (`ffa214`): coins are amber since gold became the Vaults'. It now sits close to the combo emoji's `f99414`, as in the HUD.
  - **The placeables' rows** go; the sheet's Meanings follow docs/palette.md today (player sky and dim, the logo's cyan, coins, heat, Burn, danger, bricks, explosive, boss and keys, gold, the three node categories), the cut Setup lines and the Brick HP section go, and the neutrals' uses follow palette.md.
  - **A fix found on the way:** `brand.sh render` fails at the end copying `setup_l3.png`, which the shot list no longer makes (Setup is cut); the diff drops that line.
- **Not changed, for 167 to know:** the "early" frame (`l3_busy_00`) is no longer text-free as brand.sh's comment says: the combo's big count shows behind the arena in it, so in the library hero and the wide capsules too.

The exact change to `tests/media/brand.sh` for 167 (then remake, commit `brand/emoji/booster.png` in place of nothing, and README's brand table and its "still draws a black_hole emoji and the palette from before the redesign" line follow):

```diff
@@ -41,7 +41,6 @@
 	cp "$shots/l3_busy_00.png" "$k4/play_l3_early.png"
 	cp "$shots/l3_busy_27.png" "$k4/play_l3_busy.png"
 	cp "$shots/web.png" "$k4/web.png"
-	cp "$shots/setup_l3.png" "$k4/setup_l3.png"
 fi
 
 # --- Icon: icon.svg is a 16 x 16 pixel grid, so it is read at 16 px and scaled by whole pixels.
@@ -66,59 +65,59 @@
 	-fill white -draw 'rectangle 52,28 99,75'
 # A brick: 14 x 62 in the game, here 26 x 116 so its rim fits, in the 1 HP magenta.
 emoji brick -fill '#ca52c9' -draw 'rectangle 51,6 76,121'
-# The coin glyph: a gold square turned 45°.
-emoji coin -fill '#ffc825' -draw 'polygon 64,8 120,64 64,120 8,64'
+# The coin glyph: an amber square turned 45°.
+emoji coin -fill '#ffa214' -draw 'polygon 64,8 120,64 64,120 8,64'
 # The combo's ×N as the HUD draws it: Jersey 10 in the numbers' fire at its cap (f99414, Palette.fire_text).
 magick -background none -font "$jersey" -fill '#f99414' -size 116x116 -gravity center label:'×8' -gravity center \
 	-extent 128x128 "$tmp/combo.png"
 emoji combo "$tmp/combo.png" -composite
-# The Black Hole: 24 x 24 in the game (a 3 px lit frame, a base-colour inside, a 4 x 4 lit centre), at 4 px a unit.
-emoji black_hole -fill '#0098dc' -draw 'rectangle 16,16 111,111' -fill "$BASE" -draw 'rectangle 28,28 99,99' \
-	-fill '#0098dc' -draw 'rectangle 56,56 71,71'
+# A booster: the brick's size, its dim sky body and three lit sky chevrons pointing away from the paddle (156's
+# T Bare; bolder than the game's 6 x 10 at stroke 2, so they read at emoji size).
+chevron() { echo "polygon $(($1 - 7)),$(($2 - 12)) $(($1 - 2)),$(($2 - 12)) $(($1 + 7)),$2 $(($1 - 2)),$(($2 + 12)) $(($1 - 7)),$(($2 + 12)) $(($1 + 2)),$2"; }
+emoji booster -fill '#0069aa' -draw 'rectangle 51,6 76,121' -fill '#00cdf9' -draw "$(chevron 64 35)" \
+	-draw "$(chevron 64 64)" -draw "$(chevron 64 93)"
 
 # --- Palette sheet: every colour in docs/palette.md with its hex and meaning. Kept in step with that file by hand.
 palette=(
 	"=NEUTRALS"
 	"0e071b|Background (never pure black)"
 	"1a1932|Backdrop grid, panel fill"
-	"2a2f4e|Walls, disabled buttons, setup grid lines"
-	"424c6e|Panel borders, unlit connections, empty pips"
+	"2a2f4e|Walls, disabled buttons, the web's frame and dots"
+	"424c6e|Panel borders, unlit connections, a preview node's border"
 	"657392|Paddle body"
 	"92a1b9|Secondary text"
 	"c7cfdd|Primary text"
 	"=LEVEL TINTS (level 1 is the neutrals)"
 	"050f1c|Sea (level 2): background"
-	"0c2131|Sea: Setup cell lines"
-	"0c2e44|Sea: light (vignette, motif)"
-	"123448|Sea: speck (dust, walls, Setup square lines)"
+	"0c2e44|Sea: light (vignette, motif); a booster's spent chevron"
+	"123448|Sea: speck (dust, clusters, walls)"
 	"120909|Rust (level 3): background"
-	"22120f|Rust: Setup cell lines"
 	"391f21|Rust: light (vignette, motif)"
-	"44261f|Rust: speck (dust, walls, Setup square lines)"
+	"44261f|Rust: speck (dust, clusters, walls)"
 	"=MEANINGS (lit, then dim)"
 	"ffffff|Ball: the ball and its trail, nothing else"
-	"0cf1ff|Player: paddle stripe, cursor, selection, buttons, Arena nodes"
-	"134c4c|Player, dim"
-	"0098dc|Placeables: bumpers, boosters, valves, Black Holes, Cannons, splitters"
-	"00396d|Placeables, dim: a Black Hole's pull, a cooling item"
-	"ffc825|Coins: counter, pop-ups, gold bricks, prices, keys; the combo's cool end"
+	"00cdf9|Player: paddle stripe, cursor, buttons, Shield, splitters, boosters, procs"
+	"0069aa|Player, dim: a booster's body, the Return Lane, the Shield charging"
+	"0cf1ff|Logo: its \"BUST THE\", and nothing in play"
+	"ffa214|Coins: counter, pop-ups, prices; the combo's cool end"
 	"8a4836|Coins and combo, dim: the x1 at no combo, the window bar's empty part"
-	"ffa214|Combo heat: second stop"
-	"ed7614|Combo heat: third stop"
+	"ed7614|Combo heat: second stop; Burn"
 	"ea323c|Combo heat: hot end (never for numbers)"
 	"f99414|Combo numbers: where their fire stops"
-	"99e65f|Knockback: Knockback Bricks"
-	"1e6f50|Knockback, dim"
-	"ffeb57|Abilities: Power Bricks, drops, charged rim, blasts, the Zap"
-	"bf6f4a|Abilities, dim"
-	"ff0040|Danger: low timer, lost ball, can't afford (never for numbers)"
+	"ff0040|Danger: loss line, lost ball, a crossing brick (never for numbers)"
 	"891e2b|Danger, dim"
-	"622461|Bricks, dim: owned Bricks nodes"
-	"=BRICK HP (glass, by hue; drawn lit, they bloom)"
-	"ca52c9|1 HP: magenta"
-	"db3ffd|2 HP: violet-magenta"
-	"f389f5|3 HP: light pink, the palest step"
-	"7a09fa|4+ HP: deep violet"
+	"ca52c9|Bricks: every plain level brick, a Vault's ring"
+	"622461|Bricks, dim"
+	"c64524|Explosive bricks"
+	"7a09fa|Boss and keys"
+	"ffc825|Gold: a Vault's core, the gold it pays, Gold nodes"
+	"5d2c28|Gold, dim"
+	"f5555d|Damage nodes"
+	"571c27|Damage, dim"
+	"ffeb57|Speed nodes"
+	"bf6f4a|Speed, dim"
+	"99e65f|Survival nodes, shove bricks"
+	"1e6f50|Survival, dim"
 )
 rows=()
 for i in "${!palette[@]}"; do
```

Questions:
1. Approve the after as shown?
2. The booster emoji, the key, or something else in the Black Hole's place?
3. Re-pick the early frame (or have the brand shots hide the combo's backdrop count) in 167, or leave it?
