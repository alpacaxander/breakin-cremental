---
id: 044
title: "A fast, guessed balance pass"
status: running
kind: build
parent: 027
blocked_by: [043]
---

## Original ask
> #9 Balance. Do not run the full bot. The rebalance should be guesswork and fast.

## Intent
Set every number the redesign left open (advance speeds, starting distances, boss HP and lump sums, special counts and chances, and upgrade prices) by reasoning, not measurement, so a player can progress through the three levels. Fast and rough; the user will tune by hand.

## Done when
- Every level's speed, start, boss HP and lump sum, every special's count or chance, and every price are set to deliberate guesses, written in one table in redesign.md.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Guesswork and fast; no full bot run (`bot`, `bot campaign`, `bot batch`, `bot phases` are off limits).

## Your call
- How to guess (for example, a few single rounds with an Admin preset, or arithmetic from the old prices).

## Pointers
- `data/balance.tres`, `data/upgrades/`, `src/content/level_data.gd`
- `docs/design/upgrades.md` — the old prices and the old measured pay, as a starting point
- `docs/design/redesign.md`

## Feedback

## Notes
