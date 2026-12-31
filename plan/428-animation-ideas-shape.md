---
id: 428
title: "Animation ideas that change a brick's shape: stretch and squash, smear, unfold in"
status: done
kind: build
parent: 425
blocked_by: [426]
---

## Original ask
> For the movement animations per level, I want to see each preset in engine before making a decision. Include this in the plan

## Intent
069's last three ideas, each a toggle in 426's picker:
- stretch and squash;
- smear;
- unfold in, which a brick does out of the back wall as it comes into view, and out of the boss's face as the boss lays it.

As on 381-2, a laid ghost that turns solid also sets off the arrival swell.

## Done when
- Stretch and squash, smear, and unfold in are in the picker and show on every level as on 381-2.
- On every level, unfold in plays both as a brick comes into view and as the boss lays one.
- A laid ghost turning solid sets off the arrival swell when that beat is on.
- The presets that use these ideas look as their notes describe: Springy, Rush, Built at the back, and the levels' own.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/art.md` lists them as toggles, off by default.

## Decided
- 425's.

## Your call
- 425's.

## Pointers
- 425's, and the ghosts and laying 415 to 424 built.

## Feedback

## Notes
- Built: `Fx.look` and `Fx.smear` (`src/level/fx/fx.gd`, 381-2's numbers as Fx's `STRETCH_`, `SQUASH`, `SMEAR_` and `UNFOLD_TIME`), which `LevelArena._draw_bricks` applies to every brick but the boss and a loose crate before it is cut; three switches in `Fx.looks` and the picker, off by default. Stretch and squash and the smear read each brick's slide off the rules (`Brick.slid`, `slid_at`, `slid_for`), so they follow each level's own motion in any direction; unfold in and the ghost's swell hook into 415's shared ghosts (`Brick.ghost`, `Round.haunt`) and the back wall, not one level's laying. The arrival swell is one function (`_arrive`) for a brick come into view and a ghost turned solid. Checked in `tests/cases/fx.gd` (`_brick_shapes`: Columns in detail, then all ten levels' own motion) and seen in screenshot strips on Columns (Built at the back, Rush and Springy, at the boss's first lay in view), Blocks (Battering ram) and Teeth (Chomp). `tests/run.sh test` and `boot` pass.
- Your call, picture vs. rules: only the picture changes; a ball meets `Brick.place`, as on 381-2. Unfold in draws nothing of a brick until its centre is past its face, then grows it out of the face itself over 0.25 s (381-2 drew it cut, shrank it to nothing as its centre passed and grew it from the brick's back). For that moment a ball can meet up to half a brick at the back wall that is not drawn.
- Your call, details: a slide counts on for a tick past its end, so the fields that never stand still (Scatter's and Jostle's creep, Invaders' squadrons) never flick to a squash between moves; the smear is full length from a slide's first frame (381-2 grew it from rest), so a creeping field trails steadily, and it is drawn over the bricks, as on 381-2.
- Today's look changes in one way, as the Intent asks: a laid ghost turning solid now swells (the arrival swell is on by default). docs/art.md's "Boss lays" says so.
