---
id: 445
title: Recut the phase table for one level size and the new upgrades
status: running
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
