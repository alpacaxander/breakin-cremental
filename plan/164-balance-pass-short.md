---
id: 164
title: Short balance pass after 148 to 162
status: done
kind: build
parent: 133
blocked_by: [162, 163]
---

## Original ask
> 1. Set up a short balance pass then a long balance pass.

## Intent
A quick balance pass, as 143 was, to bring the pace back near the targets after 148 to 162 changed the economy and play. 165 refines it after.

## Done when
- The best-value path leaves level 1 and reaches level 3, with each level's phases near the pace table in `docs/design.md`, using phase 2's new 25% start (162).
- Multiball's first copy is bought late in level 1 phase 2 (161), Damage % in level 2 phase 2 and Ball Speed in level 2 phase 3 (149), as far as the quick runs show.
- `src/debug/phases.gd` and the Admin presets are cut again from the last run.
- Notes give the numbers changed and what is still off. `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Quick, like 143: two strategies (best value and one other), about 8 seeds, one level at a time.
- The rules in 133 and the level-design guidelines in `docs/design/levels.md` still hold. A brick pays its size plus its level (148).
- Ends done, not needs-input: the user reviews after 165.

## Your call
- Which numbers move: level HP, prices, the boss's HP, the field.

## Pointers
- `plan/143-pacing-balance-pass.md` (how a quick pass ran), `plan/149-web-seed-and-placements.md` (why the path stayed on level 1).
- `tests/balance.gd`, `src/debug/phases.gd`, `data/upgrades/`, `levels/`, `docs/design.md`, `docs/design/levels.md`.

## Feedback

## Notes
- **Why it was off:** since 148 a round pays for the bricks it breaks, not their HP, so pay fell ×2 (level 1) to ×50 (level 3) under 145's prices. On main the best-value path stayed on level 1 (24/3 rounds, then level 2 never overtook). Ten quick `bot paths` runs, best value then the cheapest path with keys Chain Lightning > Explosion > Frag > Splitter, 8 seeds, 90 rounds.
- **Numbers moved:** HP 2-40 / 50-150 / 220-1,000 -> 2-25 / 25-60 / 60-180; bosses 700 / 15,000 / 2,000,000 -> 1,000 / 7,000 / 200,000. Damage ×1.3 -> ×1.15; Multiball 1,000 ×8 -> 700 ×4; Combo 7,500 -> 800, Combo Window 1,000, Return Lane 900, Bounty 700, Shove 900, Guide Bounces 1,200, Lightning Damage 1,200, Static 1,500, Splitter Health 1,500, Vault 2,000, Arena Size and Capacitor 2,500, Damage % 3,500, Ball Speed 4,500; level 3's 20 coin mechanics ÷8 (Crit 2,500 to Magazine 30,000). The levels' shapes and advance are unchanged. Your call: these levers, not the field. Combo has to be cheap (1,500 kept level 1 farming for 36 rounds), and level 3's mechanics cheap enough to buy on level 2, which needs them.
- **Best value (69 rounds):** phases 11/9/9, 15/5/9, 15/11; round 1 breaks 17 bricks; the ball deals 16 at level 1's clear; never 2 rounds without a purchase. Multiball 1 at round 16 (late level 1 phase 2), Damage % at 41 (the last round of level 2 phase 2), Ball Speed at 45 (level 2 phase 3). Cheapest: 13/19/9, 16/5/8, 16/11. Still off for 165: level 1 phase 3 and level 2 phase 3 a round or three long; level 3 phases 1 and 2 long (its boss share grows a few % a round); the cheapest path's level 1 phase 2 (19) as it buys Multiball late; median pay ×12 then ×4 a level.
- `phases.gd` (and so the Admin presets) is cut from that run's best-value path; docs (design.md "Where it stands", levels.md, upgrades.md, demo-release.md item 13) and the tests that pin prices and HP follow. `test`, `boot` and `bot check` pass. Not run: shots, clips and the gallery's bot report (`bot page`).
