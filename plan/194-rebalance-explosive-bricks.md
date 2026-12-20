---
id: 194
title: "Explosive bricks: more common, fragments landing further out, no die-out rule"
status: done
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
Built in 72b41c9.
- **Chance:** Explosion is 5% (was 2.25%), still divided by the explosive brick's area (1.25% a painted brick at 2 × 2, 0.31% at 4 × 4), so the field's share of red stays the same as Cluster and Payload grow them. With everything owned the brick kinds add up to 22%.
- **Fragments:** `Round.FRAGMENT_GO` is now (0.3, 0.7): a fragment lands past its thrower's blast by 0.3 to 0.7 of its own blast's reach, measured on the larger axis since blasts are squares (`Round.fragment_out`). "A little overlap" = 15 to 35% of the fragment's blast width inside its thrower's. At the base reach (64) a 2 × 2's fragments land 147 to 173 units out (were 36 to 64) and a 4 × 4's 294 to 346 (were 72 to 128). Explosion Size moves them out with the blasts. One thrown past the grid's edge lands on the edge, as before, and overlaps more there.
- **Die-out rule:** gone from bricks.md ("Nothing caps a chain" now says a chain may clear much of the field) and its check from contracts.gd. Blast damage untouched.
- **A side fix:** with the new chance the physics fuzz (seed 13) found a ball pinned inside a brick. A blast cascade broke several shove bricks in one step, and the 5-column push carried a ball that sat between a brick and the back wall: the ball stopped at the wall and the brick closed over it. `Round._push` now goes a column less, as many times as it must, while a carried ball would be pinned. physics.md ("Carried balls") says so, and rules.gd checks it.
- **Checked:** `tests/run.sh test` all ok. `bot sample level=3 ranks=max seeds=40`, before and after: explosion damage mean 2,149 → 7,500 (median 985 → 4,635). Coins (630k → 597k mean), distance, time and kills are within noise, so other sources gave up the kills it took. No shot list shows fragments, so nobody has seen the new spread on screen yet.
