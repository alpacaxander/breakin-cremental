---
id: 196
title: "Procs retuned to roughly equal power, income and clears"
status: running
kind: build
blocked_by: [194, 195]
model: opus
---

## Original ask
> I want different procs to be roughly equivilent in power & effect on income and clear.

See 195's Original ask.

## Intent
Using 195's proc-personality run, the procs are retuned so no proc is clearly stronger or weaker than another. Each personality should earn about the same coins a round and clear each level in about the same number of rounds.

## Done when
- In 195's run, every proc personality lands within a stated band of the others on coins a round and on rounds to each level's clear. The band goes in the Notes with the before and after numbers.
- The docs give every changed number (`docs/design/bricks.md`, `docs/design/upgrades.md`).
- `tests/run.sh bot presets` is rerun on the result, so the presets match the new balance.
- `tests/run.sh test` passes.

## Decided
- The procs roughly equal in power, income and clearing.
- 194's explosive changes come first.

## Your call
- What "roughly" is (the band).
- Which levers to move: chances, proc shares, damage upgrades, prices.

## Pointers
- `plan/195-proc-personalities-run.md` (Notes: the run and its first numbers), `plan/194-rebalance-explosive-bricks.md`.
- `data/upgrades/` (each proc's files), `docs/design/bricks.md` ("Procs"), `docs/design/upgrades.md`.

## Feedback

## Notes
