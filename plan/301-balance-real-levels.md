---
id: 301
title: A last balance pass on the ordered levels
status: running
kind: build
parent: 288
blocked_by: [300]
---

## Original ask
> Use your suggestions.

(The suggestion: "Add a balance pass at the end. Columns tuned ten times over won't hold once Stairs, Jostle and the others go in, even in factor order. A final pass on the real levels catches that.")

## Intent
Retune the web and the levels' HP so the 10 real levels, in 300's order, come close to 229's pacing table again.

## Done when
- The bot's paths run through all 10 levels for each strategy, and each level's rounds per phase are within reach of 229's table, or the Notes say which aren't and why.
- A bot report in the gallery (`plan/mockups-ball/r/301-1-*.html`, its `M` line).
- `docs/design/upgrades.md`, `docs/design/levels.md` and `docs/design.md` ("Where it stands") carry the numbers; `tests/run.sh test` passes.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- 229's pacing table is the target.
- No more bot runs (the owner, after the stop): commit the edits already made and any quick ones reasoned without the bot. The Done when items that need the bot's paths or its report are dropped; say in Notes and For review what is unchecked.

## Your call
- What to move: prices, a level's HP, or a pattern's settings; how many passes.

## Pointers
- `plan/296-balance-ten-levels.md` (the first pass, its method); `tests/balance.gd`, `src/debug/phases.gd`.

## Feedback

> Stop the balance bots

> Spin it up again and commit whatever changes it has or can make quickly without more bot runs.

## Notes

Runner: stopped at the owner's request at 16:58, about 2 h 20 min in, before any commit; its last step was a baseline best-value path on the ordered levels. Its edits are left uncommitted in `levels/level_1.tscn`, `level_2.tscn` and `level_4.tscn` to `level_10.tscn` (9 files, 24 lines), so 302 waits.
