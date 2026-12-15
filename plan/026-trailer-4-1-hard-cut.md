---
id: 026
title: "Trailer 4.1: a hard cut instead of the wipe"
status: cancelled
kind: build
parent: 021
---

## Original ask
> 4.1 remove the transition. Hard cut instead.

## Intent
Cut 4.1 of the main trailer (Before and after) no longer wipes from the fresh round to the fully upgraded one: it hard-cuts from one to the other.

## Done when
- In the recut trailer, 4.1 shows level 2 fresh, then hard-cuts to the same round with every upgrade, with no sweeping line or other transition.
- 4.1 still holds 16 beats.
- `tests/media/trailers.sh main` exits 0.

## Decided

## Your call
- Which beat the cut lands on *(assumed: on a beat, near the middle of the shot)*.
- What happens to the FRESH and EVERY UPGRADE labels, which now ride the wipe's line *(assumed: keep them, each over its own half)*.
- Whether to change b4c.sh or replace it; the master's name `tb_b4c_wipe` may change with it.

## Pointers
- `tests/media/beats/b4c.sh` — builds 4.1's master from fresh_l2 and maxed_l2
- `tests/media/trailer/main.txt` — chapter 4

## Feedback
> Yes, cut those tickets.

Cancelled on 2026-12-15: written for the old design; the Boosters and Black Holes were cut in 080 to 082.

## Notes
