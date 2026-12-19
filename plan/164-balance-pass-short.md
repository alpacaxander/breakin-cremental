---
id: 164
title: Short balance pass after 148 to 162
status: ready
kind: build
parent: 133
blocked_by: [162, 163]
---

## Original ask
> 1. Set up a short balance pass then a long balance pass.

## Intent
A quick balance pass, as 143 was, to bring the pace back near the targets after 148 to 162 changed the economy and play. 165 refines it after.

## Done when
- The best-value path leaves level 1 and reaches level 3, with each level's phases near the pace table in `docs/design.md`, using phase 2's new 25% start (162).
- Multiball's first copy is bought late in level 1 phase 2 (161), Damage % in level 2 phase 2 and Ball Speed in level 2 phase 3 (149), as far as the quick runs show.
- `src/debug/phases.gd` and the Admin presets are cut again from the last run.
- Notes give the numbers changed and what is still off. `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Quick, like 143: two strategies (best value and one other), about 8 seeds, one level at a time.
- The rules in 133 and the level-design guidelines in `docs/design/levels.md` still hold. A brick pays its size plus its level (148).
- Ends done, not needs-input: the user reviews after 165.

## Your call
- Which numbers move: level HP, prices, the boss's HP, the field.

## Pointers
- `plan/143-pacing-balance-pass.md` (how a quick pass ran), `plan/149-web-seed-and-placements.md` (why the path stayed on level 1).
- `tests/balance.gd`, `src/debug/phases.gd`, `data/upgrades/`, `levels/`, `docs/design.md`, `docs/design/levels.md`.

## Feedback

## Notes
