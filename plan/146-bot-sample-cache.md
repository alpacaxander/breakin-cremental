---
id: 146
title: The bot shares samples of the same upgrades between paths
status: done
kind: build
parent: 133
---

## Original ask
> Is there any way to speed up the balance pass? Maybe make it less accurate but faster then queue up a more in depth version?

> Yes, set it all up and mark as ready

## Intent
The bot's paths often stand on the same set of upgrades at the same level, in one strategy or across several, and each samples it again. Sample each such state once and share the result, so a full run of every strategy costs less, starting with 145's in-depth balance pass.

## Done when
- Within one `bot paths` run (and, if cheap, across runs with the same numbers), a level and set of upgrades is sampled once and its result reused by every path that reaches it; a change to any number in `data/` or the level scenes never reuses a stale result.
- The same arguments still give the same report.
- Notes give a full run's time before and after.
- `bot check` covers the reuse; `test`, `boot`, `bot check` pass.

## Decided
- See 133 ("The bot").

## Your call
- The key for a state, whether the cache lives on disk, and how a stale one is told apart.

## Pointers
- `tests/balance.gd` (the sampler and paths from 136 and 137), `tests/run.sh`.
- `docs/architecture.md` ("Tests").

## Notes
- `_run` now samples every state on the same seeds (base + 1 to base + seeds) in every round, not new ones each round, so a level and set of upgrades is played once a run, whichever path or round reaches it (`_rounds`, keyed "level ranks seed"); a path that buys nothing reuses its own last sample. This changes the paths' numbers from before (same arguments still give the same report: a cold and a warm run's paths.json are identical but for `seconds`).
- Your call: the cache is on disk, `tests/out/bot/cache/<md5>.bin` (store_var), loaded and saved by `bot paths` only; the md5 is over every file in `src/`, `data/`, `levels/`, plus `tests/balance.gd` and `project.godot`, so any change there plays everything again, and the old file is deleted. Per-unit keys mean `seeds=20` reuses a `seeds=11` run's rounds.
- Full `bot paths` (30 strategies, 11 seeds, 150-round cap, 16 workers): before 552 s and 9,845 rounds played; after, cold 437 s and 7,744 rounds; warm (same numbers) 4.6 s and 0 rounds. Most of the cold run left is worker boots (one batch a round, 150 rounds).
- `bot check` reruns its 3-round path and checks it plays no new round and comes out the same. `test`, `boot`, `bot check` pass; a byte changed in `data/balance.tres` was checked to replay and prune the cache.
