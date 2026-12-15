---
id: 060
title: Mockup of fewer colours, with blue for the player
status: done
kind: explore
parent: 046
---

## Original ask
> 5. Too many colors on screen. We should review the usage of colors that appear on screen. Give me a chart.

> Violet being for the boss / keys is good. Also make sure keys match the boss colors.
> Gold I think we can scrap all together for the time being. It is just too much clutter to be worth it.
> Lemon / power bricks should move to blue. Blue should be the official indicator for 'possitive effect for player'. While we are at it, lets explore removing cyan and switching it to blue so blue is 'player'
> We need symbols or something to distinguish different 'blue' things. Move green to blue.
> Amber, orange, red are good.
> Danger red is good.

(Claude's chart measured a late level 3 field: magenta 49% of lit pixels, gold 19%, violet 16%, lemon 9%, blue 4%, cyan 2%, green 1%. Gold and lemon read alike on bricks.)

## Intent
The field shows too many hues. The palette collapses so each hue has one job: violet is the boss and keys; gold goes; blue means "a positive effect for the player", taking in the power bricks (lemon) and the knockback brick (green), and, to explore, the player's own things (cyan) too. The blue things are told apart by symbols. The combo's amber-orange-red and danger red stay. The mockup shows the new palette on the play screen and wherever else the change shows, so the user can judge it.

## Done when
- A round in the mockups artifact shows a late-game field (every special brick kind, the boss, the paddle, ball, combo and queue) in the new palette, beside today's for comparison.
- It shows two variants at least: the player stays cyan, and the player becomes blue.
- Each blue thing has a symbol that tells it apart from the others at its size in the arena.
- It shows the upgrade web's categories in the new palette (Arena was cyan, Powers lemon).
- A chart lists each hue, its one meaning, and every thing drawn in it.
- Notes list what moved, the open questions, and what in `docs/palette.md` would change.

## Decided
- Violet: the boss and keys. Keys match the boss's colour.
- Gold is scrapped for now, gold bricks with it.
- Power bricks move from lemon to blue. Knockback moves from green to blue.
- Blue is the colour for "positive effect for the player". Explore removing cyan so blue is the player's colour too.
- The blue things need symbols to tell them apart.
- Amber, orange and red (the combo's heat) stay. Danger red stays.

## Your call
- What colour coins take once gold is gone, and where the heat ramp starts (it began at gold). Show options if it's open. *(The user didn't say.)*
- Whether lemon survives anywhere (drops, the queue, fired powers), or goes with the power bricks. Show options if it's open.
- How the upgrade web keeps its three categories apart if Arena and Powers both go blue.
- The symbols' design, drawn from squares, on the 16-unit icon grid the web glyphs use.
- Plain bricks stay magenta unless there's a reason to change them; say so if there is.

## Pointers
- `docs/palette.md`: every colour and its meaning today.
- `src/ui/palette.gd`: the same in code.
- `docs/art.md`: "Rules", "Level screen", "Upgrade screen".
- `src/kinds/`: each special brick kind and its `colour`.
- `plan/mockups/r/047-4-play-screen-pause.html`, `plan/mockups/r/049-6-upgrade-web-back.html`: the settled play and upgrade screens to draw on.
- `tests/out/shots/level/play_boss.png`, `tests/out/shots/level/play_maxed_3.png`: today's late fields.

## Feedback
> 60: Leave undecided / needs input / decision.

> Is there a reason documented for why magenta was decided as the color for bricks?

(None is: magenta came from the first palette, 2026-11-05, with no reason given, and was carried through the purge.)

> Create a new mockup where the bricks are red by default

Round 2: round 1 with plain bricks red by default. Everything round 1 left open stays open: show red bricks under A and B (B1/B2 as in round 1), with round 1's switches. Red already means danger (`ff0040`: the loss line, the ball-lost flash, "can't afford") and is the hot end of the combo's heat (`ea323c`), so show which red the bricks take (a few Endesga 64 reds side by side if the choice is open), how the loss line and a hot combo still read against a red field, and how the tough brick and the violet boss read on it. Notes say what red bricks would cost those other meanings.


On round 2 (2026-12-14, after the ball build's direction was set in tickets 070 to 078):
> 60: Player goes blue; bricks stay magenta;

## Notes
Round 1 (`plan/mockups/r/060-1-palette-collapse.html`, #m060-1): a late level 3 field and an upgrade web, today's palette beside the collapsed one. Three switches change A and B: coins, powers in hand, tough bricks.

- **Today**, for comparison.
- **A:** the player stays cyan. Blue takes the power bricks, Knockback and every special brick. Arena nodes stay cyan and Powers nodes go blue.
- **B:** the player turns blue too (the paddle stripe, buttons, selection, guide line). In the web, Arena and Powers are both blue. **B1** gives Powers nodes a second frame inside. **B2** colours each node like its thing on the field, so the special bricks' nodes go blue too and only the tough brick's node stays magenta.
- **Symbols:** an 8 × 8 picture on the 16-unit grid (even units only), cut out of the brick in the background colour, 12 units square, centred. Splitter Y, Black Hole ring, Cannon block and barrel, Knockback arrow, Zap bolt, Blast burst, Valve wall and ball, Volley fan, Multiply four squares. The Booster stays a dim gate, now with lit chevrons where today's dashed line was. Each power's drop is its brick's square with the same cut-out, and its queue icon is the same picture, lit. The page's chart shows each at the play zoom and at 4×.
- **What moved:** gold is gone (gold bricks become plain). Lemon goes to blue, green goes to blue. Keys move from gold to violet: the glyph and a key node's frame are violet, and the number is in primary text, since violet is about 3:1 against the background. The heat ramp starts at amber, so amber, orange and red, with its dim kept. Coins default to amber, the ramp's cool end, as gold was.
- **To decide:** A or B, and for B, B1 or B2. Coins: amber, lemon or grey. Powers in hand (drops, queue, what they fire): blue, or kept lemon. Tough bricks: violet-magenta `db3ffd` (my pick, so deep violet is only the boss's; it reads close to plain magenta) or deep violet as now. Whether the symbols read at 1×: Blast, Volley and Valve are the weakest, and under real bloom the cut-outs may fill in. A special brick that has lost HP (Splitter Health) would need both its hole and its symbol, which this round doesn't show. In A, cyan `0cf1ff` and lit blue `00b1ff` may run together under bloom.
- **palette.md would change:** the Coins (gold) row goes, and coins and keys move. Time (green) and Abilities (lemon) go, unless lemon is kept. Placeables (blue) becomes "Good for the player" and takes the power bricks, Knockback, drops, the queue, the charged ball's rim, the Zap's bolt, blasts and Powers nodes. The Player (cyan) row either stays (A) or merges into blue (B). Combo heat loses its gold stop. TOUGH (`7a09fa`) becomes the boss and keys, and the tough brick moves if that is picked. The Ability rule about a lemon Power Brick next to a gold brick goes. In code, `Palette.COINS`, `KNOCKBACK` and `ABILITY` and their meanings go or merge, and so does `HEAT[0]`.

Round 2 (`plan/mockups/r/060-2-red-bricks.html`, #m060-2): round 1 with plain bricks red, under Today, A and B, and the web's Today, A, B1 and B2. Round 1's switches stay (Coins, Powers in hand, Tough) and three are added: **Bricks** (which red), **Heat** (×7, or ×60 where the numbers stop and the window bar and the combo's marks are red `ea323c`) and **Front** (far, or the field's front at the loss line, with the line lit). Heat and Front change Today too, so the comparison holds. A **Red against red** board shows each red at the play zoom beside the lit loss line, a hot ×60 HUD and two hot marks, a holed brick, the tough brick, a blue special and the boss's corner, with danger `ff0040` and the heat's red `ea323c` as swatches.

- **The reds** (lit as `ca52c9` shows as `ff6afe`, about ×1.26): `f5555d` coral → `ff6b75` (my pick, the default), `ea323c` the heat's own red → `ff3f4c`, `c42430` deep red → `f72d3c`, `c64524` rust → `f9572d`. Lit, deep red is all but the heat's red, and rust reads orange, next to the heat's orange `ed7614`. Coral is the only one that stays apart from both danger and the heat's hot end, being lighter and warmer. Dim (owned Bricks nodes' fill): `571c27`.
- **The tough brick** gets a third option, **Magenta** `ca52c9` (today's plain colour, the default this round): one step off red, and deep violet stays the boss's alone. Violet-magenta and deep violet stay. On a red field the violet boss reads clearly with any red, better than it did against magenta.
- **Web:** Bricks nodes (and the special bricks' in A and B1) take the red. In B2 the toughness node takes the tough brick's colour.
- **What red bricks cost the other meanings:** the hot combo's mark, its doublings, the step flare and the cash-out ring are drawn in `ea323c`; on a red field they sink into the bricks (on `ea323c` and `c42430` they vanish; on coral they show only where they cross dark gaps), so a hot combo stops showing on the field. The loss line still reads where it is a lone line, but the field reaches it red-on-red, so "a brick is near the line" no longer stands out by hue. The ball-lost flash (a red wash) would tint a field that is red already, and "can't afford" and a placement that doesn't fit become the bricks' family. The red window bar was already close to danger's red; a red field adds a third. And red bricks against danger red mean the colour of what you hit is the colour of what you lose by.
- **To decide (adds to round 1's):** red or magenta for plain bricks; if red, which (coral is my pick); and if red, whether the combo's hot end moves off red (end the ramp at orange, or give the marks a white core) so a hot combo still shows on the field. The ball-lost flash isn't drawn here.
- **palette.md would change (adds to round 1's):** the Bricks row becomes red (`f5555d`, dim `571c27`), the Brick HP table loses magenta as HP 1, and Danger and Combo heat each need a line on how they stay apart from red bricks.
