---
id: 086
title: The Chain Lightning proc and Arcs
status: done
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
- Built: Chain Lightning in `Round` (`_roll` queues an arc, `_arc` jumps: `Cause.ARC`, the `arced` signal, `ARC_REACH` 90–200, `stats.lightning_chance` and `stats.arc_jumps` 3), the Chain Lightning (1 key, then 1,000 ×3.2, 5) and Arcs (+2 jumps, 40,000 ×5, 2) upgrades, and 073 round 3's look in Fx (pixel bolts on a 2 unit grid, 3 runs with 16 unit bends, flicker every 0.035 s, 60% forks, 8 unit nodes, shake 0.12 under the procs' cap; unlit and steady with reduce flashing). The zap glyph came back for their icons.
- My calls: an arc's first jump is always a CHAIN_DELAY after the hit that set it off, by a ball or through Cascade; jumps reach only bricks on the grid (bricks.md now says "in view"), and the boss counts once, in reach if any of its cells is. Web (best guess until 093): Chain Lightning hangs off Explosion2 at (-6, 4) and runs down; Arcs off its third copy at (-4, 8). The keys hint now pulses ChainLightning.
- Tests: the rules case checks the jumps, reach, timing and damage; the fx case the bolt; the rates fuzz sets lightning to 0, since a chain lands at a step's end and the rate moves it. hub.gd and hints_hub.gd keep making Multiball a 2-key option (a 1-key option can't be short of level 1's key). `shots fx` has arc strips (arc_x0, arc_top, arc_x0_calm, l3_arc_x12_crt). The phase table holds none of it yet (095/096). `test`, `boot` and `bot check` pass.
