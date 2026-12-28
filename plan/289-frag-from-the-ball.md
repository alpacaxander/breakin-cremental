---
id: 289
title: Frag thrown from the ball in a circle, with look D
status: done
kind: build
parent: 288
---

## Original ask
> Iterate on the new frag looks. The frag should shoot from the ball just after the ball bounces off of a brick. Allow some options for this timing.

> The shards on the frag should be evenly distributed in a circle, right now it looks like they all shoot in the same direction

> 225 Option D, 0.1s, any direction. Mark as done

## Intent
Frag's shards leave the ball 0.1 s after it bounces off a brick, spaced evenly round a full circle turned at random each volley, drawn with 225's look D (Barrage). Today they leave from the brick 0.15 s after the hit.

## Done when
- In play, a Frag charge spent on a brick hit throws its shards from wherever the ball is 0.1 s later, 360° ÷ the shard count apart, the circle's turn random each volley.
- The look is 225's D, Barrage, with what it carries from B and C (charge pips on the ball, corner marks riding with it, the muzzle ring, the shake), and its sounds as described under its panel.
- `docs/design/bricks.md` ("Procs"), `docs/art.md` and `docs/audio.md` describe the new throw and look; `tests/run.sh test` passes and `tests/run.sh shots fx` shows it.

## Decided
- From the ball, 0.1 s after the bounce, an even full circle at a random turn, look D (225 Feedback).
- Squares never circles, flat shapes, glow from bloom only, white for the ball and its trail alone, sky for the player's things (CLAUDE.md, "Rendering").

## Your call
- Frag's damage: the circle lands about a third fewer shards than today (225 Notes, round 3). The owner didn't answer whether to raise it; leave it for the balance pass (296) unless a test needs it.
- Whether the brick the ball bounced off can stop its own shards (the mockup: it can't, as today).
- How D's sounds are made in the synth, within `docs/audio.md`'s rules.

## Pointers
- `plan/225-frag-heavier-mockup.md` Notes; `plan/mockups-ball/r/225-3-frag-circle.html` (round 3, "Any turn", 0.1 s, look D) and `r/225-1-frag-heavier.html` (the looks described).
- `docs/design/bricks.md` "Procs"; `docs/art.md` "Effects".

## Feedback

## Notes
- Built: `Round._frag` throws from the ball `SHARD_WAIT` (0.1 s) after the spending hit, `frag_shards` evenly round a circle at a random turn (one rng draw a volley), and emits the new `frag_thrown(ball, pos)`; `SHARD_FAN`/`SHARD_TURN` and `_roll`'s unused `dir` are gone. Fx draws 225's D on a new layer at z 21 (over the balls): bolt + head, streak from each shard's kept way, its pool, the dim linger, the stuck bolt, ring, cross, edge flash, chips, the throw's muzzle ring + echo + pool, both shakes under the procs' cap, the charge pips and the corner marks (seen as a drop in `Ball.frag_charges`). Docs: bricks.md, overview.md, art.md, audio.md, architecture.md.
- Frag's damage: left alone for 296 (no test needed it). The brick the ball hit still never stops its shards (the mockup's rule). Pips: four corners, so a fifth Magazine charge shows only once one is spent (`ponytail:` in fx.gd).
- Sound: a new cue `frag_throw` (a falling 170 to 60 Hz sine over a short low-passed noise, 70 ms, 50 ms gap) on the throw, and `frag` remade as a heavier click with a low tail (a click, a thin falling square and a falling 240 to 90 Hz sine); neither has been heard.
- Checked: `tests/run.sh test` passes, `boot` passes, `shots fx` shows the windup, the throw round the ball and a landing (frag_x0_00 to 03). The shot strips are now 4 frames from 2 frames in, 4 apart.
