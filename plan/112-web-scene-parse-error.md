---
id: 112
title: Fix the web scene parse error on quitting a level
status: running
kind: build
blocked_by: [111]
---

## Original ask
> Add a bugfix for this stacktrace:
>
> ```
> ERROR: res://src/hub/web.tscn:73 - Parse Error: Unknown tag 'NodePath' in file.
>    at: _printerr (scene/resources/resource_format_text.cpp:41)
>    GDScript backtrace (most recent call first):
>        [0] web_nodes (res://src/autoload/progress.gd:345)
>        [1] copies (res://src/autoload/progress.gd:334)
>        [2] add (res://src/level/play_log.gd:33)
>        [3] _quit (res://src/level/level.gd:198)
>        [4] _input (res://src/main.gd:216)
> ERROR: Failed loading resource: res://src/hub/web.tscn.
>    at: _load (core/io/resource_loader.cpp:317)
> SCRIPT ERROR: Cannot call method 'get_state' on a null value.
>           at: web_nodes (res://src/autoload/progress.gd:345)
> ```
> (each error repeats the same backtrace; trimmed)

## Intent
Quitting a level logs the round to the play log, which reads the web scene; `src/hub/web.tscn` failed to parse at line 73, so `Progress.web_nodes()` called `get_state()` on null. Find the cause and fix it, so quitting a level raises no error.

## Done when
- Notes say what made `web.tscn` fail to parse at line 73.
- Quitting a level mid-round (the path in the trace: `main.gd` `_input` → `Level._quit` → `PlayLog.add` → `Progress.copies` → `Progress.web_nodes`) raises no error, with a test that walks that path if none does.
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Your call
- The fix, and whether `web_nodes()` should guard a scene that fails to load.

## Pointers
- `src/hub/web.tscn`; `src/autoload/progress.gd` `web_nodes` (line 345) and `copies` (line 334); `src/level/play_log.gd` line 33; `src/level/level.gd` `_quit` (line 198); `src/main.gd` line 216.
- When the error was reported, ticket 111 (Cut the Spare Ball upgrade) was running and had `web.tscn` edited but not committed; line 73 at `e7e17bb` was the SpareBall node's. The error may have come from that half-edited file. If it does not happen on main after 111, say so in Notes and change nothing but the test or guard you chose.

## Feedback

## Notes
