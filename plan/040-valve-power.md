---
id: 040
title: "The Valve becomes a power: a full-height wall on the loss line"
status: running
kind: build
parent: 027
blocked_by: [039]
---

## Original ask
> Valve power up can spawn a valve across the full height of the play area for some number of hits before disappearing.

> 15.
> - Column on the end of round line
> - Obviously sends the balls rightward.
> - Cooldown and size removed. Add new upgrades for duration and speed up on bounce.

> 3. yes.

## Intent
The Valve is a power with its own brick. Fired from the queue, it puts up a wall the full height of the arena on the loss line: balls pass through it going right and bounce off it going left, so no ball can be lost while it stands. Valve Cooldown and Valve Size are removed; Valve Duration makes it last longer and Valve Kick boosts a ball that bounces off it. The Valve and the Black Hole are level 3's key options at 2 keys each.

## Done when
- A Valve Brick drops a Valve power; firing it puts up the full-height wall on the loss line.
- Balls pass rightward and bounce leftward; no ball is lost while it stands; it ends after its duration or hits.
- Valve Cooldown and Valve Size are gone; Valve Duration and Valve Kick work.
- The Valve and the Black Hole are level 3's key options at 2 keys each.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- It stands on the loss line and sends balls rightward. It shields the paddle. Cooldown and Size go; Duration and Kick come in.

## Your call
- Whether it ends by time or by hits (the user said both "some number of hits" and "duration"), and its starting values.
- Its look, and what the Kick boost is worth.

## Pointers
- `src/kinds/valve.gd`, `data/kinds/valve.tres`
- `data/upgrades/valve.tres`, `data/upgrades/valve_cooldown.tres`, `data/upgrades/valve_size.tres`
- `docs/design/redesign.md` — "Powers", "Key options"

## Feedback

## Notes
