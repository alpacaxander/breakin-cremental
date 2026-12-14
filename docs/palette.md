# Palette

Theme: a modern take on arcade and Atari (see "Art & audio" in `design.md`). Flat, lit colours on a near-black base, with bloom on top.

Source: [Endesga 64](https://lospec.com/palette-list/endesga-64) by ENDESGA. The game uses a subset of it: about 11 lit colours, with neutrals and dim shades for everything else. Every value below is provisional.

## Rules

- **Base:** the background is `0e071b`, a near-black and never pure black, so glow has something to brighten.
- **One hue per meaning.** A hue never appears outside its meaning. Effects (sparks, particles, pop-ups) take the hue of whatever made them.
- **White belongs to the ball.** Nothing else in the arena is white except the ball's own trail, so the ball is always the brightest, clearest object on screen. UI text uses `c7cfdd`.
- **No lit colour is pale.** A lit colour shows at the full brightness of its hue, so a pale one shows almost white. `tests/run.sh shots contracts` measures every level: the brick pixel that holds the most white (its weakest channel) must hold under 70% of the ball's.
- **Unlit things are slate:** walls, panels, the paddle body and preview nodes. They stay dim so lit things stand out.
- **Text contrast:** text needs about 7:1 contrast against the base. Danger red is around 5:1, so use it for bars, flashes and outlines, never for numbers.
- **Flashes are a render effect.** A hit flash comes from bloom and brightness, not from an extra palette colour.
- **Check with CRT on and off.** The CRT filter shifts colours slightly. These values are defined before the filter, so check that they stay readable either way.
- **Adding a colour:** take it from Endesga 64 and give it a meaning in this file.

## Neutrals

| Use | Colour |
|---|---|
| Background | `0e071b` |
| Backdrop grid, panel fill | `1a1932` |
| Walls, disabled buttons, the web view's frame and dots, a key node's frame while it can't be bought | `2a2f4e` |
| Panel borders, unlit connections, a preview node's border | `424c6e` |
| Paddle body | `657392` |
| Secondary text | `92a1b9` |
| Primary text | `c7cfdd` |

## Level tints

Each level picks a tint in its scene (`tint`): its whole screen's background, its backdrop and its walls take it, so screenshots of the levels differ. Violet is the neutrals above. Sea and rust are darks picked in the backdrop mixer, outside Endesga 64; like the neutrals they never glow.

| Tint | Background | Light (vignette, motif) | Speck (dust, clusters, walls) | Level |
|---|---|---|---|---|
| Violet | `0e071b` | `2a2f4e` | `2a2f4e` | 1 Columns |
| Sea | `050f1c` | `0c2e44` | `123448` | 2 Pairs |
| Rust | `120909` | `391f21` | `44261f` | 3 Checkerboard |

## Meanings

| Meaning | Lit | Dim | Used for |
|---|---|---|---|
| Ball | `ffffff` | | The ball and its trail and nothing else, caught balls included. A ball carrying a power has a lemon rim, not white |
| Player (cyan) | `0cf1ff` | `134c4c` | Paddle stripe, the Guide line, the catch's lips, cursor, selection, buttons, the clear's title, Arena upgrade nodes |
| Items (blue, `Palette.PLACEABLE`) | `0098dc` | `00396d` | Splitters, Boosters (the brick in the dim value, its line lit), Black Hole Bricks, Black Holes and their pull (the dim value), Cannon Bricks, Cannons and their shots and Booster Shot's blast, the ring at a new ball. The name is the placeables', whose look these bricks took |
| Coins (gold) | `ffc825` | `8a4836` | Coin counter, coin pop-ups, the cash-out's landing squares, the boss's lump sum, gold bricks, prices: what you spend. Also a key node's frame while it can be bought. Its dim is also the combo's: the ×1 at no combo and the window bar's empty part |
| Combo heat (gold to red) | `ffc825` · `ffa214` · `ed7614` · `ea323c` | `8a4836` | The combo: its count, its ×N, its window bar, the length Combo Reach adds to the paddle (its dim the body, its fire the stripe) and every combo effect (the mark on hits and its doublings, the step flare, the cash-out's ring and squares). The cash-out's number is in it too and cools to gold as it flies to the coins. One fire that runs through the four stops, one every third of the heat (`Fx.heat_of`: 0 at a combo of 1, 1 from 160), blended between them in sRGB (`Palette.fire`). Numbers (`Palette.fire_text`) run 0.2 of heat behind and stop at 0.44, `f99414` between amber and orange (about 8.7:1): the red is under the 7:1 contrast text needs, and the lag and the cap match the mockup, whose numbers read cooler than the ramp. So they stay gold to a combo of about 7 and hold from about 66. Its cool end is gold, so a fresh combo still reads as money; coins and their pop-ups stay gold at every heat |
| Knockback (green) | `99e65f` | `1e6f50` | Knockback Bricks. It was the timer's and the hourglass bricks' until the timer went |
| Powers (lemon) | `ffeb57` | `bf6f4a` | Power bricks (Zap, Blast, Valve, Volley, Multiply), drops, the power queue (the next to fire lit, the rest dim), the rim on a ball carrying a power, blasts, the Zap's bolt, the catch effect, the Valve's wall (its body dim), the arena's hints, Powers upgrade nodes. It was orange `ff5000` until that drifted toward danger's red under bloom and the old Power Brick read as locked (plan 008). Endesga 64 has no darker lemon still readable under the primary text, so the dim is the rust-tan `bf6f4a`. Lemon sits next to gold `ffc825`, but lit side by side a power brick reads paler and greener than a gold brick, so it has no push of its own |
| Danger (red) | `ff0040` | `891e2b` | The loss line, the ring, squares and bar when a ball is lost, and the rings at every ball when the field crosses the line. Not for numbers |
| Bricks (magenta) | `ca52c9` | `622461` | Plain bricks, Bricks upgrade nodes (every special brick's upgrade is in Bricks). On screen, lit, it shows as `ff6afe` |
| Tough, boss and keys (deep violet, `Palette.TOUGH`, `Palette.KEYS`) | `7a09fa` | | The tough brick and the boss, the kinds with no meaning of their own, the boss's kill (its shockwaves and squares), and the keys it drops: the key glyph everywhere (the counters, key prices, the Summary's key line) and the squares where a key lands. Violet reads at about 3:1, so a key count beside the glyph is primary text. On screen, lit, it shows as `7d09ff` |

"Dim" is for inactive states, such as an owned node's fill in that category or an empty slot.

## Brick colour

A brick's colour is its kind, never its HP (`Palette.brick`): a plain brick is magenta, the tough brick and the boss deep violet, a special brick its meaning's colour. HP shows as a hole that grows with each hit (see [art.md](art.md#level-screen)). The board, the level dialog's pictures, the Summary's swatches and the break squares all take it from there, so they always agree. Every brick is lit alike, at the same boost.

Until the hole (plan 050), HP showed as colour steps: 1 HP magenta, 2 `db3ffd`, 3 `f389f5` and 4 and up deep violet. Magenta and deep violet stayed. The top step was `fdd2ed` once: lit, it showed as `ffd4ef`, almost white, and level 3's two rows of it outshone the ball.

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
