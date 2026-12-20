---
id: 185
title: "Retune upgrade costs so level 3's phase 1 is not too short"
status: done
kind: build
parent: 133
blocked_by: [183]
model: opus
---

## Original ask
> Write a new ticket to retune some upgrade costs to address the level 3 phase 1 being too short issue. Mark as ready.

## Intent
Since Brick Density (177, 178), level 3's phase 1 on the best-value path lasts 5 rounds, under the 6 to 12 wanted: the denser level 2 pays the way to level 3 faster. Retune some upgrade costs so it lands back in range.

## Done when
- On the best-value path (`bot paths`), level 3's phase 1 runs 6 to 12 rounds, and no phase that was in range before (178's run) is pushed out of it.
- Brick Density's rank 1 is still bought in level 2's phase 3 (178's Decided).
- The phase presets (183's) are remade from the new run, and the docs and tests that pin the changed prices follow.
- Notes give the phases before and after, and which costs moved and why.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- The fix is upgrade costs, not the levels or the arena.
- Brick Density rank 1 in level 2 phase 3 (178).

## Your call
- Which costs move, and by how much; whether to check the other strategies as well as best value.

## Pointers
- `plan/178-brick-density-balance.md` (Notes: the phases and why phase 1 got short), `plan/165-balance-pass-long.md` (Notes: how the long pass tuned).
- `data/upgrades/*.tres` (costs and growth), `tests/balance.gd` (`bot paths`), docs/design/upgrades.md (the list and its prices), docs/design.md ("Where it stands").
- Disk rule since the disk filled: stop under 20 GB free, cap long runs with `timeout`, leave nothing running.

## Feedback

## Notes
- **Moved:** first prices ×2 for Execute (8,000), Opener (6,000), Deep Strike (12,000), Crit Damage (8,000), Booster (10,000), Booster Charges (12,000) and Booster Speed (15,000), and ×3 for Boss Rush (12,000); growths unchanged, One-Way left at 10,000. Why: on best value these level 3 mechanics were bought in level 2's phase 3 and level 3's first rounds, so level 3's boss took 25% by round 42. ×1.5 (`p185b`) and ×2 without Boss Rush's ×3 (`p185c`) left phase 2 at 42: round 41's Boss Rush (plus a Boss Damage copy) tipped it, 0.13 -> 0.31 of the boss's HP.
- **Phases** (best value, `bot paths strategy=value`, 11 seeds; before = 178's, reproduced as `p185a`): level 1 15/3/3 -> 15/3/3, level 2 8/8/3 -> 8/8/4, level 3 5/3 -> 6/3; 45 -> 46 rounds (`p185d`). Flags 3 -> 2 (only level 1's phases 2 and 3, short as before). Brick Density rank 1 still round 36 (level 2's first phase 3 round); rank 2 moved from round 44 (level 3 phase 2) to 42 (level 3's last phase 1 round). Level 3's phase 1 and phase 2 both sit at the edge of their bands (6, 3).
- **Your call:** tuned on best value alone; the other strategies were seen only through `bot presets` (all 7 in 24 key orders, 46 min), not tuned: level 3 phase 1 medians best value 6, cheapest 5, save up 0, procs first 16, survival first 21, speed first 32, damage first never gets there, the one-sided paths long as in 165. `src/debug/phases.json` remade from that run (best value in today's order matches `p185d`). Docs: upgrades.md (the level table, the list, the count under 100,000, the bands paragraph), design.md "Where it stands"; tests: state.gd and play_hub_menu.gd tables. `test`, `boot` and `bot check` pass.
