---
id: 045
title: "The docs describe the redesigned game"
status: running
kind: build
parent: 027
blocked_by: [044, 050, 052, 054, 061, 062, 063, 064, 065]
---

## Original ask
> Write the design decisions from this talk into a doc.

> Start the runner and do all this work in main.

## Intent
Once the redesign is built, the docs describe the game as it now is. `docs/design/redesign.md`, including the implementers' decisions, is folded into the other docs, and CLAUDE.md's summary and rules match, including the hand-painted levels rule, which no longer holds *(assumed: redesign.md is then removed or reduced to a pointer)*.

## Done when
- `docs/design.md`, `docs/design/*.md`, `docs/architecture.md`, `docs/art.md` where affected, and CLAUDE.md describe the redesigned game, with no Setup, placeables, timer or Power Brick left as current.
- Every "Decided by implementers" entry is in the doc it belongs to.
- `tests/run.sh test` passes.

## Decided

## Your call
- Whether `placeables.md` is deleted or rewritten as a special-bricks doc, and what becomes of redesign.md.

## Pointers
- `docs/design/redesign.md`, `docs/design.md`, `docs/design/`, `docs/architecture.md`, `CLAUDE.md`

## Feedback

## Notes
