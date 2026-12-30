---
id: 169
title: The main trailer, remade for the game as it is now
status: ready
kind: group
---

## Original ask
> Go back to where we left off designing the trailer and replace everything with the new state of the game since there have been many changes. Make allowences and alternatives for things that changed & are no longer in game. This may be a multi agent setup to break things up and go into detail. Set it up to run in parallel and have its own claude artifact. The upgrade tree section of the trailer can wait until the above mockup is implemented but other than that continue with a gap or the old section of that trailer.

## Intent
The main trailer (`tests/media/trailer/main.txt`, nine chapters under one music thread, last worked on in 021 and cancelled when the design changed) is remade from the game as it is now. Every chapter gets new footage. Where a chapter shows something that has changed or is gone (placing items, the Black Hole, the shockwave, the Booster gate, Pairs), it gets a replacement from today's game, with alternatives for the user to pick from. The chapters are made in parallel, one agent each, and the trailer has its own artifact. Chapter 3, the upgrade spree, waits until 168's web layout is built; until then the cut holds the old chapter 3 or a gap.

How the trailer is made:
- `tests/media/trailer/main.txt` is the single source for the cut: chapters, cuts (master, in-point, beats, speed, caption) and the music thread. Its header gives the format.
- `tests/media/trailers.sh main` cuts it to `docs/business/media/video/trailer_main.mp4` and `.tsv`. From a worktree: `MEDIA=/home/paulsell/projects/breakin-cremental/docs/business/media OUT=<dir> tests/media/trailers.sh main`.
- A master is `docs/business/media/raw/<name>.mp4`, recorded from `tests/clips/<name>.gd` with `tests/run.sh clip <name>` (contract atop `tests/clips.gd`; `MEDIA=<dir>` writes elsewhere), or from the scripts in `tests/media/beats/`.

The old chapters: 1 the hook ("10 to 1 million"), 2 the loop once (PLACE, LAUNCH, BREAK, CASH OUT), 3 the upgrade spree, 4 before and after (a wipe from a fresh level to a maxed one), 5 the combo climbing, 6 mechanics (volley, Black Hole, shockwave), 7 a new level (COLUMNS, PAIRS, CHECKERBOARD), 8 the climax, then the end card.

Standing rules from the user (021):
- "Consider if the cursor is necessary on screen before including it. If it is required make sure it looks natural and doesn't jump around the screen."
- "Whatever you are doing to launch the window is putting it on my screen which may cause unintended consequences and interrupt what I was doing." Record only with `tests/run.sh clip` (xvfb) and render only with `tests/run.sh render`; never run Godot with a display.
- Commits hold the recipes (main.txt, clip and beat scripts), never the videos: `raw/` and `video/` stay git-ignored.
- "From now on keep old clips somewhere as archive / depricated in the artifact." (180's Feedback): a cut or alternative that is replaced moves to an archive section of the trailer artifact, still playable; its master stays in `raw/`.
- Recording rules since the disk filled (181 to 179): every recording under `timeout` with a seconds cap, stop under 20 GB free, nothing left running at hand-back.

How the parallel tickets work (170 to 173):
- Each works in its own git worktree, reset to main first, and never touches the main checkout. Masters go to the shared `MEDIA` folder above, named `tb2_<chapter>_*` so no two tickets write the same file.
- Each commits on its own branch only new files: its clip scripts (`tests/clips/tb2_<chapter>_*.gd`) and its chapters as a draft in main.txt's format, `tests/media/trailer/drafts/<chapter>.txt`, with each alternative as its own chapter block. The planner brings the branches onto main.
- 174 puts the drafts together into main.txt and makes the trailer's artifact.

## Done when
- Every child ticket is done.

## Pointers
- Since 415 (2026-12-30) the boss throws nothing on any level: shot 8g in `tests/media/trailer/drafts/ch8-end.txt` still uses the deleted `tb2_ch8_rage` clip, and some draft notes still describe throws.
- `plan/021-trailer-changes.md` (the old trailer's group, its artifact https://claude.ai/artifact/1eXvkQmFYZdo4foW8NYmEf).
- `tests/media/trailer/main.txt`, `tests/media/trailers.sh`, `tests/clips.gd`, `tests/clips/`, `tests/media/beats/`, `docs/business/media/README.md`.
- `docs/design.md` (the game now), `docs/art.md`, `docs/audio.md` (the music and its stems).

## Feedback

## Notes
