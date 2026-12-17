---
id: 136
title: The bot: one player, a parallel round sampler, damage by source
status: ready
kind: build
parent: 133
blocked_by: [135]
cleanup: simplify
---

## Original ask
> Balance bot should also be completely reworked to remove skill and just asume the player is average at catching balls and almost never drops a ball when there is only one ball.

> The bot should be more for identifying performance at different levels with different upgrades to identify resources earned and progress made for use in charting for use in identifying balance opportunities. This running of single rounds with certain upgrades should be able to run a lot in paralell.

> For simplicity & balance lets say the bot plays well but moves at 80% the paddle speed.

> Also track damage from certain proc upgrades.

## Intent
Replace the bot's skills and campaign with one player and a sampler of single rounds: give it a level, a set of upgrades and a number of seeds, and it plays them across many processes at once and reports what each round paid, how far it got, whether it reached and damaged the boss, whether it killed it, and the damage by source. This is the base 137's paths and 138's report build on.

## Done when
- The bot has one player: today's good numbers, paddle at 80% of its upgraded speed. The skills, the campaign and `merge` modes, `STAGE_GOALS` and the probes are gone.
- `Round` tallies damage by source (ball, crit's extra, Execute, Opener, Deep Strike, Explosion, Lightning, Frag, Burn, as each exists) and the sampler reports it.
- A sample of one level and one set of upgrades over N seeds runs across several processes at once, each with its own output, with a summary per sample: coins, gold, distance reached (share of the level's distance), boss damaged, boss killed, round length, damage by source, paddle HP left.
- The same arguments give the same results; `bot check` checks the player and the sampler and still runs in seconds.
- `docs/architecture.md` ("Tests") and the bot's header describe it; `tests/run.sh` usage in CLAUDE.md is updated.

## Decided
- See 133 ("The bot").

## Your call
- How processes are launched and joined (one Godot process per worker, a worker count knob), the JSON shape, the CLI keys.
- Whether `bot phases` survives in some form until 143 recuts the table.

## Pointers
- `tests/balance.gd`, `tests/balance.tscn`, `tests/run.sh`.
- `src/sim/round.gd` (the tally), `src/sim/coins.gd`.
- `docs/architecture.md` ("Tests"), `docs/design.md` ("Progression").
