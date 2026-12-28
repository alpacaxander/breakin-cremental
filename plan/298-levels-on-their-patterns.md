---
id: 298
title: Levels 4 to 10 on their own patterns, in a placeholder order
status: running
kind: build
parent: 288
blocked_by: [220]
---

## Original ask
> Build out all levels.

And on stage 2: "Scale hp and arena size as we normally do with new levels."

## Intent
Put the seven new patterns (Stairs, Scatter, Locks, Teeth, Big blocks, Invaders, Jostle) into the game as levels 4 to 10, in place of 295's Columns copies, in a placeholder order that the factor pass (299) and the ordering (300) replace. Each level keeps the HP and arena size of its place in the list, so a pattern can move without retuning.

## Done when
- Levels 4 to 10 each use one of the seven patterns, at its 220 density, with the rows and HP its place gives (295's growth).
- Every pattern's movement, boss throws and density work at every place it could be put, up to 64 rows with Arena Size (209).
- The level dialog's pictures and the Summary show each level.
- `docs/design/levels.md` describes the seven levels; `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- HP and arena size come from the level's place, as with new levels (stage 2's answer).
- The order is a placeholder; 300 sets it from the factor.
- No balance-bot runs (sample, sweep, paths, procs): balance by reasoning, and say in For review what would want checking. `tests/run.sh bot check`, the 5 s self-check, still runs. 299 measures and 301 balances with the bot.

## Your call
- The placeholder order (the planning session's or 210's density order is a fine start).
- Each pattern's speed. 221's open question applies: should a speed set with rows hold the seconds or the columns a second? Pick one, say which and why in Notes.
- Whether `tests/dump_levels.gd` (221's exporter, now committed) needs to change to regenerate 221's page.

## Pointers
- `levels/` (the ten scenes), `src/sim/board.gd`, `src/sim/level_move.gd`, `src/sim/crate.gd`; `plan/212-generator-and-demo-levels.md` to `plan/217-big-blocks-level.md`, `plan/222-invaders-generator.md`, `plan/224-jostle-generator.md` (each pattern's build and its Decided).
- `plan/221-level-parameter-explorer.md` Notes (its questions) and `tests/dump_levels.gd`.
- `docs/design/levels.md`.

## Feedback

> Middle path

(Answering the planner's choice: no bot runs in 220, 298 and 300; the bot kept for 299's measurement and 301's final balance.)

## Notes
