---
id: 088
title: Burn sets bricks alight while the combo is high
status: running
kind: build
parent: 078
blocked_by: [101]
---

## Original ask
> 73: ... Burn C

> - Burn to trigger while the combo is past a certain level
>
> All of these should have their own seperate damage upgrades.

> Defaults are good, write the tickets and mark them as ready.

## Intent
Burn: while the combo is past a threshold, a hit sets the brick burning, damage over time that spreads to its neighbours when it breaks. It gets its own damage upgrade, and an upgrade lowers the threshold. 073's look C (smoulder: the hole's edge glows orange and each tick spits sparks).

## Done when
- Burn works as `docs/` says and is on the web, with its threshold and damage upgrades.
- A burning brick looks like 073's Burn C.
- The standing rules in 078 hold.

## Decided
- See 078, "Proc triggers". Burn look C.

## Your call
- None beyond the docs.

## Pointers
- `plan/mockups-ball/r/073-1-procs.html`: Burn C.
- `src/sim/round.gd`, `src/level/fx/fx.gd`, `src/level/fx/fire.gd`.

## Feedback

## Notes
