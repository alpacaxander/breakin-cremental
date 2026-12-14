---
id: 036
title: "The Hourglass Brick becomes the Knockback Brick"
status: running
kind: build
parent: 027
blocked_by: [035]
---

## Original ask
> Make knockback freeze pause the advance for some number of seconds after the knockback.

> 6. Sounds like you can come up with replacements.

## Intent
With no timer, the Hourglass family becomes Knockback: breaking a Knockback Brick pushes the whole field back 2 columns; Knockback Distance (was Hourglass Time) adds 1 column per copy; Knockback Freeze (was Hourglass Freeze) pauses the advance for some seconds after the push.

## Done when
- Knockback Bricks appear per their upgrade, and breaking one pushes the field back 2 columns.
- Knockback Distance adds a column per copy, and Knockback Freeze pauses the advance after the push.
- The Hourglass names and timer effects are gone.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Knockback Freeze pauses the advance for some seconds after the knockback.

## Your call
- Freeze seconds per copy (starting value 1 s), and how pushes and pauses stack.
- What happens to balls in the way when the field moves back.
- Its colour and glyph.

## Pointers
- `src/kinds/hourglass.gd`, `data/kinds/hourglass.tres`
- `data/upgrades/hourglass_brick.tres`, `data/upgrades/hourglass_time.tres`, `data/upgrades/hourglass_freeze.tres`
- `docs/design/redesign.md` — "Special bricks"

## Feedback

## Notes
