---
id: 186
title: "Trailer 1a.4: level 3 at max Brick Density, opening as the checkerboard comes on"
status: running
kind: explore
parent: 169
---

## Original ask
> I want to see 1a.4 with max level density and at the start of the clip should be timed so the bricks move into the chessboard pattern right after starting.

## Intent
Cut 1a.4 (level 3, the hook's last rung, from `tb2_ch1_l3`) is re-shot with Brick Density at its maximum, so level 3's pattern is one continuous checkerboard. The cut's in-point is timed so the bricks move into the checkerboard pattern right after the cut starts.

## Done when
- A new 1a.4 master in the shared `raw/` (as `tb2_ch1_*`), recorded on main's game with Brick Density at rank 2, starting at 0 coins.
- A draft line for 1a.4, committed on this ticket's branch in `tests/media/trailer/drafts/ch1-2.txt`, with its in-point just before the bricks come on into the checkerboard; 190 puts it in the cut.
- Notes say what the cut shows, its in-point and beats, and any question it raises.

## Decided
- See 169. Every clip starts at 0 coins (174). Brick Density at its max (2 copies).
- Recording rules since the disk filled: every recording under `timeout` with a seconds cap, stop under 20 GB free, nothing left running.

## Your call
- The rest of the build, the seed, and how long the cut runs.

## Pointers
- `tests/clips/tb2_ch1_l3.gd` (and its base `tb2_ch1_rung.gd`), chapter 1a in `tests/media/trailer/main.txt`, `tests/media/trailer/drafts/ch1-2.txt`.
- docs/design/levels.md (Checkerboard's Brick Density: one checkerboard at rank 2; how the pairs come on).

## Feedback

## Notes
