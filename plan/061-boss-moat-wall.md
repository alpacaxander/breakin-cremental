---
id: 061
title: The boss stands behind a 4-column moat, with the back wall on its back
status: running
kind: build
parent: 027
---

## Original ask
> 1. The boss doesn't really feel impactfull or reall interresting at all. The player doesn't has as much agency to target the boss. This may be fixed by moving the back wall up with the boss. This will make it so the balls don't get stuck spending a lot of time traveling between the boss and the back wall when the boss gets close.

> 57: A moat but make the moat only 4 columns.

## Intent
Build variant A ("Moat") of mockup 057, round 1, with a 4-column moat in place of the mockup's 12. Each level's pattern stops 4 columns short of the boss, across the whole height, and nothing stands beside the boss, so the player can see it and aim at it. The back wall stays at the grid's edge until the boss's back reaches it, then rides on the boss's back as the field advances, so balls stop spending time crossing empty space behind the boss.

## Done when
- On every level, the pattern ends 4 columns in front of the boss across the whole height, and no brick stands above, below or behind the boss.
- Once the boss's back reaches the grid's edge, the back wall moves with the boss (advance and knockback), the top and bottom walls end at it, and balls bounce off it there.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Variant A of `plan/mockups/r/057-1-boss-lane-wall.html`, with the moat 4 columns wide.
- From the mockup, for every variant: the wall stays at the grid's edge until the boss's back reaches it, then rides on the boss's back; the level ends at the boss's back face, so nothing is generated behind it.

## Your call
- The boss's size. The mockup offered today's 8 × 2 everywhere, or a third of the arena's height per level (Columns 8 × 2, Pairs 12 × 3, Checkerboard 16 × 4). The user didn't pick; keep 8 × 2 unless the moat looks wrong with it.
- Whether boss HP (044) needs a guessed retune now that trips to it are shorter. Guess only; no full bot.
- What a ball, cannon shot or Black Hole does when the wall moves over it.

## Pointers
- `plan/mockups/r/057-1-boss-lane-wall.html`: the mockup (variant A); `plan/057-boss-lane-wall-mockup.md` Notes describe it.
- `docs/design/redesign.md`: "The boss", "Levels", and Decided entries 028, 030, 036, 044.
- `src/sim/board.gd` (`BOSS`), `src/sim/round.gd`, `src/sim/level_move.gd`: the boss's place, the field's generation and its advance.
- `levels/level_1.tscn`, `levels/level_2.tscn`, `levels/level_3.tscn`: each level's pattern, `length` and boss.
- `src/level/arena.gd`: where the walls are drawn.

## Feedback

## Notes
