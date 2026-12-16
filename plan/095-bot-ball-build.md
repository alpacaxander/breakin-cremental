---
id: 095
title: The bot and the phase table play the ball build
status: running
kind: build
parent: 078
blocked_by: [093, 103]
---

## Original ask
> 72: ... Use this default but keep the mockup around somewhere for later iteration after I get to play with it.

## Intent
The balance bot and the phase table buy and play the new list, so its campaign and stage tables can measure the ball build against 072's model.

## Done when
- `tests/run.sh bot check` passes, and `tests/run.sh bot campaign skill=average rounds=400` runs to the end on the new list.
- The phase table (`src/debug/phases.gd`) holds three phases of the new list per level.
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- How the bot picks what to buy.

## Pointers
- `tests/balance.gd`, `src/debug/phases.gd`, `docs/design.md` ("How it is measured").

## Feedback

## Notes
