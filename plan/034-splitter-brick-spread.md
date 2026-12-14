---
id: 034
title: "The Splitter becomes a special brick, with Spread"
status: running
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
