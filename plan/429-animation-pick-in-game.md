---
id: 429
title: Pick each level's brick animations, in the game
status: done
kind: explore
parent: 425
blocked_by: [415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 426, 427, 428, 430]
---

## Original ask
> 3. I cannot decide on the animations based on the mockup and need to see all of the presets for each level in engine.
> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

## Intent
With the levels built and every toggle in the game, set the owner up to see each level's presets while playing it, and to pick one look for each level.

## Done when
- Every preset runs on every level in the game with no errors, checked headless.
- Notes give the owner:
  - how to open each level and switch its presets;
  - each level's three presets, one line each, with their tickets' open questions (384 to 413);
  - anything that looks wrong in the game but not on the mockup.
- Status is needs-input: the owner picks.

## Decided
- 425's.

## Your call
- 425's.
- Whether a short clip of a level under each preset would help the owner compare. If it would, render the clips with `tests/run.sh clip`.

## Pointers
- 425's, and what 426 to 428 built.

## Feedback
> Columns: Drill
> March: left, right
> Checkerboard: Built at the back
> Scatter: Ripple
> Stairs: Escalator
> Jostle: Ripple
> Teeth: Snap
> Invaders: Plain sight
> Locks: Bulkhead
> Blocks: Freight
>
> Keep the looks debug menu But implement these as the default / set movement

The owner picked in the game with the F1 picker; closed as done, with the picks built by 436.

## Notes
