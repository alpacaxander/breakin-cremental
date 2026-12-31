# Dev tools

A list of testing and authoring tools to build, for playing and tuning the game by hand. None of them exists yet. The numbers are fixed ids: refer to an item by its number, and don't renumber when one is done or dropped.

## What exists today

The Admin panel (`src/debug/admin.gd`), opened with ` (backtick) in a debug build. Besides opening one screen, it only edits the save:

- add coins, gold or keys, or zero them (the keys added are held in `Progress.key_bonus`, which is not saved, so a restart drops them);
- set the highest level unlocked;
- open a screen that shows only under a condition, with the save left as it is: today only the end of the game, as the demo build shows it (End of demo) or the full game (End of game), which otherwise shows once, after the round that first clears the last level. A Summary's first-clear look comes only from a round that clears (items 2 and 8), and a hint only at its moment, so neither has a button;
- apply a preset: the nodes owned at the start of each level's three phases (`src/debug/phases.gd`, the phase table in upgrades.md, which `bot sample phase=N` measures), or after the last clear. The table holds a path for every bot strategy, each taking the keys in 230's order (a proc personality its own first), cut at the phase changes it marks, and `tests/run.sh bot presets` remakes it (`src/debug/phases.json`) after a balance pass; the panel picks a personality (a bot strategy) and its key order, best value by default, and disables a phase that path never reaches;
- show every web node in the hub, locked ones as previews;
- set how many copies of each upgrade are owned, with Max all and Clear all.

Nothing in it acts on a round in progress.

The animation preset picker (`src/debug/looks.gd`, 426), opened and closed with F1 in a debug build, a window of its own at the top right: for picking each level's look in the game (425). Open a level and press F1; it can stay open while the round plays, and every change shows at once, with no restart. Its first row is 069 round 3's seven presets (Today, Quiet, Springy, Rush, Ripple, Clockwork, Built at the back, less the slide, since every move slides), its second the open level's own three (384 to 413), and under them the note of the one lit. Under those, a switch for each of the game's six beats: warning glow, landing shake, landing squares, arrival swell, hit flash (a brick hit that holds: its swell and chips) and break pop (a break's squares and swell), and one for each of the ideas in the game: stretch and squash, smear and unfold in (428; docs/art.md, "Shape ideas"). A preset sets every switch; it stays lit while the switches match it and goes dark once one is flipped by hand. An idea a preset names that the game does not have yet (427 adds them) is ignored. Each level opens on its own look (436; docs/art.md, "Moving level"), the owner's pick, which the picker shows lit; a change by hand holds through Retry until a level opens, and the second row follows the level open. Nothing is saved, and the tests and shots play each level's look. The looks themselves are on the pattern scenes (`look` in `levels/<name>.tscn`), so an export, which leaves `src/debug/` out, has them; a new pick is copied there. The presets are copied into `src/debug/looks.json` (the game reads nothing under `plan/`): 069's under `"069"`, each level's under its pattern's name, as `plan/mockups-ball/r/382/<level>-<n>.json` has them; copy a new or changed one there.

The play log (`src/level/play_log.gd`), in every build: one JSON line per round, appended to `user://playlog.jsonl` beside `save.json` (`~/.local/share/breakin-cremental/` on Linux, `%APPDATA%\breakin-cremental\` on Windows, `~/Library/Application Support/breakin-cremental/` on macOS). Each line holds the level, the round's number on that level, how it ended (cleared, which is the boss killed; line crossed; ball lost; or left from the pause panel), the score, the boss's HP left, the coins paid, the best combo, whether it was the level's first clear, and the web nodes bought since the round before. A tester sends the file, to set real players beside the bot's rounds per level. The header of `play_log.gd` gives a line's fields.

The playtest metrics (`src/debug/metrics.gd`), only when the game is run from the project: from the editor, `nix develop -c godot` or `tests/run.sh` on the main scene, with a window. An export (it leaves `src/debug/` out and has no `editor` feature), the test, shot, clip and render harnesses (Main is not the scene they run), the bot and `tests/run.sh boot` (headless) record nothing. One JSON object a line, appended to `playtest.jsonl` at the repo's root, git-ignored. Every line has `time` (unix seconds), `t` (seconds into the session), `session` (its id: start time and a random suffix) and `event`: `start` (the tester, from `$PLAYTESTER` or else `$USER`, and the save as found: levels unlocked, coins, gold, copies owned), `buy` and `undo` (the upgrade, its rank now and the coins and gold after), `round` (as it ends or is left: level, outcome, phase (1: the boss took under 25% of its HP, 2: more, 3: killed), seconds, coins and gold paid, the share of the boss's HP taken, the best combo, first clear), `hint` (an onboarding hint's id as it shows) and `end`. Time on the upgrade screen is the gap between a round and the next. The header of `metrics.gd` gives the fields. Name a tester as they start, `PLAYTESTER=sam nix develop -c godot`, and read the file with `jq`, for example each round a line: `jq -r 'select(.event=="round") | [.session, .level, .outcome, .phase, .seconds, .coins] | @tsv' playtest.jsonl`, or a session's events in order: `jq -c 'select(.session=="<id>")' playtest.jsonl`.

## Rules for every tool

- Debug builds only. `Main` adds the tools when `OS.is_debug_build()` is true, so an exported release has none.
- The rules (`src/sim/`) stay free of debug code. A tool calls what `Round` already offers, or a small hook added for it that the game itself could use.
- A tool that changes the save goes through `Progress` and its signals, as the Admin panel does.
- A tool is one file in `src/debug/`. Adding one should not mean editing another.
- Each tool leaves one check in `tests/cases/` that fails if it breaks.

## Round control

1. **Time scale and pause.** 0.1× to 4×, pause, and advance one frame. The effects' strengths and timings have only been checked in still frames; this is how to judge them in motion.
2. **Advance control.** Freeze the advance, step it, or end the round now and go to the Summary.
3. **Instant restart with the same seed.** Replay a round with the same launch sway, to compare a change before and after.
4. **No ball loss.** The open paddle side bounces, so a level can be watched without playing well.
5. **Jump to any level and phase.** Go straight to Play or the Summary of any level, or to its boss. Replaces the panel's one-off buttons for single levels.

## Cheats inside a round

6. *Cut with the powers (ticket 080).*
7. **Spawn a ball at the cursor, and drag the ball.** Aim it at a spot such as a gap between two pairs on level 2.
8. **Set the combo and the score.** See the bloom at combo 160 or 300 without earning it, and kill the boss to test the key payout.
9. **Click a brick to set its HP, break it or bring it back.** For testing the advance.
10. *Cut with the special bricks (ticket 081).*

## Live tuning

11. **Stat overrides.** Sliders for the values the upgrades feed (paddle size and speed, combo window, ball speed and so on), applied to the next round without buying anything. Needs a hook where stats are read from `Progress`; the most costly item here.
12. **Effects sliders.** `COMBO_TOP`, shake, freeze length, bloom strength and trail length, with a button that prints the current values to paste back into `src/level/fx/fx.gd`.
13. **Fire an effect or audio cue on demand.** One button per effect and per cue. Nobody has listened to the audio yet.

## Seeing what the rules are doing

14. **Round readout overlay.** Live hits, breaks, combo, multiplier, ball speed, boosts, and the coins the round would pay now.
15. **Collision overlay.** The swept path, the edge each hit resolved against, the paddle lane and the loss line.
16. **What keeps the round alive.** A volley pending or a chain still to land, for when a round fails to end.

## Bot and save

17. **Watch the bot play.** Run the balance bot's player in the real level screen, to see why a round pays what it does.
18. **Replay a seed.** Play the round the bot played on a given seed.
19. **Save slots.** Export and import named saves, wipe the save, and load a version 1 file to test the refund.
20. *Cut with the bot's skills and campaign (ticket 133).* The phase presets come from the bot's paths instead.

## Smaller conveniences

21. **Hotkeys without the panel.** Restart, time scale, pause and skip. The panel is a window and takes the input while it is open, so anything used in the middle of a round needs a key.
22. **Toggle the CRT and bloom, and a screenshot without the UI.**
23. **Reload a level or data file while running.** Repaint a level or edit a `.tres` and see it without restarting.

## Level editors

24. **Pattern editor.** Paint a phase 1 pattern, its bricks and HP, set the row count, the end distance and the boss's HP, and save to `levels/level_N.tscn`.
25. **Play from the editor.** One key to start a round on the level as painted and generated, and one to come back to where you were painting.
26. **Level readout.** Bricks up to the end distance, total hits, the highest possible score, when the boss comes into view and reaches the line, updated as you paint.
27. **New level.** Copy a template, pick the rows, and have it counted and shown in the hub, with no other file to touch.
28. **Bot run on this level.** Run the round sampler from the editor on the save's upgrades and show what a round pays, how far it gets and whether it kills the boss.

## Web and upgrade editors

29. **Web editor.** Drag nodes on the grid, draw and cut connections, assign an upgrade to a node, and mark key nodes.
30. **Web checks while editing.** Every node reaches the seed, each upgrade has as many nodes as its max rank, the copies are in buying order, and nothing overlaps.
31. **Upgrade editor.** Cost, growth, max rank and effect values in one form, with the price ladder it produces shown beside it.
32. **Economy table.** Every upgrade in one table with prices by band and the totals (4 keys; the coin total is under [upgrades.md](design/upgrades.md#the-list)'s list), editable in place.
33. **Kind editor.** Each brick kind's HP, worth, size, count and chance, with its colour picked from the palette.

## Other editors

34. **Seed library.** Save, name and replay round seeds worth seeing again, including ones the bot finds.
35. **Preset capture.** Save the current nodes and levels as an Admin preset, beside the bot's (`bot presets`).
36. **Cue editor.** Change a synthesised cue's parameters and hear it at once, then write them back to the script.

## Where the editors should live

Levels and the web are already scenes painted and arranged in Godot's editor. In-game versions of 24 and 29 would rebuild what that editor already does. The cheaper route is to add the missing parts to Godot as `@tool` scripts: the readout (26), the web checks as editor warnings (30), play from the editor (25) and preset capture (35). A full in-game level editor is only worth building if players are meant to make levels.

## Order

1. **First, for the first hand play-test:** 1, 2, 3, 4, 5, 12, 14 and 21.
2. **Next, as play-testing asks for them:** 6 to 10, 13, 15 to 20, 22 and 23.
3. **Authoring, as `@tool` scripts:** 25, 26, 30 and 35, then 27, 28, 31, 32 and 34.
4. **Only if something calls for them:** 11, 24, 29, 33 and 36.

Before any of it, the panel needs splitting: today every tool would add to `admin.gd`'s `_build`, so two built at once would collide. One file per tool, which the panel lists by itself, comes first.
