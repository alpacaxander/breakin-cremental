---
id: 296
title: Balance the new web to the 10-level pacing table
status: running
kind: build
parent: 288
blocked_by: [295, 303]
---

## Original ask
> Run balance passes to tune upgrades.

## Intent
Tune the new web's prices, ranks and effects, and the procs' numbers, with the bot's paths, until the 10 Columns levels come close to 229's pacing table, so the pause (297) can judge what tuning can't fix.

## Done when
- The bot's paths run from a fresh save through level 10, for each strategy, on the 10 Columns levels.
- Each level's rounds per phase and copies a round are within reach of 229's table, or the Notes say which aren't and why.
- A bot report in the gallery (`plan/mockups-ball/r/296-1-*.html`, its `M` line in `plan/mockups-ball/index.html`) shows the paths and the table side by side.
- `docs/design/upgrades.md` and `docs/design.md` ("Where it stands") carry the new numbers; `tests/run.sh test` passes.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- 229's pacing table is the target.

## Your call
- How many passes, and which numbers to move first; Frag's damage after 289's circle; the Black hole's and the Cannon's starting numbers.
- Seeds and strategies, within what the bot can run.

## Pointers
- `plan/229-ten-level-web.md` (the table); `plan/143-pacing-balance-pass.md`, `plan/145-pacing-balance-in-depth.md`, `plan/164-balance-pass-short.md`, `plan/165-balance-pass-long.md` (past balance passes, their methods).
- `tests/balance.gd`, `tests/run.sh bot paths` and `bot page`, `src/debug/phases.gd`, `plan/mockups-ball/r/138-1-bot-report.html`.

## Feedback

## Notes
