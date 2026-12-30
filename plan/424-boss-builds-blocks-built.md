---
id: 424
title: "The boss builds Blocks (level 10)"
status: running
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> Blocks has sections of the pattern so it should build one big, move, wait, one small, move, wait

## Intent
Blocks, level 10, built as its round 3 mockup (373). Each section is a space, then a block. While the boss stands, the 2 columns each shove opens come out of its face as ghosts, with that shove's own slide. Once a block is out, the boss moves one section with the field.

## Done when
- The boss lays Blocks as on 373's round 3 page, keeping the 4-column gap after every shove. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Blocks at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- The boss lays Blocks by its sections, big and small in turn (the owner). Round 3, which the owner approved, has it stand while it lays, then move.

## Your call
- 414's, for Blocks.

## Pointers
- 414's, and what 415 built for every level.
- `plan/373-boss-builds-blocks.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/373-3-blocks-boss-builds.html`.
- `levels/blocks.tscn`, `levels/level_10.tscn`.

## Feedback

## Notes
