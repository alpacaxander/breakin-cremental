---
id: 427
title: "Animation ideas that move a brick's picture: column wave, row cascade, stepped slide, wind-up, shiver, overshoot, elastic shove, idle bob, hit recoil"
status: done
kind: build
parent: 425
blocked_by: [426]
---

## Original ask
> For the movement animations per level, I want to see each preset in engine before making a decision. Include this in the plan

## Intent
069's nine ideas that offset where a brick's picture is drawn, each a toggle in 426's picker. Each one works on every level's own motion, as 381-2 has it.

## Done when
- These nine ideas are in the picker and show on every level as on 381-2:
  - column wave
  - row cascade
  - stepped slide
  - wind-up
  - shiver
  - overshoot
  - elastic shove
  - idle bob
  - hit recoil
- They change only the picture, never where the rules have a brick.
- No idea draws a brick far from its place. On 381-2, stepped slide, column wave and row cascade threw Invaders' squadrons up to 1,900 units out of place (406's notes); in the game they don't.
- The presets that use them (Ripple, Clockwork and the levels' own) look as their notes describe.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/art.md` lists them as toggles, off by default.

## Decided
- 425's.

## Your call
- 425's.

## Pointers
- 425's.
- `plan/406-animation-preset-invaders-2.md` (Notes: the Invaders fault).

## Feedback

## Notes
- Built: the nine ideas in `src/level/fx/fx.gd` (`Fx.picture`, switches in `Fx.looks`, off by default, named in `src/debug/looks.gd`). `LevelArena` draws each brick in view at its picture and redraws the bricks every frame while one is on, and the flashes and squares on a brick follow its picture. The warning's share moved into `Fx.warning`, which the glow and the shiver both use. `docs/art.md` ("Moving level") lists the ideas. Checked in `tests/cases/fx.gd` (`_pictures`): with all nine on for 10 s of each level, a round watched beside one nobody watches plays the same, and no brick in view is drawn further than its own move plus the ideas' own reach (19 units). Seen in strips: Ripple and Clockwork on Columns, Clockwork on Invaders, Bulkhead, Snap and Freight. Every field stays in formation; Invaders stays within 45 units (a wall step), against 381-2's 1,900.
- Your call, picture vs. rules: the ideas only offset where a brick is drawn, so a ball meets the rules' face. They read each brick's last move as the rules made it (`Brick.slid`, `slid_at`, `slid_for`), not its motion frame to frame as 381-2 did. Nothing is extrapolated, so a picture is always on its own move's path and never past it (406's fault can't happen). The boss has none of the ideas: its hits, and the back wall riding on it, are its own.
- Your call, wave and cascade: a move starts late but lands on time with the rules (381-2 landed late too). I tried keeping each brick's past moves to lag the landing as well. It drew Locks' doors and Teeth's switches 300+ units out at 36 to 44 rows, and was too slow on level 10's ~13,800 bricks. As built, the landing beats need no change. The field's spread is scaled into half the level's slide, each brick starts no later than halfway into its own slide (an Invaders tick), and nothing lags on Scatter's or Jostle's creep. On a big fast move (a Locks door at 44 rows) the picture can trail by up to half that move for a moment.
- Your call, numbers: 381-2's throughout. Stepped slide: the hard frames fall at a third, two thirds and the end, so the brick lands with the beats (381-2's led by a third and landed early); the rules' face can be up to a third of a step ahead of the picture. Wind-up: a lean comes only from rest, before a move toward the paddle that the warning counts down to (or one the rules have begun that the picture waits on), and never lasts longer than the rest. So back-to-back moves (Invaders' ticks, a creep) barely lean. Moves the warning doesn't announce (Locks' doors, Teeth's switches, Invaders' sweeps) don't lean unless the wave or cascade holds them. Hence Bulkhead draws back only on the field's step, Invasion's and Living print's leans don't show, and Rough and tumble's elastic shove doesn't show, since a knocked Jostle crate moves on its own physics.
- Not checked by eye: the bob, shiver and recoil (a few pixels at most, less at the late levels' zoom), and the frame rate with every idea on at level 10 (picture() took about 3 µs a brick in the test before its switches were read once a frame; that put level 10 at some 30 ms a frame). The picker keeps 426's 360 × 340 window, which now scrolls to reach the nine switches.
