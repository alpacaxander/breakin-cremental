---
id: 047
title: Mockup of the play screen with a bigger arena
status: done
kind: explore
parent: 046
---

## Original ask
> With the changes being worked on right now the play area can give more room to the actual arena since there is less information needed on the screen. Specifically, What info must be on the screen with the new design in order of importance?

> 1. This should be only shown when bricks get close to it. Update ticket if needed.
> 2. The power queue can be a set of icons behind the paddle and maybe some hint to use it when powers are first introduced.
> 3. Not needed.

(1 is how close the field is to the loss line; 2 the power queue; 3 a readout of spare balls left.)

## Intent
With no timer, Setup, score target or placeable tray, the play screen needs much less around the arena, so the arena can take more of the screen. The mockup shows the play screen laid out for the redesign: the loss line's glow appears only as bricks near it; the power queue is a set of icons in the strip behind the paddle, with a hint to use it the first time powers appear; there is no readout of spare balls. What is left of the HUD (the combo and the round's coins, the parts with a job left) is fitted around the bigger arena.

## Done when
- A round in the mockups artifact shows the play screen at 1280 × 720 with the arena larger than today's, in a few layouts to pick from.
- It shows the loss line hidden with the bricks far off and glowing as they near it, the power queue as icons behind the paddle, and the first-time hint for the queue.
- Notes list what each layout keeps, moves or drops, and the questions for the user.

## Decided
- The loss line shows only as bricks get close to it (ticket 028 builds this).
- The power queue is a set of icons behind the paddle, with a hint to use it when powers are first introduced.
- No readout of spare balls left.
- No timer, SETUP, score against a target, placeable tray or footer pieces for them.

## Your call
- How much bigger the arena gets, and how. The grid is 2:1 (columns = rows × 4), so the screen's width limits it: today ~1094 px wide (58 paddle lane, 1024 grid, 12 walls) by 524, which grows to ~1.17× at most edge to edge. A variant that changes the aspect or the lane is fine to show, marked as such.
- Where the combo and coins go, and their size; whether the level's name or a brick legend stay anywhere.
- The queue icons' look, how many show, and the hint's words and place.
- Whether to show the boss's HP or distance; ticket 048 handles how HP looks, so keep it light here.

## Pointers
- `docs/design/redesign.md` — the redesign: the advance, the loss line, the power queue.
- `docs/art.md` — "Level screen" (today's HUD, footer, strip behind the paddle, charges in reserve) and "Arena zoom".
- `docs/palette.md` — colours and their meanings.
- `src/level/hud.gd`, `src/level/arena.gd` — today's HUD and arena drawing.
- `tests/out/shots/` — screenshots of today's game, if present (`tests/run.sh shots level` makes them).

## Feedback
> Give me a version of 'C - One-line HUD, taller grid (changes the grid rule)' where the header row matches the proportions / size of the round 3 upgrades mockup.

Round 2: layout C only, its HUD row sized and proportioned like the top bar of `plan/mockups/r/049-3-upgrade-web-card.html`.

> Give me some iterations on the play screen with what and where things are on the top bar.

Round 3: several variants of round 2 that differ in what the top bar holds and where each piece sits.

> Give me a version with the pause button and the combo multiplier in the middle.

Round 4: one bar, from round 3: a pause button, with the combo multiplier in the middle.

> Create a ticket to implement this and mark the ticket as ready. Coins hould show your balance.

Closed: ticket 052 builds round 4.

## Notes

**Round 1:** https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m047-1 (file `plan/mockups/r/047-1-play-screen.html`). Three layouts on level 1, all live: Far / Near / First power presets, a Field slider that moves the bricks toward the loss line, a Queue slider (0–12), the first-time hint and today's arena as a dashed box.

What each layout keeps, moves or drops:

- **A, today's HUD, arena 1.125×.** Arena 1223 × 588 at (28, 112), cells 18 × 36 (whole pixels), 12% bigger each way. Keeps today's HUD row (y 10–96): combo centre, coins right, the level's number and name small on the left where time was. Queue: a column up from the bottom wall, where charges sit today. Hint: on the HUD's centre line, in place of the combo while it shows. Drops time, the ability readout and the whole footer (legend, score).
- **B, edge to edge, combo by the paddle.** Arena 1280 × 615 from y 105, zoom 1.177, the most a 2:1 grid can get; cells 18.8 × 37.7, so fractional pixels. The combo moves to the top left, over the paddle side; coins stay right; a thin boss HP bar sits in the centre. Queue: rides behind the paddle and moves with it, five fit along it, then "+n". Hint: a small panel in the arena beside the queue. Drops the level's name, legend and footer.
- **C, one-line HUD, taller grid. Changes the grid rule:** columns = rows × 3.75 (60 columns on 16 rows). Arena 1278 × 652 from y 68, zoom 1.25, cells 20 × 40 (whole pixels), 25% bigger. HUD is one 68 px line with 56 px numbers: combo left, coins right. Queue: a column down from the top wall. Hint: in the arena. Drops the level's name, boss bar, legend and footer.

What I chose (shared by all three):

- **Loss line:** a 2-unit line in danger red at 4 brick widths right of the paddle's face. It's hidden while the nearest brick is 8 brick widths (128 units) or more past the line. Its opacity and glow ramp up to full at contact, and it flickers in the last quarter (off under reduced motion). 028 owns the final look.
- **Queue icons:** ball-sized (12 units) lemon glyphs drawn from a 6 × 6 square grid, one per power (Zap bolt, Blast burst, Valve bar and chevron, Volley shots, Multiply four squares). The next to fire is 16 units and lit, and the rest are in the abilities' dim (`bf6f4a`). Every power caught is shown (about 26 fit in a column), except B's riding stack.
- **Hint:** "Click or Space fires your Zap" (Lead style) over "Caught powers wait behind the paddle and fire in order" (secondary). It shows the first time a power is caught, and the icon does the hint swell.
- **Boss:** shown in the field as a plain deep-violet square (048 decides the HP look). Only B has a HUD readout, a thin HP bar. None of them shows distance.
- **Legend:** dropped everywhere.

Questions:

1. Which layout, A, B or C? Mixing is fine, e.g. "B's arena with A's HUD".
2. Is C's grid change (columns = rows × 3.75) worth 25% bigger against B's 17%? It touches every level's size rule.
3. For the queue, which do you want: a column from the bottom wall (A), riding behind the paddle (B) or a column from the top wall (C)? And dim for queued and lit for next, or all lit?
4. Should the hint sit on the HUD line (A) or in the arena beside the queue (B, C)?
5. Should the boss's HP be on the HUD (B's bar), or only on the boss itself?
6. Keep the level's name anywhere during play (A keeps it top left), or only on the Summary?

**Round 2:** https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m047-2 (file `plan/mockups/r/047-2-play-screen.html`). Layout C only, its top bar measured from 049 round 3's: 84 px tall, x 24–1256, pieces centred on the line. The same controls as round 1.

What I chose:

- **Bar:** the combo takes the title's place and size (×N at 56 px Jersey 10, its count at 24 px beside it, the 6 px window bar under both); coins take the money's place and size (40 px with a 16 px coin glyph), right-aligned at 1256. No pause button: Esc pauses and the game has none today.
- **Arena:** 1215 × 620 at (41, 88), after 049's 4 px gap under the bar, zoom 1.1875, cells 19 × 38: whole pixels, 19% bigger than today each way (round 1's C was 25% with a 68 px bar). Its back wall lines up with the bar's right edge; the paddle side starts at x 41. Filling the height to y 720 would need zoom 1.21 and fractional cells, so I kept whole pixels and a 12 px margin at the bottom.
- **Text cut** for the new Text rule: the COMBO · HOT and COINS labels (the fire colour and the coin glyph say it), and the hint's second line. The hint is now "Click or Space fires your Zap" alone.

Questions:

1. Is this the bar you meant? If so, I'll call C settled.
2. Whole pixels (zoom 1.1875, 12 px left under the arena) or fill to the bottom edge (zoom ~1.21, fractional cells)?
3. Round 1's questions 2 to 6 (the grid change, the queue's place and colours, the hint's place, the boss's HP, the level's name) stand, as far as this round doesn't answer them.

**Round 3:** https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m047-3 (file `plan/mockups/r/047-3-play-screen-bar.html`). Round 2's arena, grid and 84 px bar, with six top bars. Each one keeps round 2's sizes: the combo at 56 px (count at 24, window bar under it), coins at 40 px.

- **A:** the combo centred on the screen, coins right, nothing on the left.
- **B:** the combo on the left with its tier word after the count (16 px Silkscreen in fire: WARM, HOT, BLAZING, MELTDOWN), the boss's HP centred (a 16 px violet square, then a 320 px bar), coins right.
- **C:** the level's picture on the left (as in 049 round 4's level dialog, 146 × 38), the combo centred, coins right.
- **D:** the combo on the left, the boss's distance centred (a 360 px track with the loss line as a red tick on the left and the boss as a violet square that moves with Field), coins right.
- **E:** a pause button on the left (44 px, where the upgrade screen has its back button), the combo beside it, coins right.
- **F (against Decided):** the combo on the left, the power queue centred in the bar (the next power 32 px and lit, then up to 8 more at 24 px, then "+n"), coins right. The queue leaves the arena, and the hint points up at it from under the bar.

What I chose: the coins number is the same in every variant, and the screen doesn't say whether it is the balance or the round's take. No variant has more than three pieces.

Questions:

1. Which bar: A to F? Mixing is fine, e.g. "B's tier word in A".
2. Coins in the bar: the balance (as today and on the upgrade screen) or only this round's coins?
3. Boss: HP (B), distance (D), both, or neither, now that the loss line glows as the field nears it?
4. Is a pause button worth having on screen (E), or is Esc enough?

**Round 4:** https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m047-4 (file `plan/mockups/r/047-4-play-screen-pause.html`). One bar, from round 3's E, on round 3's arena, grid and 84 px bar: the pause button on the left (44 px, as before), the combo's ×N centred on the screen at x 640, coins on the right.

What I chose:

- **The count stays** beside the ×N (24 px), but it doesn't push the ×N off centre: the ×N itself sits on the centre line and the count hangs to its right. The window bar sits under both, centred.
- **Coins stay** on the right at 40 px with the coin glyph, as the balance (round 3's question 2 is still open).
- Nothing else is in the bar: no tier word, boss readout or level name.

Questions:

1. Is this the bar? If so, I'll call the top bar settled.
2. Keep the count beside the ×N, or drop it and show only the multiplier?
3. Round 3's question 2 (coins as the balance or only this round's take) and question 3 (the boss's HP or distance) stand.
