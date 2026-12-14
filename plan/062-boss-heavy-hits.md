---
id: 062
title: Boss hits shove it, and its kill is slow motion and an explosion
status: done
kind: build
parent: 027
blocked_by: [061]
---

## Original ask
> 'Make hits on it feel heavy.' I definitely need some kind of more heavy feedback.

> 58: Option A but I like the kill animation from C.

## Intent
Build mockup 058 round 1's variant A ("shove") for each hit on the boss, and variant C's kill. A hit knocks the boss back and squashes it before it springs back, the hole punches wider and its newly lost strip lights, chips fly and the screen shakes; near death it trembles. The kill is C's: a moment of slow motion as the boss swells and lights, then it explodes.

## Done when
- A ball hit on the boss shows A's shove, squash, hole punch and lit strip, chips and shake, and a boss near death trembles, as in the mockup.
- The killing hit plays C's kill: slow motion while the boss swells and lights, then an explosion.
- The new screenshots in `tests/run.sh shots` show a boss mid-shove and the kill.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Variant A's hits and variant C's kill, from `plan/mockups/r/058-1-boss-hits.html`.
- A has no HP readout outside the boss, so none is added.

## Your call
- Whether the kill replaces today's level-cleared rings or adds to them.
- How a stream of hits (Volley, Multiply) combines shoves and shakes so it doesn't blur.
- Sound: the mockup's Notes suggest a low thud per hit pitched up as HP falls, and a bass drop under the kill. Add them only if they fit `docs/audio.md`'s synthesis easily.
- Reduce flashing and reduced motion: follow what the existing effects do.
- Leave room after the kill for the keys' drop (ticket 063).

## Pointers
- `plan/mockups/r/058-1-boss-hits.html`: the mockup; `plan/058-boss-hit-feedback-mockup.md` Notes give A's and C's numbers.
- `src/level/fx/fx.gd`: today's hit, break and level-cleared effects.
- `src/level/arena.gd`: how the boss and its hole are drawn (050).
- `docs/art.md` "Effects", `docs/combo-effects.md`.
- `tests/shots/fx.gd`: the effects' shot list.

## Feedback

## Notes
- Built A's hit in `LevelArena._boss` from Fx's `boss_hit` clock (knock 8 units with the back wall riding it, squash, 3-unit swell flash, hole punch, lit lost strip, near-death tremble at 10% HP) and Fx's chips and shake; C's kill in Fx (`_kill`: 0.7 s at 0.2× pace as the frame swells and lights, then `_explode`). New `Round.boss_rect()` (back_wall uses it). Check in `tests/cases/fx.gd` `_boss`; shots `boss_shove`, `boss_near`, `boss_kill` in `tests/shots/fx.gd`.
- Your calls (also in redesign.md, 062): the kill replaces the clear's rings; a stream of hits restarts the shove from where it is and raises the shake to a floor instead of adding; sound reuses `booster_shot_blast` pitched 0.55→1.0 per hit and `explosion` at 0.6 under the kill (no new synthesis); reduce flashing keeps the flash and swell at brick brightness and drops the screen flash; the Summary waits `Fx.KILL_END` (1.4 s) after a kill, room 063 can extend.
- "Slow motion" slows Fx's effects only: the round has ended at the killing step, so balls stand still while chips and the swell play slowly. The sounds have not been heard. `tests/run.sh shots fx` logs a SCRIPT ERROR in `_hot_beside` (index 4 out of bounds on level 1's plain bricks), not touched here.
