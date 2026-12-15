---
id: 022
title: "Trailer 1.1 and 1.2: the Booster stands vertical"
status: cancelled
kind: build
parent: 021
---

## Original ask
> 1.1 & 1.2: the booster should be vertical, not horizontal but otherwise the rest of the clip is fine and should remain the same

## Intent
In cuts 1.1 and 1.2 of the main trailer, the Booster is placed vertical instead of horizontal. Nothing else about either shot changes: what happens in it, what it shows and how long it holds stay as they are now.

## Done when
- In the recut trailer, the Booster in 1.1 and in 1.2 is vertical.
- 1.1 still shows a x2 combo cashing out 10 coins onto an empty counter, and 1.2 still shows the ball at the 2x cap rattling between two brick columns, each at the same length in beats as now.
- `tests/media/trailers.sh main` exits 0.

## Decided

## Your call
- Turning the Booster changes the ball's path, so the seeds and in-points that found these moments may no longer find them; rescan and update the clip knobs and main.txt's in-points as needed.
- Whether to change the Booster in the clips only or elsewhere. The Admin preset "Level 1.2" is game code shared with the phase table and the bot *(assumed: keep the game unchanged and override in the clips)*.

## Pointers
- `tests/clips/tb_b1b_tens.gd` — cut 1.1's master
- `tests/clips/tb_b1d_l1.gd` — cut 1.2's master
- `tests/clips/_kit.gd` — the clip kit
- `src/debug/phases.gd` — where the Admin presets live

## Feedback
> Yes, cut those tickets.

Cancelled on 2026-12-15: written for the old design; the Boosters and Black Holes were cut in 080 to 082.

## Notes
