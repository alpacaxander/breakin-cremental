---
id: 298
title: Levels 4 to 10 on their own patterns, in a placeholder order
status: done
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
- **Built:** `levels/level.gd` gains `pattern` and `pace`. A level scene with a pattern is a place: `Levels.read` takes the pattern scene's bricks, title, colours, advance and density, tiles them down to the place's rows (`Board.grow`, front column as painted) and uses the place's rows, HP, boss, length, keys and columns a second. Levels 4 to 10 are now places with 295/296's numbers. The pattern scenes are unchanged, so `read_named` and their tests are too. The level dialog's pictures lay a level out at its own density, since a generated pattern paints only one column. Docs: levels.md (the 4 to 10 table, the sections now "Level n: ...") and architecture.md. `tests/cases/levels.gd` `_places` checks each placed level's numbers and pace, that it reaches its last row, that it comes on with no body stuck as placed and with Arena Size and Density maxed (64 rows), and its throws.
- **Fixed on the way:** Invaders' front squadron could never step onto the grid's edge: `back` -1 left no room ahead of nothing. From about 32 rows the loss line is under column 4, so it stopped short and a round where the ball was kept up never ended; contracts' level 9 on a fresh save ran 6 minutes. `Round._march` now starts `back` at -2. The physics fuzz, now drawing these levels, lets balls off at Locks, Teeth, Invaders and Jostle's shifts (by rule they move a ball; ponytail comment). It also no longer meets a loose crate by its bounding box or checks a mirror off one.
- **Checked once, not committed (about 4 min):** each of the 7 patterns at every place 1 to 10 (rows and pace), as placed and at +16 rows, ranks 0 and 4, comes on with no body stuck. The one exception is Blocks at 20 to 24 rows faster than 1 column a second. There the check's resting ball holds a block for ADVANCE_WAIT (2 s), which is longer than the cycle: an artefact of the still ball. It passes from 28 rows, and Blocks plays level 6 at 32 rows. Throws at rank 0 pass at every place for the five patterns `_throws` models (Invaders' and Jostle's have their own tests). The exception is Locks at 12 rows, where some pieces of its 3-square blocks are thrown at 3/4 of the back HP; Locks' own 12-row read does the same, so it predates this ticket.
- **Your call:** order 4 Teeth, 5 Scatter, 6 Blocks, 7 Stairs, 8 Locks, 9 Invaders, 10 Jostle (210's density order, then the two added since). Speed: the place sets the columns a second (`pace`), and the pattern's `every` and `apart` are scaled to it with `by` kept. The place also sets the rows, so this holds the place's seconds to the line (78 to 68 s, as 295 had them). Arena Size then keeps the columns a second (212). `tests/dump_levels.gd` needs no change: it reads the patterns by name and levels 1 to 3 by number. Add "invaders" and "jostle" to its NAMES to put them on 221's page.
- `tests/run.sh test`, `boot` and `bot check` pass. No bot runs (Decided). Shots: the level dialog shows all ten levels' patterns, the Summary reads "LEVEL 4 - TEETH", and level 10 plays at 64 rows, rank 4. The `levels` shot list (scenes as the editor shows them) draws only the outline for 4 to 10, as a place scene has no tiles.

### For review
- **Placeholder order** Teeth, Scatter, Blocks, Stairs, Locks, Invaders, Jostle. Other options: alphabetical, or by measured fill at 64 rows. Chosen because 210's order is the one already reasoned (rank 0's fill climbing); 300 replaces it.
- **Speed follows the place, not the pattern.** Other options: keep each pattern's own 1 column a second, which would make rounds 2 to 3 times longer at 40+ rows with the boss at the line after 3 to 5 minutes; or hold each pattern's own 68 s to the line at every place. Chosen so a pattern moves with nothing to retune and 295's pacing stays. For 301: a pattern's rhythm speeds up with its place. Locks snaps every 1.08 s at level 8, Stairs' rows roll every 0.63 s at 7, and Jostle's field steps every 0.38 s at 10. If that feels frantic, a bigger `by` at the same columns a second keeps the rhythm.
- **The front column stays as painted** (24, Invaders 44) at every place, as Columns' 29 did on levels 4 to 10. Other option: scale it with the columns, so the field starts as far back on a big arena.
- **Invaders' edge fix** is a rules change. It was judged a bug: the round could not end.
- **For 299/301 to check with the bot:** the HP was set for Columns at 25%. Every pattern lays about 25% at rank 0 (Stairs 33%), but their brick sizes and shapes differ, so pay a round will differ. Level 10 at 64 rows and rank 4 lays about 10,000 to 14,000 bricks (a round builds in 0.3 to 0.6 s headless). Check the bot's and the frame's time there.
