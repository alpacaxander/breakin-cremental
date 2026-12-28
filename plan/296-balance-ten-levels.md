---
id: 296
title: Balance the new web to the 10-level pacing table
status: done
kind: build
parent: 288
blocked_by: [295, 303]
---

## Original ask
> Run balance passes to tune upgrades.

## Intent
Tune the new web's prices, ranks and effects, and the procs' numbers, with the bot's paths, until the 10 Columns levels come close to 229's pacing table, so the pause (297) can judge what tuning can't fix.

## Done when
- The bot's paths run from a fresh save through level 10, for each strategy, on the 10 Columns levels.
- Each level's rounds per phase and copies a round are within reach of 229's table, or the Notes say which aren't and why.
- A bot report in the gallery (`plan/mockups-ball/r/296-1-*.html`, its `M` line in `plan/mockups-ball/index.html`) shows the paths and the table side by side.
- `docs/design/upgrades.md` and `docs/design.md` ("Where it stands") carry the new numbers; `tests/run.sh test` passes.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- 229's pacing table is the target.

## Your call
- How many passes, and which numbers to move first; Frag's damage after 289's circle; the Black hole's and the Cannon's starting numbers.
- Seeds and strategies, within what the bot can run.

## Pointers
- `plan/229-ten-level-web.md` (the table); `plan/143-pacing-balance-pass.md`, `plan/145-pacing-balance-in-depth.md`, `plan/164-balance-pass-short.md`, `plan/165-balance-pass-long.md` (past balance passes, their methods).
- `tests/balance.gd`, `tests/run.sh bot paths` and `bot page`, `src/debug/phases.gd`, `plan/mockups-ball/r/138-1-bot-report.html`.

## Feedback

## Notes
- **Built:** every coin node offered from level 4 is priced from that level's pay (its offer in 230, or later where what it hangs off on the built web comes later; `docs/design/upgrades.md`, "296's prices"); Multiball 450, Frag 2,000, Frag Damage 1,500, Magazine 8,000, Frag Damage II 210,000, Lightning Damage II 2.1M; Frag's shards 75% of the hit to start (was 50%). HP: levels 2 and 3 60–120 and 120–360 (bosses 25,000 and 450,000); levels 4–10 each front ×6, ×8, ×6, ×3, ×6, ×6, ×6 the last level's, back 3 × front, boss 8,000 × back (17.3M to 537B). Bot: 229's table goes into the paths JSON and the report (`TABLE`; each phase's band shows 229's number, with copies a round beside), the report draws 10 levels, and a path also samples the last level overtaken to fall back on. `phases.json` recut (`bot presets`); upgrades.md's list regenerated from `data/`; levels.md, bricks.md, design.md ("Where it stands"); state.gd, levels.gd and play_hub_menu.gd follow the numbers.
- **Result** (`bot presets`, all 11 strategies, 11 seeds, 74 min; report `plan/mockups-ball/r/296-1-bot-report.html`, gallery https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui version `1798466677-a3ec`, read in headless Chrome only): 7 of 11 clear level 10 in 71 to 118 rounds. Best value, 77 rounds: phases 14/8/8, 10/5/7, 6/3/2, 3/2/1, 1/0/1, 1/5/3, 2/0/4, 3/0/1, 0/0/5, 4/0 (229: 15/7/6, 12/6/5, 9/4/4, 7/3/3, 5/3/2, 4/2/2, 3/2/1, 2.5/1/1, 2/1/1, 1.5/1/1); copies a round 2.3, 2.7, 3.5, then 6 to 19 (229: 2, 2.4, 2.9, then 3.5 to 10). **In reach:** levels 1 and 2, and levels 7 to 10's rounds a level. **Not:** levels 3 to 6 run short and phase 2 is 0 from level 5 (the multipliers, chiefly Boss Damage on Chain Lightning grounded in the boss, outgrow the HP, and pay jumps ×4 to ×10 a level so each level makes every older ladder cheap at once, hence the copies a round); from level 6 a round is a coin flip (the opening clears the front or the field takes the paddle in ~20 s for ~1% of a clear's pay); damage and procs first stops on level 3 and the explosion, frag and burn personalities on levels 4 to 6 by round 150.
- **Your call:** 7 best-value passes (`bot paths strategy=value`, a to g) and one full `bot presets`; prices first (repricing alone left levels 4 to 10 falling in a round each), then HP. Frag's damage 0.5 → 0.75 for the circle's third fewer landing shards. The Black hole (750,000, level 5) and the Cannon (40,000 ×3, level 3) keep 278's and 279's numbers: neither reaches 0.5% of the best-value path's damage, which 297 should weigh rather than a price. Seeds: the bot's 11; strategies: all 11 (the 7 and the 4 proc personalities).

### For review
- **HP as a lever** (chose it; the other option was prices and effects only, the ticket's lever): with prices alone power outgrew ×3 HP a level by ×2 or more, so levels 4 to 10 fell in a round each (run c).
- **Per-level HP factors** ×6, ×8, ×6, ×3, ×6, ×6, ×6 rather than one ×G (×4 to ×6 tried): levels 4 to 6 need the steeper jumps, and ×8 at level 6 put levels 7 to 9 out of reach once Brick Density came (run g: 55 rounds buying nothing).
- **Bosses 8,000 × their back HP** from level 4 (295 had 667, as level 3): phase 2 was 0 at 667, 1,333 and 4,000; at 8,000 it still mostly is. Other options: accept phase 2 ≈ 0 late, or weaken Boss Damage or the boss's grounding of Chain Lightning (297).
- **Levels 2 and 3's HP and bosses raised** (60–120 / 25,000 and 120–360 / 450,000, from 165's 25–50 / 9,000 and 50–150 / 100,000) so level 1's phase 3 and level 2's phases came near 229; the other option was 165's, which let level 2 overtake level 1 the round after its clear.
- **Frag priced for level 1 (2,000)** because the built web (232 round 7 with the owner's edits) makes it the Procs branch's head off the seed, gating Chain Lightning, the first key; 230 had it at level 9 (at 2M Chain Lightning was never bought and level 3 stalled for 40 rounds). Its line takes the built web's levels (upgrades.md's table: Frag Damage and Magazine 2, Frag Damage II 4), not 230's 9 and 10; Lightning Damage II the web's level 7.
- **Short ladders offered from level 4 grow ×3 at most** (were ×6 to ×8): pay grows ×2 to ×4 a level, so ×8 put their second copy levels away.
- **Multiball 450** (165: 350): 450 gives level 1 14/8/8 rounds; 600 doubled level 1 to 30.
- **The bot falls back on the last level overtaken** (`Path.sampled`): without it, a purchase that tips the next level into collapse left the path buying nothing for 15 to 55 rounds, where a player would replay the level before.
- **For 297, not tuned:** Brick Density (key 8) makes every level collapse at once when bought on level 8 (run g); a level 6+ round is all or nothing; Black hole and Cannon barely count; boss HP reaches 537B and prices 10^12, which the HUD's "%d / %d" and the 304 px card don't yet shorten (294 flagged prices).
