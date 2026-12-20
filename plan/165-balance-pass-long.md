---
id: 165
title: Long balance pass, every strategy, full seeds
status: done
kind: build
parent: 133
blocked_by: [164]
model: opus
---

## Original ask
> 1. Set up a short balance pass then a long balance pass.

## Intent
An in-depth pass, as 145 was, refining 164's numbers from full runs of every strategy, with the report rebuilt for the user's review.

## Done when
- Numbers are refined from full `bot paths` runs of all strategies.
- The report is rebuilt (`tests/run.sh bot page`) as a new gallery round (`plan/mockups-ball/r/165-1-bot-report.html`, linked from the gallery index).
- `src/debug/phases.gd`, the Admin presets and the docs' measured numbers (`docs/design.md` "Where it stands", `docs/design/levels.md`) are recut. CLAUDE.md's balance line too.
- `tests/run.sh test`, `boot` and `bot check` pass.
- Status ends at needs-input, with the flags still on.

## Decided
- As 164.

## Your call
- As 164.

## Pointers
- `plan/145-pacing-balance-in-depth.md` (how the in-depth pass ran), 164's Notes.
- `tests/balance.gd` (`bot paths`, `bot page`, the cache).

## Feedback
> 165: Close it.

## Notes
- **What moved** (from 164's numbers, after a full run of all 30 strategies at 11 seeds: 255 flags): Multiball 700 -> 350 (still ×4); bosses 1,000 / 7,000 / 200,000 -> 1,400 / 9,000 / 100,000 HP; level 2's back HP 60 -> 50 and level 3's 60-180 -> 50-150 (each front still at the last back). Your call: Multiball, the bosses and the HP, not prices otherwise or the field. Multiball's first ball is what reaches each level's boss, so on the cheapest paths its price set level 1's phase 1 (29 rounds at 700); the bosses then split each level's rounds between its phases (tried 1,000/2,000 on level 1 and 7,000/11,000 on level 2: either side, phase 2 or 3 ran 1 to 3 rounds or 12). Paired runs (best value and two cheapest paths) between, then the final full run: 143 flags, about 8 min.
- **Best value** (48 rounds): phases 15/3/3, 8/8/4, 7/4; 2 flags (level 1's phases 2 and 3, 3 rounds each, as it buys Combo at once and level 2 overtakes soon after the clear). Round 1 breaks 17 bricks; a purchase every round; median pay about 450, 5,500, 27,000. The cheapest paths run 16/11/1-6 on level 1 (Combo bought late), 3-10/7-9/3-8 on level 2 and 4-17/5-9 on level 3 by key order (Frag first longest, as before). Still on: the one-sided paths' long phases, and damage first never reaches level 1's boss in 150 rounds (it buys only Damage, which stays in reach at ×1.15, and the bot's base paddle loses the ball); not tuned for, as no other path does it.
- Report: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery version `1797653315-9c22`, `plan/mockups-ball/r/165-1-bot-report.html`, from `tests/out/bot/p165b.json`; not looked at in a browser). `phases.gd` (so the Admin presets) is recut from that run's best-value path; design.md "Where it stands" and open question 4, levels.md, upgrades.md (Multiball), demo-release.md item 13, CLAUDE.md's balance line and the tests that pin the numbers follow. `test`, `boot` and `bot check` pass. Not run: shots and clips that use the presets.
