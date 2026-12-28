---
id: 297
title: The upgrade tree's major issues, resolved for a balanced first pass
status: done
kind: build
parent: 288
blocked_by: [296, 228]
cleanup: simplify
---

## Original ask
> Run balance passes to tune upgrades.
> - Pause here to identify any major issues with the upgrade tree that need resolving for a reasonably balanced first pass.

Later, replacing the pause:

> Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done.

## Intent
After the balance pass (296) and the dead-stretch fixes (228), find the upgrade tree's major problems that tuning numbers couldn't fix, the ones that need resolving for a reasonably balanced first pass. Resolve each as judged best, and record every decision for the owner's later review, in place of stopping for the owner.

## Done when
- A page in the gallery (`plan/mockups-ball/r/297-1-*.html`, its `M` line in `plan/mockups-ball/index.html`) lists each major issue: what it is, where it shows in the bot's paths, the ways to resolve it, which was chosen and its effect.
- The chosen resolutions are applied and committed; the bot's paths afterwards are on the page; `tests/run.sh test` and `bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- No pause: the ticket decides and applies, and records its decisions for the owner's later review.

## Your call
- What counts as major: an issue that keeps the first pass from being reasonably balanced (a node nobody buys, a key that blocks too much, a level with no good buy, a proc that dominates, a stretch 228 left).
- How to resolve each. Already raised by earlier builds:
  - Overkill: the excess carries to the ball's next brick hit (as built), or pierces to the brick behind (293 Notes).
  - A possible Overkill bug: the carry is worked out wrongly when a ball's hit breaks a booster (293 Notes, last line).
  - Crit Damage and Combo Damage can be bought before Crit and Combo, when they do nothing (294 Notes).
  - Shove Force and Long Field push a fully upgraded round past 3 minutes, 9 to 10 with both (293 Notes).
  - Midas's 10 copies take 1,134 of the 1,868 gold added (293 Notes).
- Keep changes to the tree's shape small: the owner laid it out (232, 294).

## Pointers
- `plan/296-balance-ten-levels.md` and `plan/228-dead-stretches.md` Notes and reports; `plan/293-web-new-upgrades.md` and `plan/294-web-scene.md` Notes.
- `docs/design/upgrades.md`, `src/hub/web.tscn`, `data/upgrades/`, `src/debug/phases.json`, `tests/balance.gd`.

## Feedback

## Notes
- **Found and resolved** (page `plan/mockups-ball/r/297-1-tree-issues.html`, report `297-2-bot-report.html`, both in the ball build gallery): (1) from level 6 a round sets off a chain or loses every ball in ~20 s, and the bot's median flipped with one copy (chain lightning first: 30 rounds at 82,123 on level 8), so a path now banks a sample's mean pay, picks its level by it and best value measures by it; the mean put level 1's round under Multiball's 300, so Multiball is 225; (2) Crit Damage was the waypoint to Damage II, dead without Crit: it and Execute (same level, same price) swapped places; (3) a late cascade's shove bricks pushed the field and boss far back (Shove Force 3: a level 10 round 535 s for 119M against 251 s and 209M), so a push never takes the field past where it began (414 s, 189M).
- **After** (`bot presets`, all 11 strategies, 11 seeds, 80 min; `phases.json` recut; gallery version `1798488693-13eb`): best value 74 rounds (71), save up 79 (70), income first 78 (68), cheapest 93 (89), control first 115 (110), hits first 109 (112), chain lightning first 106 (132); dead rounds on the 7 clearing paths 130 (174). `tests/run.sh test` and `bot check` pass.
- **Your call, what counts as major:** what makes a copy do nothing or cost coins, a stall, or a gate that blocks; numbers left for 301. Weighed and left (the page's table): Long Field (one more copy pays for its time), Overkill (kept the carry; the booster case is unreachable, a One-Way bounce is never a brick hit), Midas (gold is spent, not piling up), the Cannon and Black Hole (tried the cannon rolling Chain Lightning: no change, reverted), phase 2 ≈ 0 late, Lightning's lead, the proc personalities, Brick Density (no collapse seen), big numbers.

### For review
- **The bot banks the mean pay** (chosen) over the median (as before), a different seed each round, or the game softening the flop (the last ball's loss waiting for the volley's comebacks, lower late fronts): a flop costs a player 15 s, so the stall was the measurement's. Paths got slower where the mean is under the median (most levels); a level still unlocks on a median clear, so levels 8 and 9 still take best value 15 rounds.
- **Multiball 225** (from 300; 228's other option): under the mean, level 1 pays 192 a round and 300 slipped out of one round's reach (Damage copies until round 12); at 225 it is bought on round 5. Other option: best value probing two rounds ahead (a bot change).
- **Crit Damage and Execute swapped** (other options: a long link off Crit, a "needs" rule, nothing). Combo Damage (off Damage II) and Crit Damage II (off Damage % II) stay: Combo and Crit are owned long before in every path.
- **Shove capped at the field's start** (other options: one push a step, only a ball's hit pushes, the boss left in place, fewer copies). A held field still makes long rounds: Shove Force maxed holds a level 10 round near 7 minutes; for the owner (fewer copies, or no push while the boss is in view).
- **Not changed, the owner's to decide:** Overkill's reading (carry kept, pierce not built); the Cannon's worth (0.02 to 0.3% of the damage: it needs more shots, not a bigger share); the late flop itself (about 2 in 5 level 8 rounds), for 298's patterns and 301.
