---
id: 126
title: Mockup of Moss, a 1×1 brick that spawns new 1×1 bricks nearby
status: running
kind: explore
parent: 113
---

## Original ask
> Moss sounds good for a 1x1 brick that spawns a new 1x1 brick nearby. Create mockups for this.

(Moss, from the chat: a brick that spreads into the empty cells beside it every few seconds until it is broken, so the field fills itself in. See 113.)

## Intent
Show the user Moss growing through a level's field, so they can judge its look and how it spreads.

## Done when
- A round in the gallery (`plan/mockups-ball/r/126-1-*.html`, linked from `plan/mockups-ball/index.html`) animates Moss on a level's pattern under a ball: 1×1 bricks spawning new 1×1 bricks nearby over time, and being broken.
- A few variants of how it looks and spreads.
- Notes describe each variant and ask the questions it raises (such as how fast, where they may grow, what stops it, what it pays and its upgrades).

## Decided
- Moss is a 1×1 brick that spawns a new 1×1 brick nearby.
- The bricks it spawns are Moss too and spread in turn (asked in planning: "Yes, it spreads on").

## Your call
- Its colour or look within `docs/palette.md` and `docs/art.md`, and the variants to show.

## Pointers
- `docs/design/levels.md` (the advance, the loss line), `docs/design/bricks.md` (Burn's spread to bricks sharing an edge), `docs/palette.md`.
- `plan/mockups-ball/index.html`; `plan/096-measure-ball-build.md` Notes link the published gallery.

## Feedback
- Round 1: "126 moss should be 1x1 bricks. Show me some better green options."

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m126-1 (`plan/mockups-ball/r/126-1-moss.html`). Live on level 2's Pairs, advancing on its 1.2 s beat with the loss line; the ball plays itself. Moss is a 1×1 cell (16 × 32 units, half a brick); a pair brick that rolls Moss (7% here) becomes two moss cells. A new cell grows out of the edge it shares with its parent over 0.25 s, and a cell glows up for 0.3 s before it grows. It never grows onto the ball, past the loss line or out of view. Moss has 1 HP and pays 1 a hit times the combo, as the bricks' hits do; a moss cell that crosses the line breaks in danger red, as a brick does (the paddle doesn't shrink in the mockup). No boss.
- **Spread.** A Creep: each cell on its own timer (the rate ±30%) grows one cell into a random free neighbour; growth doubles, so at 2 s it covers much of the field in 20 s. B Pulse: every cell grows at once on a shared beat, in waves you can read and time. C Runner: each cell grows once and dims, then its new tip carries on (70% straight), so moss draws vines that grow linearly, not doubling, and break when the ball cuts a tip.
- **Where.** X Anywhere free beside it (up, down, either side). Y Never toward the paddle, so it grows only up, down and back; the advance still carries it to the line. Z Only into the rows the pattern's bricks stand in, so it fills the gaps between Pairs' bricks and keeps the pattern's shape.
- **Look.** 1 Green `5ac54f` (Endesga, a darker green than the shove brick's `99e65f`, which palette.md says is the only green in play). 2 Lime `d3fc7e` (Endesga; 117's C used it for Bits, and it sits between Survival's green and Speed's lemon). 3 Magenta, as a plain brick, told apart only by its half-height shape. The Kinds sheet shows each beside the plain, explosive, splitter and shove bricks.
- Questions:
  1. Which spread, A, B or C, and how fast (1, 2 or 4 s, or slower)?
  2. Where may it grow: X, Y or Z? Into the moat, beside the boss, or past the pattern's front?
  3. Which look: green (and the shove brick keeps its green?), lime or magenta?
  4. What stops it: only breaking it, or also a cap (a number on the field, or a number of children each), a lifetime, or a pause while the ball is near?
  5. Where does it come from: a brick that rolls Moss as it is made (as Explosion's and Shove's rolls do), and does it become one cell or two? Or does it grow from the empty cells beside a brick?
  6. What does it pay and how tough is it: its column's HP, a share of it or 1 HP; coins times the combo as any level brick?
  7. Does a moss cell that crosses the loss line shrink the paddle as a level brick does? At Creep's rate it would cross often.
  8. Its upgrades: a chance per copy (Moss), a faster rate, more children, or richer moss? Which category: Survival (its green), or a new one for the 113 bricks?
  9. With the procs: does Burn's spread pass through moss (it shares edges), and does Explosion's blast clear it?
