---
id: 145
title: In-depth balance pass: every strategy, full seeds
status: done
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

## Feedback
- "Close it out, do not create another quick balance pass for after this work." (148 to 155 follow it.)

## Notes
- Reshaped to the new guidelines (levels.md, "Designing a level"): every level advances a column a second. The boss reaches the line on an untouched field at 93, 95 and 101 s: level 1's `length` is 72 to 96, and 92 would break the rule that the last copy reaches the moat. Level 2's cycle went from 2.4 to 2 s and its `length` from 88 to 98. Level 3 is repainted as pairs of columns of squares 16 columns apart from column 24 (`repeat` 32, fill 50 to 25%), with a cycle of 8 s and `length` 104. That makes 1.5, 2 and 2.5 bricks a column and a second. Moved from 143: level 1's boss went from 350 to 700 HP. Level 2's bricks went from 40–240 to 50–150 HP, its boss from 6,000 to 15,000 HP and its lump sum from 14,000 to 50,000. Level 3's bricks went from 75–300 to 220–1,000 HP, its boss from 350,000 to 2,000,000 HP and its lump sum from 30,000 to 2,000,000. Level 2's 12 coin mechanics now cost ×2.5 their first price and level 3's 19 cost ×4. (I tried ×6 and ×12 first: level 2's phase 2 ran 32 rounds.) Five full runs: all 30 strategies, 11 seeds, about 6 to 15 min each.
- Report: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery version `1797566176-9d99`, "Bot report after the in-depth balance pass", `plan/mockups-ball/r/145-1-bot-report.html`; not looked at in a browser). Flags went from 245 to 162. Best value: 59 rounds, with phases of 11/9/6, 4/15/6 and 11/6, round 1 breaking 16 bricks, the ball dealing 22 at level 1's clear and no gap over 2 rounds. Flags still on there: level 2's phase 1 is 4 and phase 2 is 15, and level 2 overtakes level 1 at "125%". All three come from the open lanes: the boss is hit at once, but the real gate is Combo, with 10 rounds at 5,000 to 9,000 before it and the kill 5 rounds after. The cheapest/key paths' flags depend on the first key: with Frag first, level 2 farms for 14 rounds and level 3's phase 1 runs 18 to 20, because Frag's extensions are priced for level 3. The category-first and save-up paths still flag long phases and idle rounds, as one-sided paths do. Recovery maxes before level 3 on one of them.
- Missed guideline, kept for a reason: a round's median pay grows a steady ×30 to ×40 a level (1,100, 41,000, 1,270,000), not ×6, because Combo and the procs multiply what the HP pays. Level 1's lump sum (4,500, about four rounds' brick pay) stays above the guideline's 1 to 2 rounds, so level 2 doesn't overtake level 1 at once. Level 3's mechanics are still bought during level 2's phase 3 farming.
- Your call: the default strategy is still best value. `phases.gd` is that path cut at its phase changes, and the Admin presets follow it. 11 seeds count as "full", the paths' default. `test`, `boot` and `bot check` pass. Not run: the clips and store shots that use the presets.
