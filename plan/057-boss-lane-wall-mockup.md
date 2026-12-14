---
id: 057
title: Mockup of the boss in a clear lane with the back wall riding on it
status: ready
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

## Notes
