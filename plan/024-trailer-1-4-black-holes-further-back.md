---
id: 024
title: "Trailer 1.4: the two other Black Holes further back"
status: cancelled
kind: build
parent: 021
---

## Original ask
> 1.4: The two back black holes should be further back in the chesspattern. Maybe columns 5 & 6 instead of 1 & 2.

## Intent
In cut 1.4 of the main trailer, the two Black Holes that sit in the checkerboard's empty squares move further back in the pattern, perhaps to columns 5 and 6 instead of 1 and 2. The rest of the shot stays the same: the volley through the Booster onto the Cannon, into a Black Hole, and out multiplied from the two others.

## Done when
- In the recut trailer, those two Black Holes sit further back in the checkerboard than now.
- 1.4 still shows the balls going into a hole and coming out multiplied from the two moved ones, at the same length in beats.
- `tests/media/trailers.sh main` exits 0.

## Decided

## Your call
- Exactly which squares: "columns 5 & 6" counts the checkerboard's columns of empty squares from the paddle side *(assumed)*; pick the nearest squares that keep the shot working.
- Rescan the seed and in-point if the move changes when the balls come out.

## Pointers
- `tests/clips/tb_b1d_l3.gd` — cut 1.4's master (knobs h1x= ... for the holes)

## Feedback
> Yes, cut those tickets.

Cancelled on 2026-12-15: written for the old design; the Boosters and Black Holes were cut in 080 to 082.

## Notes
