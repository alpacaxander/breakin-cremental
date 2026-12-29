---
id: 126
title: Mockup of Moss, a 1×1 brick that spawns new 1×1 bricks nearby
status: cancelled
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
- Round 2: "126 the moss should be a 1x1 square, not the size / shape of 1 brick."
- Round 3: "Mark moss as backlog to come back to in the future."

> Mark 127, 126, 096 as cancelled or done

(Cancelled: Moss was never built.)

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
- Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m126-2 (`plan/mockups-ball/r/126-2-moss-bricks.html`). Round 1 with each moss a whole brick: 16 × 64 units, drawn at 14 × 62 as a plain brick, on the bricks' own grid. Read "1x1 bricks" as one brick by one brick, not a 16 × 16 square (117's "1 × 1 squares"); say if you meant the square. A moss brick grows into the free brick-sized cell beside it: a column either side, or a brick (2 rows) up or down. A pair brick that rolls Moss is one moss brick. Spread A/B/C, where X/Y/Z, the rate, the 1 HP, the pay and the loss line are as in round 1.
- **Greens** (all Endesga 64; the Kinds sheet shows each as a 2 × 2 cluster beside the plain, explosive, splitter and shove bricks): 1 Survival `99e65f` lit, the same green as the shove brick. 2 Emerald `33984b` lit, deeper and cooler than the shove brick, so the two read apart. 3 Pine rim: a dark `1e6f50` body inside a lit 2-unit `99e65f` rim. 4 Lichen: lit `33984b` with five lit 2 × 2 lime `d3fc7e` specks, fixed for each cell. 5 Matte: `1e6f50` unlit, a dull growth that never glows, so it sits under the lit bricks. 6 Hollow: a lit `5ac54f` outline around the backdrop. Round 1's `5ac54f` fill and lime were dropped.
- Round 2 questions (round 1's questions 1, 2 and 4 to 9 are still open):
  1. Which green, 1 to 6? If 1, does the shove brick change colour, or do the two share Survival's green?
  2. Is moss lit like every other brick (1 to 4, 6), or is it the one brick that stays unlit (5)? palette.md says every brick is lit alike.
- Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m126-3 (`plan/mockups-ball/r/126-3-moss-squares.html`). Round 2 with each moss a square: 16 × 16 units (a quarter of a plain brick, one grid square, the size of 117's Vault squares), drawn at 14 × 14. A moss square grows into the free square beside it: either side, up or down. Spread A/B/C, where X/Y/Z (Z now means the squares inside the pattern's brick rows), the six greens, the rate, the 1 HP, the pay and the loss line are as in round 2. Lichen has two specks a square instead of five.
- **Seed** (new, my call): a brick that rolls Moss (7%) becomes either 1 one moss square in a random quarter of its slot, the rest left empty, or 4 four moss squares filling the slot. With 4, the field fills about a third faster.
- Round 3 questions (round 1's 1, 2 and 4 to 9 and round 2's 1 and 2 are still open):
  1. Is 16 × 16 the square you meant, or a bigger one (32 × 32, two columns by one row)?
  2. Seed 1 or 4: does a brick that rolls Moss become one square or four?
  3. At this size the field holds four times as many moss cells. Should each square pay less than a brick's hit (1 coin times the combo here), or the same?
