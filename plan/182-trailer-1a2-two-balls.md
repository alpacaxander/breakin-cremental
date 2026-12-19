---
id: 182
title: "Trailer 1a.2: two fast balls between two columns"
status: done
kind: explore
parent: 169
blocked_by: [181]
---

## Original ask
> 1A.2: Two balls should be going fastish bouncing between two columns.

## Intent
Cut 1a.2 (level 1's +360 cash-out, from `tb2_ch1_l1`) is re-shot so that two balls, moving fairly fast, bounce between two columns of bricks.

## Done when
- A master for 1a.2 in the shared `raw/` (as `tb2_ch1_*`), starting at 0 coins, and a draft line for 1a.2 committed on this ticket's branch in `tests/media/trailer/drafts/ch1-2.txt`.
- Notes say what it shows, its in-point and beats, and any question it raises.

## Decided
- See 169. Every clip starts at 0 coins (174).

## Your call
- The save, level, seed and in-point; whether it still shows level 1's cash-out.

## Pointers
- `tests/clips/tb2_ch1_l1.gd`, `tests/media/trailer/drafts/ch1-2.txt`, chapter 1a in `tests/media/trailer/main.txt`.

## Feedback
> yes

## Notes
- Master: `docs/business/media/raw/tb2_ch1_two.mp4` (the main checkout's MEDIA), recorded from `tests/clips/tb2_ch1_two.gd`. The save is tb2_ch1_l1's (level 1 with every copy from its three phases, which gives Multiball's two balls and Combo) plus 6 Ball Speed copies (800 units/s, +60%; level 1's phases own none), 0 coins, seed 11. It plays one round, which clears, to its Summary. The clip prints a line when both balls rally between two walls at once (3 or more turns each within 1.5 s, away from the paddle). Seed 11 at 6 copies had the longest rally in a sweep of 10 seeds at 4 and 6 copies.
- What it shows: from 7.6 s to about 9.3 s the two balls sit side by side between two walls of the Columns pattern, bouncing back and forth and wearing the walls down (COMBO 25 pops up at 8.0 s). Then they come out, and that combo cashes out +925 at 12.1 s (925 punches in at the top).
- Draft (`tests/media/trailer/drafts/ch1-2.txt`): 1a.2 is now `tb2_ch1_two|7.6|4|1|`, the rally alone, 4 beats (1.46 s, ending at 9.06 s). It no longer shows level 1's cash-out. An alternative chapter, `1a2`, splits it in two: the rally (7.6 s, 4 beats), then the +925 cash-out (11.4 s, 3 beats). 1B's 1b.2 still uses tb2_ch1_l1.
- Questions: (1) Should 1a.2 be the rally alone, or `1a2`'s rally followed by the +925, so this rung still shows a cash-out? (+925 is below 1a.3's +2,961, so the climb still rises.) (2) Is 800 units/s fast enough, or do you want it faster (more Ball Speed copies and a new sweep)?
- Closed by the planner: its questions move to 180's update of the trailer artifact, beside its cuts (as 174's Feedback set up).
