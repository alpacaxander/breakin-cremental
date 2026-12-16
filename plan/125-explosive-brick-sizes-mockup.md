---
id: 125
title: Mockup of a 1×1 explosive brick that grows to 2×2 and 4×4, and its cluster blast
status: running
kind: explore
---

## Original ask
> Create another mockup for making the explosive brick 1x1 with upgrades to make it 2x2 and another to 4x4. Also an upgrade which breaks it into sub bricks that spread out through other bricks then explode (smaller explosion).

## Intent
The explosive brick (Explosion, 099) becomes a 1×1 brick, and upgrades grow it to 2×2 and then 4×4. Another upgrade makes it break into sub bricks that spread out through the other bricks and then explode, each a smaller explosion. The mockup shows how each size and the sub bricks look and play, so the user can judge them.

## Done when
- A round in the gallery (`plan/mockups-ball/r/125-1-*.html`, linked from `plan/mockups-ball/index.html`) animates the explosive brick at 1×1, 2×2 and 4×4 among plain bricks, each breaking and blasting.
- It animates the sub-brick upgrade: the brick breaks into sub bricks, they spread out through the other bricks, then each explodes, smaller.
- A few variants where the rules are open (below).
- Notes describe each variant and ask the questions it raises.

## Decided
- The explosive brick is 1×1; one upgrade makes it 2×2, another 4×4.
- An upgrade breaks it into sub bricks that spread out through other bricks, then explode in a smaller explosion.
- Only the brick grows: the blast's reach stays Explosion Size's (asked in planning: "Brick only").
- The sub bricks pass through the other bricks without hitting them, stop in nearby cells, then each explodes (asked in planning: "Pass through, then land").

## Your call
- Whether 1×1, 2×2 and 4×4 are grid squares (16 units each, so a plain brick is 1×4) *(assumed)*, and how a small explosive brick sits among the plain bricks (in a brick's place, beside one, in empty cells).
- How far the sub bricks go, how many there are, and when they explode.
- Its red stays the explosive brick's (`docs/palette.md`).

## Pointers
- `docs/design/bricks.md` ("Procs", Explosion; "Chains"), `docs/art.md` (Explosion's look), `docs/palette.md` (explosive brick).
- `plan/099-explosive-bricks.md`: how the explosive brick was built. `plan/mockups-ball/r/073-1-procs.html`: the picked Explosion look (C).
- `plan/mockups-ball/index.html`; `plan/096-measure-ball-build.md` Notes link the published gallery.

## Feedback
- Round 1: "1x1 explosive should be a small explosion with no fragments. 2x2 should be a medium explosion with 4 1x1 explosive brick spreading out like the existing fragments but sized 1x1 with 1x1 explosions on landing. 4x4 explosive bricks should explode into 4 2x2 bricks to do a 2x2 explosion (including 1x1 fragments from the 2x2 explosion)."

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m125-1 (`plan/mockups-ball/r/125-1-explosive-sizes.html`). Two rows of three scripted panels at level 2's zoom, 4 brick rows of a field with a column gap every fourth column: a ball breaks the explosive brick (1 HP; plain bricks 3, so blast hits show holes) and Explosion C plays, scaled with its reach. Top row: 1×1, 2×2, 4×4. Bottom row: the same three with the sub-brick upgrade. Guides (on by default, a mockup aid) draw the grid's squares and the blast's square, dashed.

My calls:
- **Sizes are grid squares** (16 units): 1×1 is a quarter of a plain brick, 2×2 two columns by half a brick, 4×4 four columns by a whole brick row. All three sit in brick row 1, at the front of the field where the ball has dug in.
- **The red stays brick red** (`c64524`, lit as 115's `ff6a3a`); the sub bricks are the same red, 8 × 8 units (half a square) with a 1 unit rim in the background colour so they show over magenta, a short trail in flight, blinking while they wait.
- **The sub blast is half Explosion's reach** (32 units) and half its look, with 8 squares to the big one's 14.
- **Defaults**: Cut, reach from centre, 4 sub bricks, near (36 to 64 units out), land on empty squares, fire in turn (0.15 s apart, the chain's step, after the last lands), no blast of its own.

Variants (the controls; each restarts the panels):
- **Place.** Cut: the explosive takes its squares out of the plain bricks it sits in, and what is left above and below stays as shorter plain bricks (a 1×1 leaves a 1×1 and a 1×2 in its column). Clear: it takes the whole bricks it touches and the leftover squares stay empty. They differ only for 1×1 and 2×2.
- **Reach from.** Centre: the blast is 64 units from the brick's centre whatever its size (Decided: only the brick grows), so a 4×4's blast reaches only 2 columns past its own sides. Edge: 64 units from its edges, so a bigger brick also blasts wider.
- **Count.** 3, 4, 6, or by size (2, 4, 8 for 1×1, 2×2, 4×4).
- **Go.** Near 36 to 64 units, Far 72 to 120. Each aims at an even spread of angles with some jitter and takes the nearest free square to where it was aimed.
- **Land.** Empty: only squares no brick covers (pattern gaps, the dug-out front, holes the blast left). Anywhere: on top of a brick, inside it.
- **Fire.** On landing (each at once, about 0.35 s out), Together (all 0.4 s after the last lands), In turn (one every 0.15 s).
- **Own blast.** No: the brick only breaks into sub bricks. Yes: it blasts as well, then throws them (which leaves mostly blasted space for Empty to land in).

Questions:
1. Placement: Cut or Clear? Or should an explosive brick only ever be rolled as a whole plain brick's worth, so a 1×1 takes a brick's place with three empty squares?
2. Reach: from the centre (as Decided, a 4×4's blast barely clears its own body) or from the edge?
3. HP: does an explosive brick keep its column's HP at every size, or scale with its area (1×1 a quarter of a brick, 4×4 four bricks)? And does a coin from it pay by that HP?
4. Is the upgrade a step (1×1, then 2×2, then 4×4, 2 copies) or two separate nodes? Is a 4×4 one roll that replaces four bricks, and what happens where it would not fit (pattern edge, a gap)?
5. Sub bricks: which count, distance, landing rule and firing rule? Does the explosive also blast when it has the upgrade?
6. Do sub bricks scale with the parent (more of them, or bigger, for a 4×4) or stay fixed? Can a sub blast set off another explosive brick (by the chain rule it would)?
7. Do sub bricks that land in empty squares count as bricks the ball can hit, or are they only fuses?
