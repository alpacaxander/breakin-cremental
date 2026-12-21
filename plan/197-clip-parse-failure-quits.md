---
id: 197
title: A clip whose script fails to load quits instead of recording forever
status: done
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
- Built (ae7c08d): the guard is in `tests/clips.gd` only. A script with a parse error still loads, as a GDScript that can't instantiate, so `.new()` gave null and the next line stopped `_ready` while the movie kept recording. Now `load()` is checked with `can_instantiate()` and a bad script goes through `_fail` (push_error, quit 1). `tests/run.sh` needed nothing: its `clean` fails on the error, and its EXIT trap deletes the AVI and override.cfg.
- Checked under `timeout 60` with MEDIA set to a scratch folder in tests/out/: before the fix, a throwaway `tests/clips/zz_bad197.gd` with a parse error ran into the timeout (exit 124). After it, that clip exited 1 in 4 s ("tests/clips/zz_bad197.gd does not load"), and a missing clip exited 1 in 3 s on the check that was already there. Neither left an AVI in tests/out/clips/, an mp4, or override.cfg. The throwaway clip and the scratch folder are deleted. `tests/run.sh test`: ok.
