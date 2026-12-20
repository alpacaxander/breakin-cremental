---
id: 194
title: "Explosive bricks: more common, about half a ball's damage, fragments landing further out"
status: draft
kind: build
blocked_by: [192]
---

## Original ask
> Add a ticket to rebalance explosion bricks. They should be more common; do roughly half the damage of a ball; and the fractures of the explosion brick should fly much further away from the blast so they only have a little overlap with the main blast.

## Intent
Explosive bricks are rebalanced in three ways:
- **More common:** more painted bricks roll to be explosive.
- **About half a ball's damage:** a blast does roughly half the damage of the ball's hit.
- **Fragments further out:** the fragments a 2 × 2 or 4 × 4 explosive throws (the user's "fractures") land much further from the blast, so their own blasts overlap the main blast only a little.

## Done when
- Explosive bricks are more common on every level than today's 2.25% (divided by the brick's area).
- A blast deals about half the damage of the ball's hit.
- A fragment's blast overlaps its thrower's blast only a little.
- `docs/design/bricks.md` ("Procs", "Explosive bricks", "The blasts die out") and `docs/design/upgrades.md` (Explosion, Explosion Damage, Cluster, Payload, the brick kinds' chances) give the new numbers.
- `tests/run.sh test` passes.

## Decided
- More common, roughly half a ball's damage, fragments much further out with a little overlap.

## Your call
- The new chance, and whether it stays divided by the brick's area.
- The fragments' new distance (`Round.FRAGMENT_GO`) and what "a little overlap" measures to.

## Pointers
- `data/upgrades/explosion.tres` (`explosion_chance` 0.0225), `explosion_damage.tres`, `cluster.tres`, `payload.tres`.
- `src/sim/round.gd`: `FRAGMENT_GO`, the fragment throw near line 955, the proc share.
- `docs/design/bricks.md`: "Procs" (proc damage: 50% of the hit plus 25% an Explosion Damage copy), "Explosive bricks" (Fragments), "The blasts die out".
- `tests/cases/contracts.gd`: the die-out check from the upgrade files.

## Feedback

## Notes
