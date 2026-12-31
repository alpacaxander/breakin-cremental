---
id: 422
title: "The boss builds Invaders (level 8)"
status: done
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Invaders, level 8, built as its round 3 mockup (375). Once the next squadron fits in front of its moat, the boss launches it out of its face as a ghost. It then moves a pitch, up to 4 columns a beat, never into the moat.

## Done when
- The boss launches Invaders' squadrons as on 375's round 3 page, keeping the 4-column gap through each move. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Invaders at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Invaders.

## Pointers
- 414's, and what 415 built for every level.
- `plan/375-boss-builds-invaders.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/375-3-invaders-boss-builds.html`.
- `levels/invaders.tscn`, `levels/level_8.tscn`.

## Feedback

## Notes
- **Built:** `src/sim/laying/invaders.gd`, named by `levels/invaders.tscn`. `Board._invaders` still lays the whole level; the rule takes off the squadrons less than a pitch in front of its first launch and launches them one at a time, whole, as ghosts (per-body `Round.haunt`), each enlisted in step with the squadron two ahead. Round changes: `enlist` and `squads()` are public, `Squad.at` follows each squadron through its sweeps, steps and knockback, and the first cycle is set after `Laying.start` so a rule can set it. In `Board.move`, a ghost that sweeps still lands when its slide out of the boss ends. New `tests/cases/lays_invaders.gd`; the Invaders checks in `levels.gd` now read the layout off the board and test the march with laying turned off. middle (level 8 on its line to the tick at every density), lays_invaders, levels, `tests/run.sh test` and `boot` pass.
- **Your call, the start:** the boss starts out of view (column 158, 154, 154, 176, 157 at ranks 0 to 4). It launches its first squadron just in front of its moat at the first cycle, and each next one a pitch behind the last. Its first cycle begins at 1.0, 0.57, 0.77, 0.73, 0.3 s. Moves bound to the moat tie the boss to the squadrons, so only these two knobs move its middle time. I fitted them per rank by running the round (`KNOBS`, the mockup's BEAT0 table done again). Round 3's shifted squadrons are dropped: the field up front is today's, from column 44, and the first launch's place does the shift's work, leaving one gap wider by up to a pitch.
- **Your call, the rule:** it launches only today's squadrons; the mockup laid more. Once it has launched the last, it steps with the field as before 422, without the moat, which is how rank 3 (113.817 s, where the squadrons jam) is reachable at all. From the middle on it moves as today. The rule holds at every Arena Size and Long Field rank, but the schedule holds only at level 8's place untouched (`ponytail:` note on `KNOBS`). Tolerance: the fixture's half tick.
