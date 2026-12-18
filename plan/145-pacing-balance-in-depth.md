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

> Lets make a general design rule that the boss reaches the loss line around 90s round +5s per level (level 1 -> 90s; level 2 -> 95s; etc). This is not a hard rule and is just a general guideline when designing levels. I also want to aim for a steady increase in payout and a steady increase in per brick payout and steady increase in payout per round. How can I accomplish this with tweeking density & arena size per level?

> Yes, add them and start 145.

## Intent
143 was switched to a quick pass (two strategies, about 8 seeds a step, one level at a time) to get to numbers sooner. This is the more in-depth version after it: start from 143's numbers, write the user's new level-design guidelines into the docs, reshape levels 1 to 3 toward them (round length, density, arena size, advance speed, HP), then run every strategy with full seeds and the key-choice orders and refine the numbers toward 133's goals.

## Done when
- `docs/design/levels.md` holds the level-design guidelines below, stated as guidance, not hard rules.
- Levels 1 to 3 are reshaped toward them: the boss reaches the loss line on an untouched field near 90, 95 and 100 s; bricks arriving a second and bricks a column grow steadily from level to level; each level's front HP is at or a little above the last level's back HP; and levels.md's table gives the new numbers.
- Starting from there, the numbers in `data/` and the level scenes are refined from runs of all strategies (key-choice orders included) at full seeds.
- The report (138) is rebuilt from the final full run and published; Notes link it, list the flags that remain and why, and say what moved from 143's numbers.
- `src/debug/phases.gd` and the Admin presets are recut from the default strategy's path.
- Docs give the measured numbers ("Where it stands").
- `test`, `boot`, `bot check` pass.
- Status set to needs-input for the user to review the report.

## Decided
- See 133. Goals, not hard requirements: a goal missed for a reason is reported, not forced.
- From 143's review: the user left its three questions open (late level 2 pay outrunning level 3's prices, two hits on level 1's back bricks, any direction), so work toward 133's original targets.
- **Level-design guidelines** (the user's rule, and the planning chat's recipe for it, accepted: "Yes, add them"). All are guidance:
  - The boss reaches the loss line on an untouched field at about 85 + 5 × level seconds (level 1 90 s, level 2 95 s, ...).
  - Pay grows steadily: pay a brick, pay a round, and total pay each grow by about the same factor every level, with no level-to-level drop.
  - Round length = the boss's distance to the line ÷ the advance's columns a second; pay a round ≈ bricks arriving a second × round length × HP a brick (× combo).
  - Rows (arena size) about 12, 16, 20, then +2 a level, levelling out near 28, leaving headroom for the Arena Size upgrade's +4 a copy.
  - Bricks a column (rows ÷ 2 × fill) grow about ×1.2 to ×1.3 a level; fill stays under about 50–60%.
  - Set the advance's columns a second so bricks arriving a second grow about ×1.3 a level; then the boss's distance = round length × columns a second.
  - Brick HP carries the rest of the growth (for a round paying about ×6 more a level, about ×4.4 a level); each level's front HP picks up at or a little above the last level's back HP.
  - The boss's lump sum is about one to two rounds' brick pay at its level.
- Where today's levels stand against them (from the chat, untouched field): level 1 69 s, 1.5 bricks a second (21 s short: about 20 more columns or a cycle of about 2.6 s); level 2 102 s, 1.7 a second (about 6 columns too long); level 3 94 s, about 6.5 a second (about ×3.8 level 2's, and its front HP 75 drops from level 2's back 240: sparser or slower to about 2.2 a second, front HP about 250–300, back about ×4.4 level 2's).

## Your call
- Which numbers to move, and in what order; how each level gets its time and density (end distance, start column, cycle, step, pattern fill); the growth factors within the guideline ranges.

## Pointers
- `plan/143-pacing-balance-pass.md` (Notes and Feedback), `plan/146-bot-sample-cache.md` (the cache that makes full runs cheaper).
- `docs/design.md` ("Progression"), `docs/design/upgrades.md`, `docs/design/levels.md` (the boss table, "Layouts", "Arena Size"), `levels/level_*.tscn`, `src/sim/level_move.gd`, `data/`, `tests/balance.gd`.
- `src/debug/phases.gd`, `src/debug/admin.gd`.
