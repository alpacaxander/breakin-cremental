---
id: 036
title: "The Hourglass Brick becomes the Knockback Brick"
status: done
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
- Renamed the Hourglass family to Knockback everywhere outside docs (kind, three upgrades, stats, web nodes, cue and wav, icon, palette meaning `time` → `knockback`). `Round.knock_back()` queues a push and a pause, and they run at the step's end, after the fuses: every moving group goes back, `moved`, `level_cells`, fuses and seeds go with it, and `shifted` is emitted with -columns, so the arena, Fx and Sfx slide and thump it with no changes of their own. The combo-window hold (`Combo.held`) is gone. There's a new rules case, `_knockback`.
- Your calls (recorded as (036) in redesign.md): 1 s of freeze per copy. Pushes and pauses add up with no cap, and a pause counts from now if a step was already due. A ball or shot in the field's way back is carried with it, stopping short of the back wall. The brick keeps the green and the old cue; the icon is two chevrons pushing a bar.
- Old saves: the renamed upgrade ids and web nodes are dropped with no refund, as 034 did with Splitter Respawn (GONE has no entries for them).
- `test`, `boot` and `bot check` pass. Two caveats: play_level's "level 3's HUD sits where level 1's does" failed once and passed on both reruns (flaky, not from this change), and shots were not run.
