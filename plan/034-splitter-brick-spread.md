---
id: 034
title: "The Splitter becomes a special brick, with Spread"
status: done
kind: build
parent: 027
blocked_by: [033]
---

## Original ask
> Splitter design sounds good but the splitter spread should be a low chance to spread (~10% per upgrade). Charged ball would use its charge on this splitter brick.

> 11. No cap but the percent chance is low enough that it will statistically end.

## Intent
The Splitter is a special brick placed by the level generation, not by the player. It splits the ball when hit, pays like a level brick, and a charged ball spends its charge on it. Splitter Respawn becomes Splitter Spread: when a Splitter breaks, about 10% chance per copy to turn a neighbour into a Splitter, with no cap.

## Done when
- Splitters appear as special bricks per their upgrade and split the ball as before.
- They pay like level bricks, and a charged ball spends its charge on one.
- Splitter Respawn is gone and Splitter Spread works at about 10% per copy, with no cap.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Spread is about 10% per copy, uncapped; charged balls spend their charge on Splitters.

## Your call
- What a Splitter does when broken with no ball (see redesign.md "Open questions").
- Whether Spread can turn special bricks into Splitters.
- Whether the Splitter upgrade is a count or a chance.

## Pointers
- `src/kinds/splitter.gd`, `data/kinds/splitter.tres`
- `data/upgrades/splitter.tres`, `data/upgrades/splitter_respawn.tres`, `data/upgrades/splitter_health.tres`
- `docs/design/redesign.md` — "Special bricks"

## Feedback

## Notes
- The Splitter is now a BrickKind placed by its count (`splitter_count`, as 032's other counts), with HP 1 + Splitter Health (`Round.special_hp`); being a level brick, it pays, counts toward a clear and takes a charge. Splitter Respawn and `Round.rebuild` are gone; Splitter Spread (`splitter_spread.tres`) takes its three nodes and prices, and the kind's `spread` (0.1) is the chance per copy.
- No ball: a Splitter broken by a blast or Zap (after the chain delay) or a cannon shot lets one ball out of its cell along the hit; a dent from those splits nothing. A pierced Splitter sends the new ball back the bounced way.
- Spread turns one random plain level brick of the 8 cells around it, never a special, placed brick or the boss. The upgrade stays a count.
- Tests: the generic placed-brick checks now use a test-made `block` kind (`t.block()`, like `t.wall()`); fuzz_physics no longer expects a drop made by a fuse to move in its own step, and fx's pop-up check counts only what breaks paid (a 3 HP Splitter dented by a blast pays with no pop-up). test, boot and bot check pass.
