---
id: 023
title: "Trailer 1.3: vertical Boosters, and the balls in the brick area"
status: cancelled
kind: build
parent: 021
---

## Original ask
> 1.3: Same as above the boosters should be vertical or almost vertical. Also, all the balls should be bouncing around on the right two thirds of the screen where the bricks are.

## Intent
In cut 1.3 of the main trailer, the Boosters are vertical or almost vertical, and every ball in the shot is bouncing around the right two thirds of the screen, where the bricks are.

## Done when
- In the recut trailer, both Boosters in 1.3 are vertical or nearly so.
- Throughout 1.3, all the balls are in the right two thirds of the frame.
- 1.3 holds the same number of beats as now.
- `tests/media/trailers.sh main` exits 0.

## Decided

## Your call
- How to get the balls into the brick area (Booster placement, seed, the charge's timing, the in-point), and whether the Blast at 3.70 s stays in the shot *(assumed: keep it if it still lands)*.

## Pointers
- `tests/clips/tb_b1d_l2.gd` — cut 1.3's master (Boosters at rot 90 and 45 now)
- `tests/clips/mechanic.gd` — what it extends

## Feedback
> Yes, cut those tickets.

Cancelled on 2026-12-15: written for the old design; the Boosters and Black Holes were cut in 080 to 082.

## Notes
