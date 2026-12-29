---
id: 301
title: A last balance pass on the ordered levels
status: done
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

- **Changed (HP only, prices untouched):** level 1 boss 1,400 → 900; level 2 60–120 → 45–100; level 4 1,440–4,320, boss 12M; levels 5 to 10 34,560–103,680 (5B), 138,240–414,720 (4.98B), 1.66M–4.98M (120B), 19.9M–59.7M (960B), 119M–358M (8.6T), 717M–2.15B (52T). levels.md's tables and design.md's "Where it stands" carry them; upgrades.md is unchanged, as no price moved.
- **Bot, best value only (no presets):** at 296's HP (v0) 87 rounds, with levels 5 and 7 to 10 falling in 1 or 2 rounds each. Second pass (v2, the last full path): 92 rounds, phases 10/7/12, 20/5/5, 6/6/1, 0/6/1, 1/4/1, 1/7/1, 0/8/1, then levels 8 and 9 in a round each and 10 in 2. Third pass (v3, today's numbers) was cut at round 68 by the stop: levels 2 to 5 came at rounds 30, 49, 57 and 64, as in v2.
- **Not checked by the bot:** v3's levels 5 to 10 (level 4's harder field, the 5B and 120B bosses on 5 and 7, levels 8 to 10's ×2 bricks and ×3 to ×4 bosses were reasoned from v2's boss damage a round); the other 10 strategies; `phases.json` not recut; no 301 report in the gallery (dropped with the bot, Decided).
- **Still off where measured:** level 1's phase 3 and level 2's phase 1 run long together (18 rounds from level 1's kill to level 2's boss reached; Combo comes 7 rounds after the kill, with level 1's pay flat at ~388); phase 1 is about 0 from level 4 (a new level's first round takes 25% of its boss); copies a round from level 5 are 8 to 50 (229: 4 to 10), as pay outruns 296's prices. `tests/run.sh test` passes.

### For review
- **HP, not prices** (other options: reprice the level 4+ nodes from the new pay, or weaken Boss Damage): Boss Damage makes 70–80% of all damage from level 4, so the boss's HP is what sets a level's rounds, and repricing ~55 data files and two test tables did not fit the bot time. The late copies a round (5× 229's) want a price pass next.
- **A step per level, not one factor** (other option: a steady ×6): Teeth (5) and Checkerboard (7) fell in a round at ×24 and ×8, while Jostle (6) and Scatter (8) held 5 to 9 rounds at ×4 to ×6. So each place got its own step, with each front still above the last level's back.
- **Level 1 boss 900** (other option 1,400): at 1,400 phase 2 lasted 17 rounds of about one copy each; at 900 it is 7. The kill now comes before Combo, so phase 3 grew to 12. A cheaper Combo (500) might shorten it, but that is unmeasured.
- **Levels 5 to 10's final numbers are unmeasured** (the owner's stop). The next presets run should check them before the demo's levels are cut from this game.
