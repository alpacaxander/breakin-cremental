---
id: 099
title: Explosive bricks, and a damage upgrade for each proc
status: done
kind: build
parent: 078
blocked_by: [098]
---

## Original ask
> To add some variability to these designs I want to organize:
> - explosions into explosive brick spawn chance
> - chain lightning into a low proc chance but with some upgrades that make it more common the longer the ball hasn't touched the paddle ie static charge.
> - Burn to trigger while the combo is past a certain level
> - Frag:
>   a. Rework to fire frags a split second after hitting the brick that triggers the proc
>   b. Trigger once after hitting the paddle.
>   c. Upgrades for shards. Upgrades for number of triggers after hitting paddle (so if there are 3 triggers then the proc will happen with the next 3 bricks after hitting the paddle.
>
> All of these should have their own seperate damage upgrades.

> Defaults are good, write the tickets and mark them as ready.

## Intent
Explosion stops being a chance on a hit: explosive bricks appear on the field, and one that breaks blasts its neighbours. Proc Damage goes, and Explosion gets its own damage upgrade, the first of the four per-proc damage upgrades.

## Done when
- Explosive bricks appear and blast as `docs/` says; a blast that breaks another explosive brick sets it off too.
- Explosion's own damage upgrade works, and Proc Damage is gone (its file, its node, its tests).
- A test checks by arithmetic from the upgrade files, at Explosion and Explosion Size maxed, that a blast sets off fewer than one other explosive brick on average *(assumed: 074's math check, carried over from the cut Cascade)*.
- The standing rules in 078 hold.

## Decided
- See 078, "Proc triggers". The blast keeps 073's Explosion C look.

## Your call
- None beyond the docs.

## Pointers
- `src/sim/round.gd` (`blast`, `_roll`, `_proc_hit`), `data/upgrades/explosion.tres`, `data/upgrades/proc_damage.tres`.
- `src/sim/` where columns enter from the back.

## Feedback
> The explosive brick should be red. The explosion should be a square and grow by 2 grid squares per upgrade.

> I thought the standard brick was one grid square by four grid squares. It sounds like the documented square size is a mix up from an ealier version of the checkerboard pattern squares.

## Notes
- Explosive bricks: each level brick rolls `explosion_chance` as it is made (`Round._make`: painted ones at build, pattern copies just past the back wall; the same odds as rolling on entry, noted as a ponytail). One that breaks blasts at once from a ball's hit, 0.15 s later from a proc's; a blast that breaks one chains for the same damage. Proc Damage and the dead `cascade` stat are gone; Explosion Damage (4 × +25% on a 0.5 base, 500 ×4) takes ProcDamage's nodes; `lightning_damage` and `frag_damage` sit at 0.5 in balance.tres until 100 and 101 give them upgrades. Explosion is 3 copies, so Explosion4/5 left the web and Frag hangs off Explosion3. Proc Damage is refunded via `Progress.GONE`.
- Feedback, as built: the blast is a square centred on the brick, reaching 64 units (4 grid squares) from its centre on every side (4 columns each way, 1 brick row above and below, as before); each Explosion Size copy adds 32 units (2 grid squares) on every side. *Reading "2 grid squares" as per side, not total width: say if it meant total.* Docs now use grid squares (16 units); "one column a copy" is undone.
- Red: `Palette.EXPLOSIVE` = Endesga `c64524` (brick red, leans orange; lit it shows orange-red), apart from danger's pinker `ff0040`. A look the user has not seen in play; it shows in `tests/run.sh shots fx` (play_l3_maxed). The blast itself stays 073's Explosion C in blue.
- Blasts die out (contracts.gd, from the upgrade files): at 128 units the most other level bricks a blast covers is 19, 24 and 42 on levels 1 to 3, so 3 × 1% failed on Checkerboard (1.26); Explosion is now +0.75% a copy (2.25%: 0.43, 0.54, 0.95). upgrades.md and bricks.md updated.
- Explosion Damage's icon is the blast with a new small damage badge (`hit`); the unused `spark` glyph went. Checked: `tests/run.sh test`, `boot`, `bot check` pass.
