---
id: 143
title: Balance pass toward the new pace, with the report
status: ready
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
