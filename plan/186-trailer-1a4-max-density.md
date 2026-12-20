---
id: 186
title: "Trailer 1a.4: level 3 at max Brick Density, opening as the checkerboard comes on"
status: done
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
- **Done (9890587 on branch worktree-agent-a9e3acfca11748dde, cherry-picked to main):** new clip `tb2_ch1_l3d` (`tb2_ch1_l3` pinned at Brick Density 2; the save was already at 2), master 105.7 s, seed 7, one round clearing at 100.2 s, paying 863,628. `tb2_ch1_rung.gd` gained a `ranks` dict and logs the field's steps. Draft `ch1-2.txt`: 1a.4 and 1a2.5 are `tb2_ch1_l3d|6.3|6|1|`; new alternative 1a3 adds `tb2_ch1_l3d|14.2|4` for the +776,520 cash-out.
  - The field opens as one checkerboard, folds into stripes at 2.15 to 2.8 s, and ripples back into the checkerboard, back to front, at 6.6 to 7.3 s. The in-point 6.3 s starts 0.3 s before that; the combo climbs x37 to x50 over the cut.
- **Questions for 190's artifact:** 1a.4 shows no cash-out, where the old one had the +111,825 that 1a's title and chapter 3's spend build on: checkerboard only, or 1a3 with +776,520 (then the title and chapter 3's spend change)? If "move into the chessboard" meant the opening fold into stripes, the in-point is about 1.9 s. 1b.4 still uses the old `tb2_ch1_l3` Summary (217,613): switch to `tb2_ch1_l3d` at 101.6 s (863,628)?
