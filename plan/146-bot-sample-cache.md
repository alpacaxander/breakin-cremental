---
id: 146
title: The bot shares samples of the same upgrades between paths
status: ready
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
