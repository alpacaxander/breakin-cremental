---
id: 151
title: The boss throws bricks when hit, on a 5 s cooldown, and seldom on its timer
status: done
kind: build
parent: 133
---

## Original ask
> The bosses should spawn bricks much less often and instead spawn bricks when hit on a cooldown of 5 seconds.

## Intent
The boss's timed throw comes much less often. Instead, hitting the boss makes it throw, at most once every 5 s.

## Done when
- A hit on the boss throws bricks, and another hit within 5 s of that throw doesn't.
- The timed throw comes much less often than every 6 s (every 3 s below a third of its HP) as it does today.
- A rules test covers both.
- `docs/design/levels.md` ("The boss") gives the new rule.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- The cooldown is 5 s.

## Your call
- The new timer, whether the rage speed-up stays, and whether a proc's hit on the boss counts as a hit.

## Pointers
- `src/sim/round.gd` (THE BOSS, `_throw_bricks`, `THROW_EVERY`, `THROW_FAST`, `THROW_RAGE`).
- `tests/cases/rules.gd`, `docs/design/levels.md`.

## Feedback

## Notes
- A ball's hit on the boss now throws, in step 4 like the timed throw, at most once every `Round.THROW_COOLDOWN` (5 s) counted from the last hit throw; a step throws once at most. The timer and the cooldown run apart (a timed throw does not reset the cooldown).
- Timer: `THROW_EVERY` 6 s -> 20 s; the rage speed-up stays, `THROW_FAST` 3 s -> 10 s below a third of the boss's HP.
- Only a ball's hit counts: a proc's hit (blast, lightning, shard, burn) throws nothing, so Burn ticks and chains don't keep it throwing on their own.
- rules.gd's throw check covers the 20/10 s timer, the hit throw with its cooldown, and a blast throwing nothing; levels.md ("The boss") gives the rule. `test`, `boot` and `bot check` pass.
