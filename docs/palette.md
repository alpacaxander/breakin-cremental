# Palette

Theme: a modern take on arcade and Atari (see "Art & audio" in `design.md`). Flat, lit colours on a near-black base, with bloom on top.

Source: [Endesga 64](https://lospec.com/palette-list/endesga-64) by ENDESGA. The game uses a subset of it: about 11 lit colours, with neutrals and dim shades for everything else. Every value below is provisional.

## Rules

- **Base:** the background is `0e071b`, a near-black and never pure black, so glow has something to brighten.
- **One hue per meaning.** A hue never appears outside its meaning (Burn's orange, below, is the one exception). Effects (sparks, particles, pop-ups) take the hue of whatever made them.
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
| Walls, disabled buttons, the web view's frame and dots, a key node's resource frame while it can't be bought | `2a2f4e` |
| Panel borders, unlit connections, a preview node's border | `424c6e` |
| Paddle body | `657392` |
| Secondary text | `92a1b9` |
| Primary text | `c7cfdd` |

## Level tints

Each level picks a tint in its scene (`tint`): its whole screen's background, its backdrop and its walls take it, so screenshots of the levels differ. Violet is the neutrals above. Sea and rust are darks picked in the backdrop mixer, and levels 4 to 10's the owner's picks from 362's backdrop versions (378); all are outside Endesga 64 and, like the neutrals, never glow.

| Tint | Background | Light (vignette, motif) | Speck (dust, clusters, walls) | Level |
|---|---|---|---|---|
| Violet | `0e071b` | `2a2f4e` | `2a2f4e` | 1 Columns |
| Sea | `050f1c` | `0c2e44` | `123448` | 2 March |
| Rust | `120909` | `391f21` | `44261f` | 3 Checkerboard |
| Moss | `08110b` | `1d3a23` | `24402a` | 4 Scatter (341, Halftone) |
| Olive | `0c0d06` | `30331a` | `36381c` | 5 Stairs (344, Stripes) |
| Drab | `0b0c05` | `2a2c12` | `33351a` | 6 Jostle (360, Braces) |
| Teal | `0a1213` | `213b3a` | `29403f` | 7 Teeth (352, Battlements) |
| Indigo | `080a22` | `30205a` | `2c2352` | 8 Invaders (355, Tracks) |
| Sea green | `04120e` | `0f3a2e` | `14402f` | 9 Locks (358, Hazard) |
| Umber | `120c07` | `3a2817` | `44301d` | 10 Blocks (347, Frames) |

## Meanings

Blue is both the player and "a positive effect for the player".

| Meaning | Lit | Dim | Used for |
|---|---|---|---|
| Ball | `ffffff` | | The ball and its trail and nothing else, a ball a splitter adds included |
| Player and good for the player (sky blue) | `00cdf9` | `0069aa` | Paddle stripe, cursor, selection, buttons, the clear's title, the paddle hit's ring, the Return Lane's edge marks (dim), the Shield (its lit face and strips, its charging body dim), the ring at a ball a splitter adds, a splitter brick (whole and small), a booster brick (`Palette.BOOSTER`: its chevrons and One-Way face lit, its body dim; a spent chevron `0c2e44`, `Palette.BOOSTER_SPENT`, the one shade of its own), Explosion (the blast's rings, pool and squares), Chain Lightning's arcs and a charged ball's static squares, Frag's shards, Procs upgrade nodes. The logo keeps its cyan (below). Blue reads apart from the ball's white because no lit colour paler than it is used: its red channel stays at 0, and lit it shows as `00d2ff`, blue-green beside the ball |
| Logo (cyan, `Palette.LOGO`) | `0cf1ff` | | The logo's "BUST THE" ([art.md](art.md#main-menu)) and the trailer card's letters, and nothing in play. Since 159 the player's sky sits near it: lit sky shows `00d2ff` to its `0cf1ff`, so on the menu the PLAY button under "BUST THE" is nearly its colour. It stays until the owner decides (158) |
| Coins (amber) | `ffa214` | `8a4836` | Coin counter, coin pop-ups, the cash-out's landing squares, prices: what you spend. Also a coin-priced node's resource frame on the web: lit while it can be bought, in the dim while not. It is the combo heat's cool end, as gold was, so a fresh combo still reads as money. Its dim is also the combo's: the ×1 at no combo and the window bar's empty part |
| Combo heat (amber to red) | `ffa214` · `ed7614` · `ea323c` | `8a4836` | The combo: its count, its ×N, its window bar and every combo effect (the mark on hits and its doublings, the step flare, the cash-out's ring and squares). The cash-out's number is in it too and cools to amber as it flies to the coins. One fire that runs through the three stops (gold, its old first stop, goes; `Fx.heat_of`: 0 at a combo of 1, 1 from 160), blended between them in sRGB (`Palette.fire`). Numbers (`Palette.fire_text`) run 0.2 of heat behind and stop short of red, which is under the 7:1 contrast text needs. Coins and their pop-ups stay amber at every heat |
| Burn (orange) | `ed7614` | | A burning brick's glowing hole edge and its sparks. It shares the heat's orange, so a burn reads as heat: the owner picked it knowing that, the one exception to one hue per meaning |
| Danger (red) | `ff0040` | `891e2b` | The loss line, the ring, squares and bar when a ball is lost, the squares of a level brick that crosses the line and the ring at the paddle it shrinks, and the rings at every ball when the boss crosses it. Not for numbers |
| Bricks (magenta) | `ca52c9` | `622461` | Every plain level brick and a Vault's ring. On screen, lit, it shows as `ff6afe` |
| Explosive brick (brick red, `Palette.EXPLOSIVE`) | `c64524` | | An explosive brick (Explosion), and nothing else: the user asked for red. Danger's `ff0040` is a pinker red and the heat's top `ea323c` sits between them; brick red leans to orange, so it reads as a brick, not as the loss line. Lit, it shows orange-red. Not yet seen by the user |
| Boss and keys (deep violet, `Palette.KEYS`) | `7a09fa` | | The boss, its kill (its shockwaves and squares), and the keys it drops: the key glyph everywhere (the counters, key prices, the Summary's key line), the squares where a key lands, and a key node's resource frame on the web while its key copy can be bought. Violet reads at about 3:1, so a key count beside the glyph is primary text. On screen, lit, it shows as `7d09ff` |
| Gold (`Palette.GOLD`) | `ffc825` | `5d2c28` | A Vault's core and the gold it pays, the third resource ([bricks.md](design/bricks.md#vaults)): the core on the field, the Stack glyph everywhere (the HUD's and the upgrade screen's gold counters, gold prices on cards, the Summary's Vaults row and its swatch, and a gold-priced node's resource frame, lit, or in the umber dim while it can't be bought), and the Income category's nodes (`Palette.GOLD_DIM`, umber, their dim; meaning `income`): Income is coins and gold a round, so it takes the resource's colour (192; the gold upgrades were a Gold category in it until then, 117). On the web it sits near Hits' lemon. It sits beside the coins' amber, so a gold count beside the glyph is primary text, as the keys' is. Lit, it shows yellow. Not yet seen by the user in the game |
| Damage nodes (coral, `Palette.DAMAGE`) | `f5555d` | `571c27` | Damage upgrade nodes, and nothing in play. Coral stays apart from danger's `ff0040` and the heat's `ea323c` by being lighter and warmer, and neither shows on the upgrade screen. Lit, it shows as `ff6b75`. Not yet seen by the user |
| Hits nodes (lemon, `Palette.HITS`) | `ffeb57` | `bf6f4a` | Hits upgrade nodes (meaning `hits`; Speed's until 192), and nothing in play since 157 made the booster brick sky (the Valve, 155), so nothing in play is lemon. The dim reads rust-tan, near the combo's heat; only an owned node's fill takes it. |
| Control nodes (green, `Palette.CONTROL`) | `99e65f` | `1e6f50` | Control upgrade nodes (meaning `control`; Survival's until 192), and the shove brick (`Palette.SHOVE`): Shove is a Control upgrade, so its brick takes Control's green. No other brick or thing in play is green. Not yet seen by the user |

"Dim" is for inactive states, such as an owned node's fill in that category or an empty slot.

Crit has no hue: the ball swells in its own white and the chips are the brick's. Shove's push has none either: the field's step back is the advance's look; only the shove brick is green.

## Brick colour

A brick's colour is its kind, never its HP (`Palette.brick`): every plain level brick is magenta, an explosive one brick red, a splitter blue (the player's: it is good for the player), a shove brick green (Control's), a booster sky (its dim body with lit chevrons: a splitter is solid lit sky), a Vault's ring magenta and its core gold, the boss deep violet. A brick the boss lays is a ghost on its way (415): its kind's colour unlit, drawn hollow, no new colour. HP shows as a hole sized by the share of its HP lost (see [art.md](art.md#level-screen)). The board, the level dialog's pictures, the Summary's swatches and the break squares all take it from there, so they always agree. Every brick is lit alike, at the same boost.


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
