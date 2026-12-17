---
id: 131
title: Mockup of each level's wave movement
status: done
kind: explore
parent: 129
---

## Original ask
> Level 1 should have each column move one at a time right after each other instead of the entire arena at once. Level 2 should have alternating rows moving forward at a time. Level 3 should have rear bricks move up first and interlock with the column (of squares made up of bricks to make the chess pattern) in front of it before the column in front of it moves up.

See 129.

## Intent
Let the user see the three levels' new movement before it is built, and settle its timing.

## Done when
- A round in the gallery (`plan/mockups-ball/r/131-1-*.html`, linked from `plan/mockups-ball/index.html`) animates each of the three levels' patterns advancing in its new way under a ball, with the boss arriving.
- Some odd bodies are on the field in each: a 2×2 and a 4×4 explosive, a Vault, Moss squares, including in level 3's empty squares, so the user can see how they ride along.
- Notes describe each level's timing and ask the questions it raises.

## Decided
- From 129: level 1's column is the 2-wide wall; on level 3 a band moves about a square's width, which depends on the square size at that iteration of the level.

## Your call
- The gap between level 1's walls, level 2's offset between rows, level 3's band timing; how fast the field comes on overall; whether to start from 069's artifact, which already has a column wave and a row cascade.

## Pointers
- `plan/069-brick-movement-mockup.md` (its artifact), `plan/mockups-ball/index.html`.
- `docs/design/levels.md` ("The advance", the boss table, "Layouts"), `docs/art.md` ("Moving level").

## Feedback
- Round 1: "131 level 3 add a back to front option"
- Answers to the planner's list of 9 (1 level 1 spacing and step; 2 level 2 follow and step; 3 level 3 front follows; 4 which back to front; 5 a body in a hole it can't interlock with; 6 pace; 7 square size; 8 a body across two waves moves with the later; 9 warning glow): "1. 0.05, 2 columns 2. Right after, 2 columns 3. Half a cycle. 4. "Pairs back to front, 0.1s" 5. This is fine 6. Today's speed. 7. 8 column squares 8. Right. 9. As now. Build / mark ready". Closed into 132.

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m131-1 (`plan/mockups-ball/r/131-1-wave-movement.html`). Three live play screens, one per level at its own size and zoom, each with the docs' pattern, start column, moat and boss, a bot ball and the loss line. It restarts when the boss crosses or dies. Built new, not from 069: 069 slides the whole field and has no bodies, and the wave rules are most of the work here. Run headless in Node over 300 s on every setting: nothing jammed, and the boss reached the line at ~71, ~106 and ~95 s at pace ×1, close to the table's ~68, ~101 and ~93 s. Not seen rendered in a browser.
- **The model (the same on all three).** Each body is a rectangle of 16 × 16 squares. Each cycle sorts every body into a wave by where it will be once it has made every move it owes. Each wave steps the cycle's distance at its own offset into the cycle. Bodies whose wave has come move front first. A blocked body moves as far as it can and owes the rest, retrying every frame. A ball in its way holds it at most 2 s, then gets carried. **A body that spans waves moves with the later one**, so whatever is in front of it has already gone. A body glows on its paddle side for 0.4 s before its step and while it waits, then slides over about 0.12 s. **Waves: Shown** marks each body's wave with a cyan or lime tick.
- **Pace** keeps today's columns per second (×1) or speeds them up ×1.5 or ×2. The cycle is the step's distance × the level's beat ÷ pace, so a bigger step means a longer cycle at the same speed.
- **Level 1.** A wave is a lane: one wall plus the 6-column gap behind it. Lanes step front to back, **0.05, 0.1 (default) or 0.2 s** apart, **1 column (default) or 2** a step. At 0.1 s the ripple takes about 0.8 s to run back through the field and the boss, so it fits in the 1 s cycle. At 0.2 s one ripple runs into the next.
- **Level 2.** A band is a brick row plus the empty row under it. Band A (brick rows 0 and 4) steps first. Band B (rows 2 and 6) steps **half a beat later (default) or right after (0.15 s)**, **1 column (default) or 2** a step. At 2 columns the bands line up for a moment, then split: a zipper. The 4×4 explosive sits across both bands, so it goes with B. When a B pair is in front of it, it waits alone until that pair moves.
- **Level 3.** Columns of squares pair up from the pattern's front. The rear column of each pair steps a square's width into the front column's holes, which makes a solid band. Then the front column steps **half a cycle later (default) or right after (0.3 s)**. Each column moves a square's width a cycle: 4 columns every 3.2 s at pace ×1. **Pairs** move **together (default)** or **front to back, 0.1 s apart**. **Squares** can be 4 columns (as painted) or 8, to show the band move a square's width either way.
- **Odd bodies.** On each level: a 2×2 and a 4×4 explosive cut out of the bricks (128's rule; it takes 2 hits off every body within 64 or 128 units when it goes off), a Vault (8 one-hit magenta ring squares around a gold core) and clumps of Moss squares (no growth; `5ac54f`, since Moss has no palette entry). Level 1: the Vault and some Moss in the gaps, the 4×4 across a wall and its gap. Level 2: the Vault and Moss in empty rows. Level 3: the Vault in a rear column's empty square, Moss in a front column's empty square and one more. **What that shows on level 3:** a body in a rear column's hole sits behind a filled square of the front column, so it cannot interlock. It waits until the front column moves, then follows. That puts it half a cycle behind its column, every cycle. A rear square whose hole in front holds Moss creeps in as far as it can and finishes when the Moss moves on.
- Questions:
  1. Level 1: how far apart should the walls go (0.05, 0.1 or 0.2 s), and 1 column a step or 2?
  2. Level 2: should the second bands follow half a beat later or right after? 1 column or 2 (the zipper)?
  3. Level 3: should the front follow half a cycle later or right after? Pairs together or front to back? With "right after", the field stands still for most of the 3.2 s cycle and then jumps a whole square: is that the feel you want, or should the cycle be shorter for a smaller step?
  4. Pace: keep today's speed (×1), or should the waves bring the field on faster?
  5. "The square size at that iteration of the level": do you mean the squares grow as the pattern repeats deeper into a round (each copy bigger), or that a later level or Arena Size could use bigger squares? Mixed sizes in one field would need a rule for the seam where they meet.
  6. A body sitting in a level 3 hole it can't interlock with lags half a cycle and then catches up. Is that fine, or should anything in a hole move with the column in front of it?
  7. A body that spans two waves moves with the later one (the level 2 4×4, the boss). Right?
  8. Should the warning glow show on each wave as it is about to step, as now, or once for the whole cycle?
- Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m131-2 (`plan/mockups-ball/r/131-2-wave-movement.html`). Round 1 with level 3's **Pairs** control renamed **Order** and two options added; everything else as in round 1. "Back to front" read two ways, so both are there:
  - **Pairs back to front, 0.1 s:** the pairs ripple from the rearmost (the boss first) to the front, 0.1 s a pair. Inside each pair the rear still steps first and the front follows as **Front follows** says.
  - **Each column back to front, 0.15 s:** no pairs. Every column of squares steps 0.15 s after the one behind it, into the holes of the one in front, so each one interlocks before the one in front moves. **Front follows** does nothing here. On a checkerboard any order is free, because a column only ever steps into the holes of the one in front of it or into empty space. Only the odd bodies wait.
  - Run headless in Node over 300 s on every level 3 setting (squares, front follows, order, pace ×1 and ×2): nothing jammed, and no body owed more than two cycles. The boss reached the line at 91 to 96 s at ×1 and 46 to 49 s at ×2 on every setting. Not seen in a browser.
- Questions (round 1's 1 to 8 still stand):
  9. Level 3: which back to front did you mean, pairs rippling from the back or every column chained from the back? Or should it be the only order?
