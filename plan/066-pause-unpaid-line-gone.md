---
id: 066
title: The pause panel has no "nothing paid" line
status: ready
kind: build
---

## Original ask
> Write a ticket to remove the 'retry or upgrades ends the round with nothing paid' hint and mark it ready.

## Intent
The pause panel shows PAUSED and its Resume, Retry and Upgrades buttons, and nothing under them: the line "Retry or Upgrades ends the round with nothing paid" goes. Retry and Upgrades still drop the round unpaid; only the line is removed.

## Done when
- Pausing a round shows no line under the buttons.
- The docs no longer describe the line or O11 as something on screen (`docs/art.md`, `docs/demo-release.md`).
- `tests/run.sh test` passes, with the O11 check removed rather than inverted *(assumed)*.

## Decided

## Your call
- Whether `docs/demo-release.md` drops O11 or keeps it as a removed item.

## Pointers
- `src/level/level.gd` — `UNPAID` and the `Unpaid` label in the pause panel.
- `tests/cases/hints_arena.gd` — the O11 check and the header comment naming it.
- `docs/art.md` — the pause panel paragraph.
- `docs/demo-release.md` — O11 and the pause panel bullet.

## Feedback

## Notes
