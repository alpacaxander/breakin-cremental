---
id: 021
title: Trailer changes
status: cancelled
kind: group
---

## Original ask
> I want to set up this session as a /planner specifically for a few trailer changes.
>
> I want you to manage a sub agent running a loop on the runner skill.
> This looping runner should be instructed to trigger the update to the artifact with changes to the trailer / clips. It should also keep the top of the artifact up to date with a list of pending / completed changes related to the trailer.

## Intent
Each child ticket is one change the user directs to the main trailer: a cut, a chapter, the music thread, a caption or a clip it uses. The user judges the result in the trailer artifact (https://claude.ai/artifact/1eXvkQmFYZdo4foW8NYmEf), which the runner republishes after each change; the implementer only changes the trailer and commits.

How the trailer is made:
- `tests/media/trailer/main.txt` is the single source for the cut: chapters, cuts (master, in-point, beats, speed, caption) and the music thread. Its header documents the format.
- `tests/media/trailers.sh main` cuts it to `docs/business/media/video/trailer_main.mp4` and `.tsv`. Run it after any change and check it exits 0.
- A cut's master is `docs/business/media/raw/<name>.mp4`, recorded from `tests/clips/<name>.gd` with `tests/run.sh clip <name>`, or for the end card and a few beats, from the scripts in `tests/media/beats/`.

Standing rules from the user:
- "Consider if the cursor is necessary on screen before including it. If it is required make sure it looks natural and doesn't jump around the screen."
- "Whatever you are doing to launch the window is putting it on my screen which may cause unintended consequences and interrupt what I was doing." Record only with `tests/run.sh clip` (xvfb) and render only with `tests/run.sh render`; never run Godot with a display.
- Commits hold the recipes (main.txt, clip and beat scripts), never the videos: `raw/` and `video/` stay git-ignored.

## Done when
- Every child ticket is done.

## Decided

## Your call

## Pointers
- `tests/media/trailer/main.txt` — the cut
- `tests/media/trailers.sh` — cuts it (`main`)
- `tests/clips.gd` — the clip contract
- `tests/media/beats/` — b2b.sh, b4c.sh, ecc.sh
- `docs/business/media/README.md` — the media folders and how each master is remade

## Feedback
> Yes, cut those tickets.

Cancelled on 2026-12-15: written for the old design; the Boosters and Black Holes were cut in 080 to 082.

## Notes
