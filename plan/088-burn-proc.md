---
id: 088
title: Burn sets bricks alight while the combo is high
status: done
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
- Built: `Round` sets a brick burning (`Brick.burn`, `_ignite`) on a ball's hit at `burn_threshold` (7, Kindling -2 a copy), 3 ticks 0.5 s apart at half Burn's share (`Cause.BURN`), and a burning brick that breaks spreads to its edge neighbours 0.15 s later (`_spread`); `_chain` now takes any delay, kept sorted. Burn, Kindling (2) and Burn Damage (3) are on the web off Multiball, right of the Combo group (Burn needs Combo); icons are 077's stepped flame with plus, fast and hit badges.
- Look: LevelArena draws 073 C's flickering orange hole edge (the slit on a whole brick, the boss too); Fx swells a ticking brick and spits 3 sparks, and sends 3 cinders arcing to each brick a spread lights. `Palette.BURN` is the heat's orange. New `fx` shots `burn_x0`, `burn_x0_calm`, `l3_burn_x12_crt`.
- My calls: the threshold reads the combo after the hit; ticks find their brick by the Brick, since the field moves while it burns; a spread lights only bricks in view (bricks.md now says so, as Chain Lightning's reach does). The rates fuzz turns Burn off with the other procs; hub's arrow check now expects Right from SpareBall to reach Burn, the nearest node that way. No hiss cue (094), no card value row (093). Checked: `test`, `boot`, `bot check` pass; the shots looked right in stills, not seen in motion.
