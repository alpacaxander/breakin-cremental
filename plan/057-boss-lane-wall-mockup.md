---
id: 057
title: Mockup of the boss in a clear lane with the back wall riding on it
status: done
kind: explore
parent: 046
---

## Original ask
> 1. The boss doesn't really feel impactfull or reall interresting at all. The player doesn't has as much agency to target the boss. This may be fixed by moving the back wall up with the boss. This will make it so the balls don't get stuck spending a lot of time traveling between the boss and the back wall when the boss gets close.

> 'Give the boss a clear lane' Good idea, we should tweek the boss design at least a little in how it fits into each level.

("Give the boss a clear lane" was Claude's suggestion: thin out or stop the pattern in the boss's rows, so the player can see it and aim at it.)

## Intent
Today the boss is buried in its level's pattern, with bricks in front, above and below it (ticket 030), so the player can't aim at it and it dies to stray hits. The mockup shows the boss fitted into each of the three levels so that it has a clear lane the player can aim down, and the back wall moving up with the boss, so balls don't spend their time crossing the empty space between the boss and the far wall.

## Done when
- A round in the mockups artifact shows the late phase of each level (Columns, Pairs, Checkerboard) with the boss in view, in a few variants of how the lane and the pattern around the boss look.
- It shows the back wall riding on the boss as the field advances (animated, or as steps), from the boss coming into view to near the loss line.
- Notes say what each variant does, how the boss phase differs per level, and the questions for the user.

## Decided
- The back wall moves up with the boss.
- The boss gets a clear lane, and its fit is tweaked per level.
- Use the decided colours: the boss is violet. Gold bricks are gone, so draw none (ticket 060 mocks up the rest of the palette).

## Your call
- What "clear lane" means per level: empty rows in front of the boss, a gap in the pattern, the pattern stopping short, or something else.
- When the wall starts following (as the boss comes into view, as the field's far end does, ...) and what happens to bricks behind the boss.
- Whether the boss's size or shape changes per level.

## Pointers
- `docs/design/redesign.md`: "The boss", "Levels", and Decided entries 030 and 044 (the boss's place, size and HP per level).
- `levels/`: the level scenes (`level_1.tscn` and the others), each pattern and its `length`.
- `src/level/arena.gd`: how the walls, bricks and boss are drawn.
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen (top bar, arena size) to draw on.
- `tests/out/shots/level/play_boss.png`: today's boss, buried in Checkerboard.

## Feedback
> 57: A moat but make the moat only 4 columns.

> Create implementation tickets for the first 3 decisions and mark as ready.

Closed: ticket 061 builds A, with a 4-column moat.

## Notes
Round 1 (`r/057-1-boss-lane-wall.html`, #m057-1). Buttons pick the level, Play runs the field a column a tick from the boss 2 columns into view to 2 columns off the loss line, and a checkbox swaps the boss size. It's drawn on 047 round 4's arena (columns = rows × 3.75; Columns 12 rows, Pairs 16 as the 052 build has it, Checkerboard 20). The front is mostly broken, as in a late round. Bricks are drawn only in HP steps 1 to 3: step 4's deep violet is the boss's colour (that's for 060).
- **The wall, in every variant:** it stays at the grid's edge until the boss's back reaches it, then rides on the boss's back to the line. The top and bottom walls end at it, so the arena shrinks. Nothing exists behind the boss: the level is generated to end at its back face, so no bricks are cut off or dropped.
- **A Moat:** the pattern stops 12 columns short of the boss, across the whole height, and nothing stands beside the boss. It gives the clearest aim and the shortest trips. Late on, the boss is alone in a small box.
- **B Corridor:** for the last 40 columns the pattern skips the rows the boss covers, and it goes on above and below the boss up to its back. Columns get split into stubs above and below the lane, Pairs loses the pair rows the boss covers, and Checkerboard loses the squares in those rows. The lane is aimable, but a missed shot still hits bricks, so the combo keeps going.
- **C Fade:** the pattern thins out over the last 36 columns (twice as fast in the boss's rows) and stops 4 columns short. It's the softest of the three, with a lane that opens up gradually rather than having a hard edge.
- **Boss size:** 8 × 2 everywhere (today) against a third of the height (Columns 8 × 2, Pairs 12 × 3, Checkerboard 16 × 4), which keeps it about 200 to 240 px on screen at every level. At 8 × 2, Checkerboard's boss is about half that.
- **Questions:** which lane, A, B or C (or one per level)? Should the boss be a third of the height? Should the wall lock when the whole boss is in view, as drawn, or not until the boss is a set distance in? With the wall on its back, should the boss's HP (044) be retuned, now that a ball's trip is shorter?
