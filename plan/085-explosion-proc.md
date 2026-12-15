---
id: 085
title: The Explosion proc, Explosion Size and Proc Damage
status: done
kind: build
parent: 078
blocked_by: [084]
---

## Original ask
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> 73: Explosion C

## Intent
The first proc: a hit has a chance to set off an explosion around the brick it hits. It sets up how every proc rolls, deals damage and chains, for the procs after it to follow. Explosion Size and Proc Damage come with it, with 072's numbers, and the look is 073's C (lighter than today's blast, in blue).

## Done when
- A hit rolls the Explosion's chance; an explosion damages the bricks in its reach, and a brick it breaks can set off the next step 0.15 s later, as `docs/` says.
- Explosion, Explosion Size and Proc Damage work with 072's numbers and are on the web.
- It looks like 073's Explosion C, growing with the combo's heat (heat A), and its shake shares the procs' cap.
- `docs/art.md`, `docs/design/bricks.md` ("How a cascade looks") and CLAUDE.md's "Open looks" no longer list the cascade at full heat (074) as open, and say what 078's "The cascade" decided.
- The standing rules in 078 hold.

## Decided
- See 078. Explosion look C.

## Your call
- The shape of the proc roll the later procs reuse.

## Pointers
- `plan/mockups-ball/r/073-1-procs.html`: Explosion C.
- `src/sim/round.gd` (`blast`, CHAINS), `src/level/fx/fx.gd` (the blast).

## Feedback

## Notes
- Built: the Explosion proc in `Round` (PROCS AND CHAINS), the Explosion (80 ×3.4, 5), Explosion Size (+64 reach, 30,000 ×5, 2) and Proc Damage (+25% of the 0.5 base, 2,000 ×4, 4) upgrades on the web, and 073's Explosion C in Fx (pool 12%, 14 squares dimming with distance, shake 0.25, no freeze or flash). `explosion_damage` is gone: `blast(cell, reach, damage)` takes the proc damage. `stats.cascade` is in place at 0 for 089, so the chain (CHAIN_DELAY queue, landed at step end, holding off BALL_LOST) is built and tested with it set by hand.
- Proc roll (my call): `Round._roll(cell, damage, share, now)`, one rng draw per proc with a chance above 0, in a fixed order; a ball's hit rolls at share 1 and goes off at once, a proc's hit at `stats.cascade` and queues `[clock + CHAIN_DELAY, Callable]`. Later procs add a branch there. Per bricks.md, any proc hit rolls under Cascade, not only a break (Frag will roll on the break).
- Shake cap (my call): procs alone stop at `Fx.PROC_SHAKE_TOP` 0.5 (2 px); crits and a lost ball still add past it. Explosions no longer freeze or flash, so the fx tests' freeze and flash checks now use a crit.
- Web (best guess until 093): Explosion hangs off Crit at (-4, 2) and runs left; Explosion Size below it, Proc Damage below Explosion3. Icons: the old blast glyph (plus, grow badges) and 077's spark for Proc Damage. The phase table (`src/debug/phases.gd`) holds none of them yet (096).
- Checked: `tests/run.sh test`, `boot` and `bot check` pass; `shots fx` shows the new blast (its shot now aims at a real brick).
