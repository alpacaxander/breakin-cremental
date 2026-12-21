---
id: 197
title: A clip whose script fails to load quits instead of recording forever
status: running
kind: build
---

## Original ask
None: found by 189's agent. If a clip script fails to parse, `tests/clips.gd` doesn't quit, so `tests/run.sh clip` records with no length limit (about 5 GB of video each before it was stopped). The same kind of runaway recording filled the disk during 179.

## Intent
`tests/run.sh clip <name>` exits with an error when the clip's script can't be loaded, rather than recording an endless movie.

## Done when
- A clip name whose script fails to parse, or doesn't exist, makes `tests/run.sh clip` exit non-zero within seconds and write no movie.
- `tests/run.sh test` passes.

## Decided

## Your call
- Where the guard goes (the load in `tests/clips.gd`, or `tests/run.sh`'s clip step too).

## Pointers
- `tests/clips.gd` (the contract and the load), `tests/run.sh` (the clip step), `plan/189-trailer-8a-boss-versions.md` (Notes).

## Feedback

## Notes
