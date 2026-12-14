# Dev tools

A list of testing and authoring tools to build, for playing and tuning the game by hand. None of them exists yet. The numbers are fixed ids: refer to an item by its number, and don't renumber when one is done or dropped.

## What exists today

The Admin panel (`src/debug/admin.gd`), opened with ` (backtick) in a debug build. Besides opening one screen, it only edits the save:

- add coins or zero them;
- set the highest level unlocked;
- open a screen that shows only under a condition, with the save left as it is: today only the end of the demo (End of demo), which otherwise shows once, after the round that first clears the last level. A Summary's first-clear look comes only from a round that clears (items 2 and 8), and a hint only at its moment, so neither has a button;
- apply a preset: the nodes owned at the start of each level's three phases (`src/debug/phases.gd`, the phase table in upgrades.md, which `bot phases` measures), or after the last clear;
- show every web node in the hub, locked ones as previews;
- set how many copies of each upgrade are owned, with Max all and Clear all;
- own every power upgrade (Max powers).

Nothing in it acts on a round in progress.

The play log (`src/level/play_log.gd`), in every build: one JSON line per round, appended to `user://playlog.jsonl` beside `save.json` (`~/.local/share/breakin-cremental/` on Linux, `%APPDATA%\breakin-cremental\` on Windows, `~/Library/Application Support/breakin-cremental/` on macOS). Each line holds the level, the round's number on that level, how it ended (cleared, which is the boss killed; line crossed; ball lost; or left from the pause panel), the score, the boss's HP left, the coins paid, the best combo, whether it was the level's first clear, and the web nodes bought since the round before. A tester sends the file, to set real players beside the bot's rounds per level. The header of `play_log.gd` gives a line's fields.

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

6. **Queue a power or spawn a drop.** Test every power on any level, without its brick.
7. **Spawn a ball at the cursor, and drag the ball.** Aim it at a spot such as a gap between two pairs on level 2.
8. **Set the combo and the score.** See the bloom at combo 160 or 300 without earning it, and kill the boss to test the key payout.
9. **Click a brick to set its HP, break it or bring it back.** For testing chains, Splitter Spread and the advance.
10. **Special bricks by hand.** Set any special brick's count or chance for the next round, without the upgrades.

## Live tuning

11. **Stat overrides.** Sliders for the values the upgrades feed (paddle size and speed, combo window, Booster speed, Zap range, Blast size, Valve duration and so on), applied to the next round without buying anything. Needs a hook where stats are read from `Progress`; the most costly item here.
12. **Effects sliders.** `COMBO_TOP`, shake, freeze length, bloom strength and trail length, with a button that prints the current values to paste back into `src/level/fx/fx.gd`.
13. **Fire an effect or audio cue on demand.** One button per effect and per cue. Nobody has listened to the audio yet.

## Seeing what the rules are doing

14. **Round readout overlay.** Live hits, breaks by kind, combo, multiplier, ball speed, boosts, and the coins the round would pay now.
15. **Collision overlay.** The swept path, the edge each hit resolved against, the paddle lane and the loss line.
16. **What keeps the round alive.** A ball caught or held in a Black Hole, a brick waiting to go off or a volley pending, for when a round fails to end.

## Bot and save

17. **Watch the bot play.** Run the balance bot's player in the real level screen at a chosen skill, to see why a round pays what it does.
18. **Replay a seed.** Play the round the bot played on a given seed, with its special bricks where they fell.
19. **Save slots.** Export and import named saves, wipe the save, and load a version 1 file to test the refund.
20. **Presets for the other skills.** The clumsy and good players' campaigns beside the average one.

## Smaller conveniences

21. **Hotkeys without the panel.** Restart, time scale, pause and skip. The panel is a window and takes the input while it is open, so anything used in the middle of a round needs a key.
22. **Toggle the CRT and bloom, and a screenshot without the UI.**
23. **Reload a level or data file while running.** Repaint a level or edit a `.tres` and see it without restarting.

## Level editors

24. **Pattern editor.** Paint a phase 1 pattern, its bricks, HP and painted special kinds, set the row count, the end distance, the boss's HP and lump sum, and save to `levels/level_N.tscn`.
25. **Play from the editor.** One key to start a round on the level as painted and generated, and one to come back to where you were painting.
26. **Level readout.** Bricks up to the end distance, total hits, the highest possible score and the boss's lump sum as a share of it, when the boss comes into view and reaches the line, updated as you paint.
27. **New level.** Copy a template, pick the rows, and have it counted and shown in the hub, with no other file to touch.
28. **Bot run on this level.** Run a batch from the editor and show the first boss kill and what a round pays for each skill.

## Web and upgrade editors

29. **Web editor.** Drag nodes on the grid, draw and cut connections, assign an upgrade to a node, and mark key nodes.
30. **Web checks while editing.** Every node reaches the seed, each upgrade has as many nodes as its max rank, the copies are in buying order, and nothing overlaps.
31. **Upgrade editor.** Cost, growth, max rank and effect values in one form, with the price ladder it produces shown beside it.
32. **Economy table.** Every upgrade in one table with prices by band and the totals (6 keys; the coin total is to be counted again after the redesign), editable in place.
33. **Kind editor.** Each brick and power kind's HP, worth, size, count and chance, with its colour picked from the palette.

## Other editors

34. **Seed library.** Save, name and replay round seeds worth seeing again, including ones the bot finds.
35. **Preset capture.** Save the current nodes and levels as an Admin preset, replacing the hand copy from `tests/out/bot/campaign.json`.
36. **Cue editor.** Change a synthesised cue's parameters and hear it at once, then write them back to the script.

## Where the editors should live

Levels and the web are already scenes painted and arranged in Godot's editor. In-game versions of 24 and 29 would rebuild what that editor already does. The cheaper route is to add the missing parts to Godot as `@tool` scripts: the readout (26), the web checks as editor warnings (30), play from the editor (25) and preset capture (35). A full in-game level editor is only worth building if players are meant to make levels.

## Order

1. **First, for the first hand play-test:** 1, 2, 3, 4, 5, 12, 14 and 21.
2. **Next, as play-testing asks for them:** 6 to 10, 13, 15 to 20, 22 and 23.
3. **Authoring, as `@tool` scripts:** 25, 26, 30 and 35, then 27, 28, 31, 32 and 34.
4. **Only if something calls for them:** 11, 24, 29, 33 and 36.

Before any of it, the panel needs splitting: today every tool would add to `admin.gd`'s `_build`, so two built at once would collide. One file per tool, which the panel lists by itself, comes first.
