---
id: 060
title: Mockup of fewer colours, with blue for the player
status: running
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

## Notes
Round 1 (`plan/mockups/r/060-1-palette-collapse.html`, #m060-1): a late level 3 field and an upgrade web, today's palette beside the collapsed one. Three switches change A and B: coins, powers in hand, tough bricks.

- **Today**, for comparison.
- **A:** the player stays cyan. Blue takes the power bricks, Knockback and every special brick. Arena nodes stay cyan and Powers nodes go blue.
- **B:** the player turns blue too (the paddle stripe, buttons, selection, guide line). In the web, Arena and Powers are both blue. **B1** gives Powers nodes a second frame inside. **B2** colours each node like its thing on the field, so the special bricks' nodes go blue too and only the tough brick's node stays magenta.
- **Symbols:** an 8 × 8 picture on the 16-unit grid (even units only), cut out of the brick in the background colour, 12 units square, centred. Splitter Y, Black Hole ring, Cannon block and barrel, Knockback arrow, Zap bolt, Blast burst, Valve wall and ball, Volley fan, Multiply four squares. The Booster stays a dim gate, now with lit chevrons where today's dashed line was. Each power's drop is its brick's square with the same cut-out, and its queue icon is the same picture, lit. The page's chart shows each at the play zoom and at 4×.
- **What moved:** gold is gone (gold bricks become plain). Lemon goes to blue, green goes to blue. Keys move from gold to violet: the glyph and a key node's frame are violet, and the number is in primary text, since violet is about 3:1 against the background. The heat ramp starts at amber, so amber, orange and red, with its dim kept. Coins default to amber, the ramp's cool end, as gold was.
- **To decide:** A or B, and for B, B1 or B2. Coins: amber, lemon or grey. Powers in hand (drops, queue, what they fire): blue, or kept lemon. Tough bricks: violet-magenta `db3ffd` (my pick, so deep violet is only the boss's; it reads close to plain magenta) or deep violet as now. Whether the symbols read at 1×: Blast, Volley and Valve are the weakest, and under real bloom the cut-outs may fill in. A special brick that has lost HP (Splitter Health) would need both its hole and its symbol, which this round doesn't show. In A, cyan `0cf1ff` and lit blue `00b1ff` may run together under bloom.
- **palette.md would change:** the Coins (gold) row goes, and coins and keys move. Time (green) and Abilities (lemon) go, unless lemon is kept. Placeables (blue) becomes "Good for the player" and takes the power bricks, Knockback, drops, the queue, the charged ball's rim, the Zap's bolt, blasts and Powers nodes. The Player (cyan) row either stays (A) or merges into blue (B). Combo heat loses its gold stop. TOUGH (`7a09fa`) becomes the boss and keys, and the tough brick moves if that is picked. The Ability rule about a lemon Power Brick next to a gold brick goes. In code, `Palette.COINS`, `KNOCKBACK` and `ABILITY` and their meanings go or merge, and so does `HEAT[0]`.
