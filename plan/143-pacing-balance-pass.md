---
id: 143
title: Balance pass toward the new pace, with the report
status: done
kind: build
parent: 133
blocked_by: [142, 144]
model: opus
---

## Original ask
> Identify weakpoints where it is too long or two quick to go through a phase. Identify where there are gaps between upgrade costs where players are not regularly getting upgrades.

> The level should start with the ball doing relatively low damage to bricks and end with 1 shotting early bricks and two shotting later bricks.

## Intent
With the new rules, upgrades and web in, run the bot's paths and tune the numbers toward 133's goals: the round 1 check, phase lengths in their bands, phase 2 about half of phase 1, a purchase at least every 2 rounds, the overtake about halfway through the next level's phase 1, and level 1 ending with early bricks one-shot and later ones two-shot. Then recut the phase table and Admin presets from the default strategy and publish the report.

## Done when
- Numbers in `data/` and the level scenes are tuned; the report (138) is rebuilt from the final run and published, with the flags that remain and why, linked in Notes.
- `src/debug/phases.gd` and the Admin presets are cut from the default strategy's path at its phase changes.
- Docs give the measured numbers ("Where it stands").
- `test`, `boot`, `bot check` pass.
- Status set to needs-input for the user to review the report.

## Decided
- See 133. These are goals, not hard requirements: a goal missed for a reason is reported, not forced.

## Your call
- Which numbers to move, how many seeds and strategies to run.

## Pointers
- `docs/design.md` ("Progression"), `docs/design/upgrades.md`, `docs/design/levels.md` (brick HP and boss table), `data/`, `levels/`.
- `src/debug/phases.gd`, `src/debug/admin.gd`.

## Feedback
> Lets make a general design rule that the boss reaches the loss line around 90s round +5s per level (level 1 -> 90s; level 2 -> 95s; etc). This is not a hard rule and is just a general guideline when designing levels. I also want to aim for a steady increase in payout and a steady increase in per brick payout and steady increase in payout per round. How can I accomplish this with tweeking density & arena size per level?

> Yes, add them and start 145.

Closed into 145, which takes the level guidelines from the planning chat. The three review questions (late level 2 pay, two hits on level 1's back bricks, any direction) were left unanswered: 145 works toward 133's original targets.

## Notes
- A quick pass, as asked mid-run: tuned level 1, then 2, then 3 with two paths (best value and cheapest with keys chain_lightning > explosion > frag > splitter, 8 seeds a step), then one final `bot paths` run of all 30 strategies (6 plus 24 key orders, not 8; 11 seeds, 8.4 min). Moved: level 1 bricks 2 to 40 HP, boss 350 HP, lump 4,500; Damage +0.5 a copy at ×1.3; Combo 3,000, `combo_breaks_per_step` 12 and `combo_window_shrink` 0.7 (Combo alone multiplied a round's pay ×5 to ×10); level 2 bricks 40 to 240, lump 14,000; level 3 boss 350,000 HP. Docs (design.md "Where it stands", levels.md table, upgrades.md, devtools.md, CLAUDE.md) and the tests that hold those numbers updated.
- Report: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui (gallery version `1797553683-66b8`, "Bot report after the balance pass", `plan/mockups-ball/r/143-1-bot-report.html`; rendered in headless Chrome). Flags still on, all left for 145: level 1's phase 1 is 8 rounds (10 to 20), phase 2 10 to 11 (5 to 10) and phase 3 2 to 3 (4 to 8), because level 2 overtakes it almost at once; round 1 breaks 11 bricks (12 to 24); level 2's phase 1 is 0 to 2 rounds because its open lanes reach the boss at once (accepted in 133); level 3's phase 2 is 0 to 2 (3 to 6); level 2 pays about 100,000 a round once Combo is owned, so level 3's upgrades get bought on level 2. Level 1 ends with the ball dealing 15: front bricks in one hit, the back (40 HP) in three, not two. No gaps over 2 rounds on the two tuned paths; the idle flags are on the category-first paths.
- Your call: the default strategy is best value (first in the list); `phases.gd` is that path's purchases cut at its phase changes (a phase that starts on the same round as the one before adds nothing). The ±1 split between level 1's phases 1 and 2 moves with the seeds (8 seeds gave 17 and 2, 11 gave 8 and 11): the median round's distance sits at 0.9 to 1.0 for many rounds, and boss damage flips on it.
- `test`, `boot`, `bot check` pass. Not run, may change: the clips `tb_b3c_spree` and `web_fill` and the store shots that use the Admin presets (`Phases`). No new look in the game.
