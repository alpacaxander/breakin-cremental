---
id: 217
title: Big blocks on the level generator
status: running
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 207 as a level pattern on the generator: built from rows, density and speed, moving as 207 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/207-big-blocks-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/207-big-blocks-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/207-big-blocks-mockup.md` leaves open.

## Pointers
- `plan/207-big-blocks-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/207-4-shove-sizes.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
