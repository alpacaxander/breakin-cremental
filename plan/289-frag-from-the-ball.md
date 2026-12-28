---
id: 289
title: Frag thrown from the ball in a circle, with look D
status: running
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
