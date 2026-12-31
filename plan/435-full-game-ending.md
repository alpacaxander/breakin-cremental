---
id: 435
title: The full game ends on its own screen, not "thanks for playing the demo"
status: running
kind: build
---

## Original ask
> There seems to be a bug for the end of game screen showing 'thanks for playing the demo' but we were not in the demo build.

Asked what the full game should do when level 10 is beaten, the owner picked: "Full-game ending" (the full game gets its own end screen in place of the demo's; the demo build keeps the demo screen).

## Intent
- Beating the last level of the full game (level 10) shows a full-game ending that says nothing about a demo.
- The demo's end screen ("thanks for playing the demo", the wishlist) shows only in the demo build. *(assumed: the demo cut as the first 3 levels is not built yet, so for now only something that marks a build as the demo, such as an export feature tag, needs to exist for it to key on.)*

## Done when
- Winning level 10 for the first time in a run from the project shows the full-game ending, once, and never the demo's text.
- A build marked as the demo still shows today's demo end screen.
- The Admin panel's "End of demo" jump still opens a screen, and the full-game ending can be reached from it too.
- docs/business/demo-release.md item 8 and the screen's doc lines say which build shows which.
- `tests/run.sh test` passes.

## Decided
- The full game gets its own ending screen; the demo build keeps the demo screen (the owner).

## Your call
- The ending's wording, kept short (no explanatory lines; the owner wants minimal UI text), and whether it keeps the feedback link. No wishlist button in the full game.
- How a build is marked as the demo (an export preset feature tag checked with `OS.has_feature` is a sensible start), and whether it is one screen with two texts or two screens.

## Pointers
- `src/menu/end.gd` and its scene — the demo's end screen and `take()`.
- `src/level/level.gd` — `_ending()`.
- `src/main.gd` — `show_end`.
- `src/debug/admin.gd` — the "End of demo" jump.
- `export_presets.cfg` — the release presets.
- `docs/business/demo-release.md` — item 8.

## Feedback

## Notes
