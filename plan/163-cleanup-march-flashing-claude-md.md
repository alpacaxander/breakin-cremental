---
id: 163
title: Level 2 named March; Reduce Flashing covers the booster; CLAUDE.md caught up
status: ready
kind: build
parent: 133
---

## Original ask
> 4. Rename it 'March'

(Level 2, still called "Pairs" though its groups are 3 wide since 150.) And the cleanup the user asked to queue: Reduce Flashing doesn't cover 157's booster flash, and CLAUDE.md is out of date.

## Intent
Three small fixes: level 2 is called March everywhere; the Reduce Flashing setting tones down the Valve booster's flashes as it does the other flashes; CLAUDE.md describes the game as it is now.

## Done when
- Level 2 is March in the game (its title, the level dialog, any hint or HUD text) and in every doc; no "Pairs" is left but in history.
- With Reduce Flashing on, the booster's pass and bounce flashes are no brighter than the brick, as art.md says of the other flashes.
- CLAUDE.md is right about: coins (a brick pays its size plus its level, times the combo; the boss pays no lump sum), Fracture (gone, the +1 coin upgrade in its place), the upgrade count, the booster (sky, the Valve), the sky blue, the boss's throws, the respawn and the Guide, and the "In progress" paragraph. You may edit CLAUDE.md for this ticket.
- `tests/run.sh test` and `boot` pass.

## Decided
- The name is March.

## Your call

## Pointers
- `levels/level_2.tscn` (`title = "Pairs"`), `src/content/levels.gd`, `tests/`, `docs/`.
- `src/level/arena.gd`, `src/level/fx/fx.gd` (the booster's flashes), `docs/art.md` (Reduce flashing).
- `CLAUDE.md`, and the Notes of 148 to 161 for what changed.

## Feedback

## Notes
