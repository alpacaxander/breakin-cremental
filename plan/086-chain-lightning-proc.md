---
id: 086
title: The Chain Lightning proc and Arcs
status: running
kind: build
parent: 078
blocked_by: [085]
---

## Original ask
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> 73: Round 1; wide; pixel; centre; flicker on; forked on; linger off; jump 0.15s; from brick hit; reach 90-200; jumps is an upgrade; storm could be an upgrade later.

## Intent
Chain Lightning: a hit has a chance to send an arc jumping from the brick hit to brick after brick, 0.15 s a jump, 90 to 200 units each. Arcs adds jumps. 072's numbers, and the look the user picked in 073's round 3.

## Done when
- Chain Lightning and Arcs work as `docs/` says, chain as the other procs do, and are on the web.
- It looks like 073's round 3 pick: round 1's intensity, wide kinks, pixel, centre ends, flickering and forked, no linger.
- The standing rules in 078 hold.

## Decided
- See 078 (Chain Lightning's look, from 073 round 3). The number of jumps is the Arcs upgrade. Storm is not built.

## Your call
- None beyond the docs and 073.

## Pointers
- `plan/073-proc-effects-mockup.md`: round 3's Feedback; `plan/mockups-ball/r/073-3-lightning-toggles.html`: the look, with its settings.
- `src/sim/round.gd` (`zap`, if 080 kept it), `src/level/fx/fx.gd`.

## Feedback

## Notes
