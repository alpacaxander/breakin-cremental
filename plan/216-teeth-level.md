---
id: 216
title: Teeth on the level generator
status: running
kind: build
parent: 211
blocked_by: [212]
---

## Original ask
See 211.

## Intent
The pick of 206 as a level pattern on the generator: built from rows, density and speed, moving as 206 decided, so the bot can play it.

## Done when
- The pattern builds from rows, a density percentage and a speed, and moves as `plan/206-teeth-mockup.md`'s Decided section says.
- The bot can play it at any rows, density and speed (`tests/run.sh bot sample ...`), and `tests/run.sh test` passes.

## Decided
- Everything in `plan/206-teeth-mockup.md`'s Decided section.
- It is not added to the game's level list yet; the reorganization (211) decides where it goes *(assumed)*.

## Your call
- Its base rows, density and speed, its HP, tint and motif, and how the bot names it.
- Anything `plan/206-teeth-mockup.md` leaves open.

## Pointers
- `plan/206-teeth-mockup.md` (Decided, Feedback, Notes) and its latest round, `plan/mockups-ball/r/206-4-relay-grow.html`.
- See 211's Pointers.

## Feedback
- Approved: "Mark all as ready and make sure the runner is looping."

## Notes
