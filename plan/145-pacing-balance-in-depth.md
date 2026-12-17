---
id: 145
title: In-depth balance pass: every strategy, full seeds
status: ready
kind: build
parent: 133
blocked_by: [143, 146]
model: opus
---

## Original ask
> Is there any way to speed up the balance pass? Maybe make it less accurate but faster then queue up a more in depth version?

> Yes, set it all up and mark as ready

## Intent
143 was switched to a quick pass (two strategies, about 8 seeds a step, one level at a time) to get to numbers sooner. This is the more in-depth version after it: start from 143's numbers and the user's review of them, run every strategy with full seeds and the key-choice orders, and refine the numbers toward 133's goals.

## Done when
- Starting from 143's numbers and any changes the user asked for in 143's Feedback, the numbers in `data/` and the level scenes are refined from runs of all 8 strategies (key-choice orders included) at full seeds.
- The report (138) is rebuilt from the final full run and published; Notes link it, list the flags that remain and why, and say what moved from 143's numbers.
- `src/debug/phases.gd` and the Admin presets are recut from the default strategy's path.
- Docs give the measured numbers ("Where it stands").
- `test`, `boot`, `bot check` pass.
- Status set to needs-input for the user to review the report.

## Decided
- See 133. Goals, not hard requirements: a goal missed for a reason is reported, not forced.
- 143's Feedback, once the user has reviewed it.

## Your call
- Which numbers to move, and in what order.

## Pointers
- `plan/143-pacing-balance-pass.md` (Notes and Feedback), `plan/146-bot-sample-cache.md` (the cache that makes full runs cheaper).
- `docs/design.md` ("Progression"), `docs/design/upgrades.md`, `docs/design/levels.md`, `data/`, `levels/`, `tests/balance.gd`.
- `src/debug/phases.gd`, `src/debug/admin.gd`.
