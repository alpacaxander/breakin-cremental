---
id: 038
title: "The Cannon becomes a brick that drops a cannon"
status: done
kind: build
parent: 027
blocked_by: [037]
---

## Original ask
> 13. I mean a small version of the cannon should fall until it is just behind the loss line then should turn into a cannon. The cannon should have a number of hits (hp) before dissapearing. Deployes on its own, does not need to be caught. Not a 'power' / snowball.

> 2. yes.

## Intent
A Cannon Brick, when broken, releases a small cannon that moves toward the paddle side until it sits just right of the loss line, then sets itself up there on its own. Each ball hit fires a piercing shot rightward along its row. It has HP (hits) and disappears when they run out. Cannon Pierce works as before, and Booster Shot makes a shot that passes through a Booster brick blast the bricks it hits.

## Done when
- Cannon Bricks appear per their upgrade; breaking one releases a small cannon that stops just right of the loss line and deploys.
- Each ball hit on it fires a piercing shot rightward along its row, and it disappears after its hits run out.
- Cannon Pierce and Booster Shot work.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- It fires rightward. It deploys on its own, isn't caught and isn't a power.

## Your call
- Since 036's simplify pass a knockback pushes placed items back like any field move (a `ponytail:` note in `src/sim/round.gd`; nothing stops them at the back wall). Decide whether this item moves with the field or stays put, and make it so.
- Found in 035's simplify pass: `Round._pass` (a ball or shot going through a Booster gate) does not set off a charged shot's blast the way `_pierce` does; Booster Shot needs this. Also `Ball.through` stores grid cells, which may go stale when the field steps while a ball is inside a gate: check it and fix it if it breaks.
- Its HP (starting value 5), size, and the falling cannon's speed.
- What happens if two cannons would deploy in the same place.

## Pointers
- `src/kinds/cannon.gd`, `data/kinds/cannon.tres`, `src/sim/shot.gd`, `src/sim/drop.gd`
- `data/upgrades/cannon.tres`, `data/upgrades/cannon_pierce.tres`, `data/upgrades/booster_shot.tres`
- `docs/design/redesign.md` — "Special bricks"

## Feedback

## Notes
- Built: a `cannon` brick kind (`src/kinds/cannon.gd`) calls `Round.drop_cannon`; the old placeable is now the `turret` kind (title "Cannon", 64 × 12, `hp` 5), which nothing places. The falling Cannon lives in `Round.falling`, moves left at `drop_speed` (250 units/s), is drawn at half size, and is set up 4 units (`CANNON_GAP`) right of the loss line on its row, firing right; hits left are in `Round.cannon_hp`. `fire_cannon` takes a hit and removes it at 0. Shots no longer fire a Cannon they touch.
- Field moves: it stays put (new `PlaceableKind.still`, which the hole uses too), so it never stops the advance or rides a knockback past the back wall. Two on one line: the second adds its hits to the standing one.
- `_pass`: a shot already charged blasts at each later gate it goes through (not at the one that charged it). `Ball.through` checked, no fix needed: a forward step waits while a ball overlaps the moving bricks and a step back shifts `through` for the balls it carries; any other stale cell is behind the ball on its line.
- `test`, `boot` and `bot check` pass. `play_level`'s "level 3's HUD and footer sit exactly where level 1's do" is flaky on HEAD before this change too (fails about half the runs). Nobody has seen the Cannon Brick or the falling Cannon in motion.
