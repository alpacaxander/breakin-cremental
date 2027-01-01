---
id: 445
title: Recut the phase table for one level size and the new upgrades
status: done
kind: build
parent: 438
blocked_by: [444]
---

## Original ask
> HP, boss, and patter are the only difficulty changes in later levels.
>
> Write out all the tickets and mark them as ready.

## Intent
- After 442 to 444, and 441's upgrades, the phase table (`phases.json`) no longer matches the game. Recut it with a `bot presets` run so the Admin panel's phases and the bot's samples buy through today's web on today's levels.
- Report where each level now falls against 229's pacing table, because size and pace no longer add to the climb from level 1 to 10. Do not retune: the owner rebalances after playing.

## Done when
- `src/debug/phases.json` is recut by a full `tests/run.sh bot presets` run on the current game. Arena Size II, Rampage, Bulwark, Boss Damage II and Overtime are placed where the run puts them.
- Notes give, for each level, the rounds to each phase and to the clear, set against 229's table (design.md, "Progression"), and flag the levels that are far off.
- `tests/run.sh test` and `tests/run.sh bot check` pass.

## Decided
- No change to HP, bosses, prices or upgrade numbers in this ticket. HP, boss and pattern are the only per-level difficulty (the owner).

## Your call
- Seeds and workers for the run, as long as it finishes and is repeatable.

## Pointers
- `plan/438-one-level-size.md`, `plan/441-upgrade-changes-built.md` (Notes: phases.json and the placeholders).
- `src/debug/phases.gd`, `src/debug/phases.json`, `tests/balance.gd` — the phase table and the bot.
- `docs/design.md` ("Progression", "Where it stands").

## Feedback

## Notes
- **Recut:** `src/debug/phases.json` from one full `tests/run.sh bot presets` (11 paths, defaults: 11 seeds a step, 16 workers, 150 rounds; seeded, so the same on any worker count; 6,826 s). Placements (best value; the others within a level of it): Rampage and the first Arena Size in level 2's phase 3 (copies 88 and 89; Arena Size to 4 ranks, Rampage 20), Boss Damage II and Bulwark in level 5's phase 1 (195 and 199; 8 and 12 copies). **Arena Size II (10M) and Overtime (44M) are bought by no path** in 150 rounds: best value clears level 10 first.
- **Best value, rounds in phases 1 / 2 / 3 against 229** (clear of level 10 at round 115, 510 copies; 301's last full pass took 92): L1 5/2/19 (15/7/6), L2 22/9/8 (12/6/5), L3 8/13/2 (9/4/4), L4 8/8/1 (7/3/3), L5 1/14/3 (5/3/2), L6 0/6/1 (4/2/2), L7 0/2/1 (3/2/1), L8 2/3/1 (2.5/1/1), L9 0/1/1 (2/1/1), L10 1/0 and the clear (1.5/1/1).
- **Far off:** level 1 (phases 1 and 2 a third of 229's, phase 3 three times: the boss falls at round 8 but level 2 takes 19 more rounds to overtake it), level 2's phase 1 (22, near double), phase 2 on levels 3 to 6 (13, 8, 14 and 6 against 4, 3, 3 and 2), and phase 1 gone on levels 6, 7 and 9 (level N's clear already reaches N+1's boss). So with size and pace flat the climb sits in level 1's farm, level 2's front and the bosses of 3 to 6.
- **Other strategies:** income first clears level 10 in 78 rounds, save up 118, cheapest 121, hits first 141, chain lightning first 146; damage and procs first (level 3), control first (level 7), explosion first (level 4), frag and burn first (level 5) do not clear in 150. Not retuned (Decided).
