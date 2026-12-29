---
id: 364
title: Playtest metrics to a local file
status: done
kind: build
blocked_by: []
---

## Original ask
> Add a system to get some game metrics. This can be a local only (non prod) feature. Writing to a local git ignored file. This is for me to know how playtesters generally play the game.

Asked where playtesters will play, the owner chose "From this repo": they play on a machine with the project checked out, run from the editor or `tests/run.sh`; metrics go to a git-ignored file in the repo, and release builds never record.

## Intent
While the game runs from the project, it records how it is played to a git-ignored file in the repo, so the owner can read how playtesters generally play.

## Done when
- Playing from the project (the editor, or `nix develop -c godot` on the main scene) appends what was played to a git-ignored file in the repo; `git status` stays clean after a session.
- An exported build records nothing and writes no file.
- What it records answers how a player generally plays: at least each round (level, phase reached, how it ended, its length, what it paid) and each purchase or undo on the web, with times, so a session can be read back in order. A session is told from the next, and from another tester's.
- Tests, shots, clips and the bot don't write to the owner's file.
- `tests/run.sh test` and `boot` pass, with a check that a session's records are written and read back.
- `docs/devtools.md` says what is recorded, where, and how to read it; `docs/architecture.md` places it.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Local only, never in a release build; a git-ignored file in the repo (the owner).
- Playtesters play from the repo (the owner).

## Your call
- The file's path and format (one JSON object a line is an easy start), what else is worth recording (quits, pauses, settings, the hints shown, time on the upgrade screen), and how a tester is named or told apart.
- Whether a small reader (a summary of a file) is worth adding now, and whether the Admin panel shows or toggles it.
- Keep it small: listen to the round's and the web's signals, no gameplay code changes.

## Pointers
- `docs/architecture.md` ("The round" and its "Signals", "Autoloads", "File layout"); `src/autoload/` (`progress.gd`, the save), `src/hub/web.gd`, `src/play.gd`; `src/debug/admin.gd` and `docs/devtools.md`.
- `.gitignore`; `tests/run.sh` (it moves `user://` to `tests/out/user`).

## Feedback

## Notes
- Added `src/debug/metrics.gd`, which `Main` adds next to the Admin panel in debug builds. It writes one JSON line per event to the git-ignored `playtest.jsonl` at the repo root, and only when the editor binary runs Main as the scene with a window. Events: `start` (tester, save as found), `buy`/`undo`, `round` (level, outcome, phase, seconds, coins, gold, boss share taken, best combo, first clear), `hint` and `end`. Every line carries `time`, `t` and `session`. The new `_metrics` check in `tests/cases/state.gd` writes a session's lines to a test file and reads them back. Docs: devtools.md ("What exists today") and architecture.md (file layout).
- `tests/run.sh test` and `boot` pass. Running the main scene under xvfb wrote `start`/`end` to `playtest.jsonl` and `git status` stayed clean. A one-off case (since deleted) drove a real level screen: Retry logged `left` and a lost ball logged `ball lost`. The exported build was not run. It records nothing by construction: the export excludes `src/debug/*`, and `Main` loads the file only in debug builds and only from the editor feature.

### For review
- Gate: the `editor` feature, Main as `current_scene`, and a display that is not headless. Other options were an env var set by `tests/run.sh` (but testers may launch through it) or a project setting. This gate is the one that keeps every harness (all of them instantiate Main under their own scene), the bot and boot out, with no setup.
- File: `playtest.jsonl` at the repo root, one JSON object per line, appended. Every session and tester shares the one file and is told apart by `session` (start time plus a random suffix) and `tester` (`$PLAYTESTER`, else `$USER`). Other options were one file per session, or a folder. One appended file is the simplest to grep or feed to jq.
- Phase per round: 1 when the boss took under 25% of its HP, 2 at 25% or more, 3 when killed (the bot's REACHED). The bot's phases are per level across rounds; per round, this is the nearest reading.
- Rounds are found by polling the level screen for a new `round` (the screen announces none). This avoids a hook in level.gd. Adding a `round_started` signal would be the alternative.
- Left out: a reader (the jq lines in devtools.md cover it), an Admin toggle, pauses, settings, and an explicit hub-time event (hub time is the gap between lines). Admin rank edits are recorded as buys and undos.
- The existing release play log (`user://playlog.jsonl`, `PlayLog`) is unchanged. It is the release feature for testers who send files (demo-release item 20). These metrics are the separate dev-only file.
