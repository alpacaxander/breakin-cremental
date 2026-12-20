---
id: 194
title: "Explosive bricks: more common, fragments landing further out, no die-out rule"
status: running
kind: build
blocked_by: [192]
---

## Original ask
> Add a ticket to rebalance explosion bricks. They should be more common; do roughly half the damage of a ball; and the fractures of the explosion brick should fly much further away from the blast so they only have a little overlap with the main blast.

Asked that a blast already does 50% of the hit's damage at the start, and that "the blasts die out" rule caps the chance and keeps fragments inside the blast:

> 1. Ignore this point then.
> 2. Remove this rule. The fragments should be further out. (b)

## Intent
Explosive bricks are rebalanced:
- **More common:** more painted bricks roll to be explosive.
- **Fragments further out:** the fragments a 2 × 2 or 4 × 4 explosive throws (the user's "fractures") land much further from the blast, so their own blasts overlap the main blast only a little.
- **No die-out rule:** the design rule that a blast reaches fewer than one other explosive brick on average is removed, with its check. Chains may run further, and a blast may now and then clear much of the field.

Blast damage stays as it is.

## Done when
- Explosive bricks are more common on every level than today's 2.25% (divided by the brick's area).
- A fragment's blast overlaps its thrower's blast only a little.
- "The blasts die out" is gone from `docs/design/bricks.md`, and its check from `tests/cases/contracts.gd`.
- `docs/design/bricks.md` ("Procs", "Explosive bricks") and `docs/design/upgrades.md` (Explosion, Cluster, Payload, the brick kinds' chances) give the new numbers.
- `tests/run.sh test` passes.

## Decided
- More common, and fragments much further out with a little overlap.
- The die-out rule and its check are removed.
- Blast damage is unchanged (50% of the hit, +25% an Explosion Damage copy).

## Your call
- The new chance, and whether it stays divided by the brick's area.
- The fragments' new distance (`Round.FRAGMENT_GO`) and what "a little overlap" measures to.

## Pointers
- `data/upgrades/explosion.tres` (`explosion_chance` 0.0225), `cluster.tres`, `payload.tres`.
- `src/sim/round.gd`: `FRAGMENT_GO`, the fragment throw near line 955.
- `docs/design/bricks.md`: "Explosive bricks" (Fragments), "The blasts die out".
- `tests/cases/contracts.gd`: the die-out check.

## Feedback

## Notes
