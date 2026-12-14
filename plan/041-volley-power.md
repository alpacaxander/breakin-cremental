---
id: 041
title: "Volley, a multiball shot power"
status: running
kind: build
parent: 027
blocked_by: [040]
---

## Original ask
> - Some new powers might be: Multiply all balls on the arena by N, Gain a multiball shot.

> Multiball & volley sound good.

## Intent
A new power, Volley, with its own brick: fired from the queue, it shoots a multiball volley from the paddle. The Arena upgrade Multiball keeps its name. Volley is a coin node in level 2's price band.

## Done when
- A Volley Brick drops a Volley power; firing it launches several balls from the paddle.
- A Volley upgrade unlocks it from a coin node in level 2's band.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- The name is Volley; Multiball keeps its name. It's a coin node in level 2's band.

## Your call
- How many balls, their spread, and any extension upgrade.
- Its glyph and where it hangs in the web.

## Pointers
- `data/upgrades/multiball.tres` — the existing opening volley to reuse
- `src/kinds/` — the power kinds from ticket 039
- `docs/design/redesign.md` — "Powers"

## Feedback

## Notes
