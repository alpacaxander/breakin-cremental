---
id: 087
title: The Frag proc and Shards
status: done
kind: build
parent: 078
blocked_by: [086]
---

## Original ask
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> 73: ... Frag C

## Intent
Frag: a broken brick has a chance to throw needles that damage the first brick each meets. Shards adds needles. 072's numbers, 073's look C (blue needles with a tail, never mistaken for the ball).

## Done when
- Frag and Shards work as `docs/` says, roll and chain as the Explosion does, and are on the web.
- The needles look like 073's Frag C.
- The standing rules in 078 hold.

## Decided
- See 078. Frag look C.

## Your call
- None beyond the docs.

## Pointers
- `plan/mockups-ball/r/073-1-procs.html`: Frag C.
- `src/sim/round.gd`, `src/sim/collide.gd` (swept movement), `src/level/fx/fx.gd`.

## Feedback

## Notes
- Built: Frag in `Round` (`_roll` rolls it only when the hit broke its brick; `_frag` throws `int(stats.frag_shards)` shards fanned `SHARD_FAN` 30° about the hit's way, ±`SHARD_TURN` 8°; `_fly` sweeps each as a point at 450 u/s for up to 260 units, off the top and bottom walls, through balls and the paddle, gone at the back wall or open side; `Cause.SHARD`, `shard_hit`, `Round.shards`, `stats.frag_chance` and `frag_shards` 3), the Frag (3 keys, then 30,000 ×3, 3) and Shards (+2, 100,000, 1) upgrades, and 073's Frag C in Fx (needles 9 × 2 lit blue with two tail needles, blue squares back the way it came where one lands, a held brick's swell of 4 over 0.12 s; no shake).
- My calls: `_roll` now takes the hit's direction (a blast's away from its centre, an arc's along its jump, a shard's along its way); shards move before the balls each step, so one thrown in a step flies from the next; a brick the field moves onto a shard is the first it meets; the boss counts as a brick a shard meets. The tail sits straight behind the needle where 073 drew it from 2 and 3 frames back (15 and 22.5 units, 9 and 6 long, at 45% and 25%); art.md said 6 and 3 long and is fixed to the mockup. Web (best guess until 093): Frag off Explosion4 at (-10, 4) running down, Shards off Frag3 at (-12, 8). Icons: 077's frag glyph with plus (Frag) and grow (Shards), as Chain Lightning and Arcs have. The keys hint now pulses Frag too.
- Tests: rules checks the fan, the hits, a held brick throwing nothing, a wall bounce at 1/120 and 1/4 s steps, and the reach; fx the landing; the rates fuzz sets frag to 0 with lightning. `shots fx` has frag strips (frag_x0, frag_top, frag_x0_calm, l3_frag_x12_crt), shards thrown left into the open. No sound yet (the cues ticket). `test`, `boot` and `bot check` pass.
