# Palette

Theme: a modern take on arcade and Atari (see "Art & audio" in `design.md`). Flat, lit colours on a near-black base, with bloom on top.

Source: [Endesga 64](https://lospec.com/palette-list/endesga-64) by ENDESGA. The game uses a subset of it: about 11 lit colours, with neutrals and dim shades for everything else. Every value below is provisional.

## Rules

- **Base:** the background is `0e071b`, a near-black and never pure black, so glow has something to brighten.
- **One hue per meaning.** A hue never appears outside its meaning. Effects (sparks, particles, pop-ups) take the hue of whatever made them.
- **White belongs to the ball.** Nothing else in the arena is white except the ball's own trail, so the ball is always the brightest, clearest object on screen. UI text uses `c7cfdd`.
- **No lit colour is pale.** A lit colour shows at the full brightness of its hue, so a pale one shows almost white. `tests/run.sh shots contracts` measures every level: the brick pixel that holds the most white (its weakest channel) must hold under 70% of the ball's.
- **Unlit things are slate:** walls, panels, the paddle body and locked upgrade nodes. They stay dim so lit things stand out.
- **Text contrast:** text needs about 7:1 contrast against the base. Danger red is around 5:1, so use it for bars, flashes and outlines, never for numbers.
- **Flashes are a render effect.** A hit flash comes from bloom and brightness, not from an extra palette colour.
- **Check with CRT on and off.** The CRT filter shifts colours slightly. These values are defined before the filter, so check that they stay readable either way.
- **Adding a colour:** take it from Endesga 64 and give it a meaning in this file.

## Neutrals

| Use | Colour |
|---|---|
| Background | `0e071b` |
| Backdrop grid, panel fill | `1a1932` |
| Walls, disabled buttons, setup grid lines | `2a2f4e` |
| Panel borders, unlit connections, empty pips | `424c6e` |
| Paddle body | `657392` |
| Secondary text | `92a1b9` |
| Primary text | `c7cfdd` |

## Level tints

Each level picks a tint in its scene (`tint`): its whole screen's background, its backdrop and its walls take it, so screenshots of the levels differ. Violet is the neutrals above. Sea and rust are darks picked in the backdrop mixer, outside Endesga 64; like the neutrals they never glow.

| Tint | Background | Setup cell lines | Light (vignette, motif) | Speck (dust, clusters, walls, Setup square lines) | Level |
|---|---|---|---|---|---|
| Violet | `0e071b` | `1a1932` | `2a2f4e` | `2a2f4e` | 1 Columns |
| Sea | `050f1c` | `0c2131` | `0c2e44` | `123448` | 2 Pairs |
| Rust | `120909` | `22120f` | `391f21` | `44261f` | 3 Checkerboard |

## Meanings

| Meaning | Lit | Dim | Used for |
|---|---|---|---|
| Ball | `ffffff` | | The ball and nothing else, the charges in reserve included. A charged ball's rim is lemon, not white |
| Player (cyan) | `0cf1ff` | `134c4c` | Paddle stripe, cursor, selection, buttons, Arena upgrade nodes |
| Placeables (blue) | `0098dc` | `00396d` | Bumpers, boosters, valves (a cooling valve in the dim value), Black Holes and their pull (the dim value), Cannons and their shots and Booster Shot's blast, splitters, Refresh blocks (a cooling Refresh block in the dim value), the placement tray |
| Coins (gold) | `ffc825` | `8a4836` | Coin counter, coin pop-ups, the cash-out's landing squares, gold bricks, prices, and keys (the key counter, key prices and the level panel's key line): what you spend. Its dim is also the combo's: the ×1 at no combo and the window bar's empty part |
| Combo heat (gold to red) | `ffc825` · `ffa214` · `ed7614` · `ea323c` | `8a4836` | The combo: its count, its ×N, its window bar, the length Combo Reach adds to the paddle (its dim the body, its fire the stripe) and every combo effect (the mark on hits and its doublings, the step flare, the cash-out's ring and squares). The cash-out's number is in it too and cools to gold as it flies to the coins. One fire that runs through the four stops, one every third of the heat (`Fx.heat_of`: 0 at a combo of 1, 1 from 160), blended between them in sRGB (`Palette.fire`). Numbers and the tier word (`Palette.fire_text`) run 0.2 of heat behind and stop at 0.44, `f99414` between amber and orange (about 8.7:1): the red is under the 7:1 contrast text needs, and the lag and the cap match the mockup, whose numbers read cooler than the ramp. So they stay gold to a combo of about 7 and hold from about 66. Its cool end is gold, so a fresh combo still reads as money; coins and their pop-ups stay gold at every heat |
| Time (green) | `99e65f` | `1e6f50` | Timer, hourglass bricks |
| Abilities (lemon) | `ffeb57` | `bf6f4a` | Power Bricks, drops, the rim on a charged ball, the HUD's ability readout, blasts, the Zap's bolt, the catch effect, Powers upgrade nodes. It was orange `ff5000` until that drifted toward danger's red under bloom and the Power Brick read as locked (plan 008). Endesga 64 has no darker lemon still readable under the primary text, so the dim is the rust-tan `bf6f4a`. Lemon sits next to gold `ffc825`, but lit side by side (`play_charged`) the Power Brick reads paler and greener than a gold brick, so it has no push of its own |
| Danger (red) | `ff0040` | `891e2b` | Low-timer warning, the flash when the ball is lost, "can't afford", a placement that does not fit. Not for numbers |
| Bricks (magenta to violet glass) | see below | `622461` | Plain bricks and tough bricks, Bricks upgrade nodes (the special bricks too: Placeables merged into Bricks) |

"Dim" is for inactive states, such as an owned node's fill in that category or an empty slot.

## Brick HP

A brick drops a step each time it's hit, so its colour always shows the hits it has left. Every step is lit alike, so the steps differ by hue, not by brightness. HP 4 and up share the top step; if a level needs more steps than that, show a number on the brick.

| HP | Colour | On screen, lit | Reads as |
|---|---|---|---|
| 1 | `ca52c9` | `ff6afe` | Magenta |
| 2 | `db3ffd` | `dd40ff` | Violet-magenta |
| 3 | `f389f5` | `fd8fff` | Light pink, the palest step |
| 4+ | `7a09fa` | `7d09ff` | Deep violet: the densest glass, and the one dark step |

The top step was `fdd2ed` once. Lit, it showed as `ffd4ef`, almost white, and level 3's two rows of it outshone the ball. Deep violet keeps the strong bricks apart from the other three steps and from the blue of the placeables, and leaves white to the ball.

## Full Endesga 64 (reference)

```
ff0040 131313 1b1b1b 272727 3d3d3d 5d5d5d 858585 b4b4b4
ffffff c7cfdd 92a1b9 657392 424c6e 2a2f4e 1a1932 0e071b
1c121c 391f21 5d2c28 8a4836 bf6f4a e69c69 f6ca9f f9e6cf
edab50 e07438 c64524 8e251d ff5000 ed7614 ffa214 ffc825
ffeb57 d3fc7e 99e65f 5ac54f 33984b 1e6f50 134c4c 0c2e44
00396d 0069aa 0098dc 00cdf9 0cf1ff 94fdff fdd2ed f389f5
db3ffd 7a09fa 3003d9 0c0293 03193f 3b1443 622461 93388f
ca52c9 c85086 f68187 f5555d ea323c c42430 891e2b 571c27
```
