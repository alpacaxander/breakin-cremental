---
id: 297
title: The upgrade tree's major issues, resolved for a balanced first pass
status: ready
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
  - The physics fuzz skips the tiers because two seeds fail with them (294 Notes).
- Keep changes to the tree's shape small: the owner laid it out (232, 294).

## Pointers
- `plan/296-balance-ten-levels.md` and `plan/228-dead-stretches.md` Notes and reports; `plan/293-web-new-upgrades.md` and `plan/294-web-scene.md` Notes.
- `docs/design/upgrades.md`, `src/hub/web.tscn`, `data/upgrades/`, `src/debug/phases.json`, `tests/balance.gd`.

## Feedback

## Notes
