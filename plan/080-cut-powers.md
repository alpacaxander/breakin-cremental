---
id: 080
title: Cut the powers, the drops and the queue
status: ready
kind: build
parent: 078
blocked_by: [079]
---

## Original ask
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

## Intent
The 072 list drops the powers: their bricks, the drops the paddle catches, the queue and the click that fires it, and every upgrade that belongs to them. The click still launches the ball. Today's blast and Zap rules stay if a later proc can use them *(assumed: Explosion and Chain Lightning build on them)*.

## Done when
- No power brick, drop, queue or power upgrade is left in the game, the HUD, the hints, the cues, the Admin panel, the bot or the tests.
- The web holds no node for them and stays connected.
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- Whether `Round.blast` and `Round.zap` stay as they are or are trimmed now.

## Pointers
- `src/kinds/` (`power.gd`, `ability_kind.gd`, `zap.gd`, `blast.gd`, `valve.gd`, `valve_wall.gd`, `volley.gd`, `multiply.gd`), `data/kinds/`, `data/upgrades/`.
- `src/sim/round.gd` ("POWERS"), `src/sim/drop.gd`.
- `src/level/hud.gd`, `src/level/arena.gd`, `src/level/level.gd`, `src/autoload/hints.gd`, `src/autoload/sfx.gd`.
- `src/hub/web.tscn`, `src/debug/admin.gd`, `src/debug/phases.gd`, `tests/balance.gd`.

## Feedback

## Notes
