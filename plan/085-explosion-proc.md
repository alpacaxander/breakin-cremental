---
id: 085
title: The Explosion proc, Explosion Size and Proc Damage
status: running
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
