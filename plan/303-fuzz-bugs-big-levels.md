---
id: 303
title: The physics fuzz's failures on big levels and with the tiers, fixed
status: running
kind: build
parent: 288
---

## Original ask
> Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done.

(The planner added this ticket under that instruction: 294 and 295 found physics fuzz failures and left the fuzz drawing only levels 1 to 3 and no tiers, each behind a `ponytail:` comment, so the suite passes. The balance pass (296) plays the bigger levels, so they are fixed first.)

## Intent
Find and fix what makes the physics fuzz fail once it draws all 10 levels and the new upgrades, then let it draw them again.

## Done when
- The cause of each failure is found and fixed at its root: seed 13, a ball going into the paddle on 64 rows; seed 18, a round playing out differently at different tick rates on 40 rows (295 Notes); the two seeds that fail with the stat tiers and 293's upgrades drawn (294 Notes).
- `tests/cases/fuzz_physics.gd` draws all 10 levels and the tiers and new upgrades again; both `ponytail:` shortcuts are gone.
- `tests/run.sh test` passes, and a `FUZZ_ROUNDS=300` run of the physics hunt passes or its remaining failures are listed with their causes in Notes.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Fix the rules, not the test: a failure is a bug unless it is shown to be the fuzz's own mistake.

## Your call
- Whether a failure is a game bug or the fuzz's, and the fix for each.

## Pointers
- `tests/cases/fuzz_physics.gd` (the two `ponytail:` comments, near lines 66 and 77); `plan/295-ten-levels-on-columns.md` and `plan/294-web-scene.md` Notes.
- `docs/architecture.md` "Tests"; `src/sim/round.gd`, `src/sim/board.gd`; `docs/design/physics.md`.

## Feedback

## Notes
