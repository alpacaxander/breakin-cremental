---
id: 313
title: CLAUDE.md caught up with 305 and 306
status: done
kind: build
parent: 288
blocked_by: [306]
---

## Original ask
> You can do 304 & 302 in paralell now. Handle merges as needed.

(302 ran alongside 305 and 306 and described them as in progress. 305 then changed the advance: steps no longer wait for a ball in their way, and CLAUDE.md's "a step waits for a ball in its way, at most 2 s" is out of date.)

## Intent
CLAUDE.md describes 305 (steady slides; Scatter and Jostle creep) and 306 (Big blocks) as built, not in progress, and nothing in it contradicts what they changed.

## Done when
- CLAUDE.md's lines on the advance, the levels' movement and Big blocks match `docs/design/levels.md` and the code after 306.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Only CLAUDE.md and this ticket change (302's Decided: CLAUDE.md stays a summary that points to the docs).

## Pointers
- `CLAUDE.md`; `plan/305-steady-slides.md` and `plan/306-big-blocks-fixed.md` Notes; `docs/design/levels.md`.

## Feedback

## Notes
- **What changed:** CLAUDE.md's Current state gains one sentence on 305 (every move slides; Scatter's and Jostle's fields creep) and 306 (Blocks' heavy shove, rank 0 at 47%); In progress drops 305 and 306 and says 304 is in round 3; the Arena line's "a body's step waits for a ball, at most 2 s" now says slides push the ball and only Locks' and Teeth's moves to their places wait. Checked against `docs/design/levels.md` (the advance, Scatter, Locks, Teeth, Jostle, Blocks) and the code (`Round.ADVANCE_WAIT` used only by `_snap`; `glide` 1 on Scatter and Jostle, 0.25 on Teeth; `heavy` on Blocks).

### For review
- Named 306's stale Blocks upgrade factor (299) in In progress, from 306's For review (other: leave it to 306's Notes only). Chosen so the next pass on 301's numbers sees it.
- Kept the slide detail to one clause each in two places, pointing nowhere new (other: a line of its own under Design constraints). Chosen as 302's Decided keeps CLAUDE.md a summary.
