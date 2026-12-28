---
id: 300
title: Levels ordered by their upgrade factor
status: done
kind: build
parent: 288
blocked_by: [299]
---

## Original ask
> Use the results of the upgrade factor to determine the order, higher impact of upgrades goes later.

## Intent
Reorder levels 1 to 10 by 299's factor: patterns where upgrades count more come later.

## Done when
- The level list follows the order 299 gives; each level keeps the HP and arena size of its place.
- `docs/design/levels.md` and `docs/design.md` give the order and why; `tests/run.sh test` and `tests/run.sh bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Higher upgrade factor goes later.
- HP and arena size follow the place, not the pattern (stage 2's answer).
- No balance-bot runs (sample, sweep, paths, procs): balance by reasoning, and say in For review what would want checking. `tests/run.sh bot check`, the 5 s self-check, still runs. 299 measures and 301 balances with the bot.

## Your call
- Ties within the factor's noise: break them by what keeps neighbouring levels different.

## Pointers
- `plan/299-upgrade-factor-new-web.md` (its Notes give the ranking and order); `plan/298-levels-on-their-patterns.md`.

## Feedback

> Middle path

(Answering the planner's choice: no bot runs in 220, 298 and 300; the bot kept for 299's measurement and 301's final balance.)

## Notes
- **Built:** Columns, March and Checkerboard moved out of `level_1` to `level_3` into pattern scenes of their own (`levels/columns.tscn`, `march.tscn`, `checkerboard.tscn`, unchanged but the node name), so all ten levels are places. Levels 1 to 10 now play Invaders, March, Stairs, Locks, Teeth, Jostle, Checkerboard, Scatter, Columns and Blocks (299's order), each with its place's rows, HP, boss, length and pace; places 1 to 3 have `pace = 1.0`, the 1 column a second they had. `tests/cases/levels.gd` reads the three by name and `_places` checks all ten places (they come on, reach the last row, and throw). Rules' Checkerboard-holes case and `dump_levels` also read by name. Docs: levels.md (the order and why, both place tables, section headings), design.md (Progression, "The order of the levels"), architecture.md, and comments in `src/content/levels.gd`, `levels/level.gd` and `tests/balance.gd`.
- **Your call (ties):** I kept 299's measured order through the Teeth-to-Columns cluster. Neighbours already differ in tint (rust, sea, violet, rust, violet, sea, rust, sea, violet, sea) and in how they move. The one swap worth weighing, Jostle with Checkerboard, would put Jostle and Scatter, both sea and both moving the whole field, side by side.
- **Fixed on the way:** the physics fuzz's seed 9 now draws Checkerboard at level 7 and split by tick rate there. The cause was a One-Way booster's cooldown, which counted from the step's start, not the contact (`Round.lets`, `open_until`, `passed_at` now use `clock + _gone`; rules' One-Way case reads the bounce's time the same way). It predates this ticket: before, no default seed met a One-Way booster on a real level. Two tests assumed Columns on level 1: `level.gd` broke the brick in column 42 (now the front brick), and `play_level.gd`'s HUD check opened level 1 before freeing level 3's keys, so the key counter's digits (-8, then -7) changed its width.
- `tests/run.sh test`, `boot` and `bot check` pass. No bot runs (Decided).

### For review
- **Columns, March and Checkerboard keep their old numbers** (HP, boss, length) as their own read-by-name numbers. The other option was the named patterns' common 25 to 50 HP and 9,000 boss. I kept the old numbers so their tests, and `bot factor` (which holds HP at level 2's anyway), read them as before.
- **The measured order is kept, with no swaps within the noise** (above). Other options: swap within the 1.04 to 1.12 cluster to bring a pattern the owner likes earlier, or re-measure with more seeds to split the cluster (bot, out of scope here).
- **Places 1 to 3 set `pace = 1.0` explicitly** instead of 0 (the pattern's own). Every pattern's own speed is 1 column a second, so nothing changes today, but a pattern retuned later will not move levels 1 to 3's pace.
- **For 301 to check with the bot:** level 1 is now Invaders at 12 rows, cut from its 24-row pattern. Its front is column 44, the grid's last, so the field opens almost wholly off screen and runs 48 columns to the moat (Columns ran 63). It gives fewer bricks a round, and level 1's pay, its 10 to 20 phase-1 rounds and design.md's first-round check were all tuned on Columns. Level 3, Stairs, lays 33% at rank 0 (its floor), not 25%: 3.3 bricks a column instead of 2.5, so it pays more and is harder to hold. On level 7, Checkerboard steps 8 columns every 5.04 s at 36 rows, the biggest jumps in the game. Levels 1 to 3's HP was set for the patterns they used to play. The phase table (`src/debug/phases.gd`) is untouched.
- **The booster fix is a rules change.** I judged it a bug, since TICK RATE promises the same breaks at every step rate and this is not one of its listed exceptions.
- **Media:** shots and clips that pick levels 1 to 3 (such as `cash_out_l3`) now film Invaders, March and Stairs. They have not been re-rendered.
