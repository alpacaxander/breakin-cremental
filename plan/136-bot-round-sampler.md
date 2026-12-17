---
id: 136
title: The bot: one player, a parallel round sampler, damage by source
status: done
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

## Notes
- `tests/balance.gd` rewritten: one `Player` (consts REACTION 0.12, AIM 8, STEER 0.8, FOCUS 0.8, PADDLE 0.8, applied as `stats.paddle_speed *= 0.8`), modes `sample` (default, `level=all`), `check`, `trace` and the internal `worker`; skills, campaign, merge, batch, phases, `STAGE_GOALS` and the probes are gone. `Tally.damage` (via `Tally.dealt` in `Round.hit_brick`, `Round.SOURCES`) counts HP taken, overkill excluded, boss and Vaults included, under ball, crit (the crit's extra share of a ball hit), explosion, lightning, frag, burn; Execute, Opener and Deep Strike do not exist yet, so 139 adds theirs.
- Processes: `workers=` (default the CPU count) Godot children via `OS.create_process` (`--headless --quiet`, args passed through), each writes `tests/out/bot/<out>/L<level>-<k>.json` with its seed share; the parent polls `OS.is_process_running`, joins in seed order and summarizes (min, quartiles, max, mean per number; shares damaged/killed; ends). `out=` names the JSON and worker folder so runs can go at once. JSON: `{samples: [{level, upgrades, seeds, summary, rounds}], args, seconds}`. Distance is the furthest share of the boss's way to the loss line.
- `bot phases` survives as `sample phase=N` (the phase table's copies in place of `ranks`) until 143 recuts it.
- Checked: `bot check` passes in about 3 s (one ball lost in 0% of 40 test-board rounds at 80% speed; same seed same line; every source shows at max ranks; 2 workers equal one process); `bot sample level=3 phase=3 seeds=32` on 16 workers ran in 5 s; `test` and `boot` pass. Callers updated: `tests/shots/store.gd` (`Player.new(7)`), CLAUDE.md, architecture.md, design.md, levels.md, devtools.md, phases.gd. No clip or shot was run; nothing new to see in the game.
