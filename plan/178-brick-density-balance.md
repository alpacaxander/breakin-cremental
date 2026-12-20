---
id: 178
title: Balance Brick Density, rank 1 in level 2 phase 3
status: done
kind: build
parent: 133
blocked_by: [177]
model: opus
---

## Original ask
> /planner Plan this ticket and a balance ticket to find out where it should go. I think rank 1 should be paced (and placed on the upgrade tree) for phase 3 of level 2.

## Intent
Use the balance bot to find where Brick Density (177) should go on the web and what it should cost, so that rank 1 is bought in level 2 phase 3 and rank 2 later on (the upgrade is meant for late level 2 and level 3). Show how much more a round pays with each rank.

## Done when
- On the best-value path, rank 1 is bought in level 2 phase 3, and rank 2 after it, on late level 2 or level 3, as far as the bot's runs show.
- Notes give each level's pay a round, combo and proc damage with ranks 0, 1 and 2, and how the phases' lengths changed against 165's.
- The node's place, price and growth are set from those runs, and `src/debug/phases.gd` and the Admin presets are recut if the path changed.
- `tests/run.sh test`, `boot` and `bot check` pass.
- Status ends at needs-input, so the user can review where it went.

## Decided
- Rank 1 is paced and placed for level 2 phase 3.
- The rules in 133 and the level-design guidelines in `docs/design/levels.md` still hold.

## Your call
- Which numbers move to get there (the density upgrade's price, growth and place on the web first; others only if the path needs it).
- How many strategies and seeds, as long as the best-value path is one of them.
- Whether to rebuild the gallery's bot report (`tests/run.sh bot page`).

## Pointers
- `plan/177-brick-density.md` (its Notes), `plan/164-balance-pass-short.md` and `plan/165-balance-pass-long.md` (how the last passes ran and the numbers they left).
- `tests/balance.gd`, `src/debug/phases.gd`, `data/upgrades/`, `src/hub/web.tscn`, `docs/design.md` ("Progression", "Where it stands").

## Feedback
> 178: Maybe we can tune this by modifying the base size of the arena. What are the sizes of the arenas with and without the arena size upgrades? Were the arena sizes upgrades ever added the the game?

Answered in chat (the arena sizes with and without Arena Size; the 32-row ceiling).

> Write a new ticket to retune some upgrade costs to address the level 3 phase 1 being too short issue. Mark as ready.

Closed into 185.

## Notes
- **Moved:** Brick Density's growth ×8 -> ×3 (3,000, then 9,000); place kept off Arena Size. Your call: only that number, best value alone at 11 seeds (`bot paths strategy=value`, `tests/out/bot/p178b.json`), plus a run with density priced out (`p178n`) to isolate it. At ×8 rank 2 (24,000) was never bought: best value only probes the 5 cheapest copies it can pay for, and level 3's run from 4,000 to 12,000. Now rank 1 is bought on round 36, level 2's first phase 3 round, as soon as Arena Size (round 35, the last of phase 2) opens it, and rank 2 on round 44, level 3 phase 2. Rank 1's timing rests on Arena Size's: a round earlier and it lands in phase 2.
- **Phases** (best value; 165's, which the run without density matches exactly, in brackets): level 1 15/3/3 (15/3/3), level 2 8/8/3 (8/8/4), level 3 5/3 (7/4); 45 rounds (48). Level 3 phase 1 is now flagged short (5, 6 to 12 wanted): the denser level 2 pays its way to level 3 faster. Not tuned, for you to judge.
- **Each rank** (`bot sample level=N phase=3 ranks=brick_density:K`, 20 seeds, the new table's phase 3 build; median pay, median best combo, mean proc damage, Explosion + Lightning + Frag + Burn): level 1 1,921 / 2,498 / 1,490 coins, combo 60 / 60 / 43, no procs (rank 2 loses every ball on that build); level 2 10,597 / 15,792 / 16,148, combo 90 / 103 / 112, procs 3,520 / 3,580 / 3,208 (rank 2 kills nothing: the bricks win); level 3 27,496 / 39,689 / 60,581, combo 125 / 129 / 158, procs 27,436 / 36,435 / 37,978. So about ×1.5 a round at rank 1 on levels 2 and 3, and ×1.5 again at rank 2 on level 3.
- `phases.gd` (so the Admin presets) recut from p178b; the bot's `phase=` now takes `ranks=` on top (used for the above). Docs: upgrades.md, design.md "Where it stands"; play_hub_menu pins the growth. `test`, `boot` and `bot check` pass. Your call: the gallery's bot report not rebuilt, as this ran one strategy (165's report still covers all 30).
