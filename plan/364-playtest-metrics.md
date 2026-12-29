---
id: 364
title: Playtest metrics to a local file
status: running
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
