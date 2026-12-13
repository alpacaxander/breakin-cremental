---
id: 027
title: Redesign to chain reactions
status: ready
kind: group
---

## Original ask
> There are a lot of changes that I would like small agents to implement and make desisions for themselves.

> #9 Balance. Do not run the full bot. The rebalance should be guesswork and fast.
>
> Start the runner and do all this work in main. Mark the trailer tickets as drafts for now.

## Intent
Build the redesign in `docs/design/redesign.md`, one small ticket at a time, each committed to main. That doc is the spec; where it disagrees with the other docs, the redesign wins. Each child ticket covers one slice of it.

Standing rules for every child:
- **Decide for yourself.** Open questions in your slice are yours: pick something sensible and easy to tune. Record each decision under a "Decided by implementers" section at the end of `docs/design/redesign.md`, as `- (0NN) decision`, and drop the matching entry from its "Open questions". The user reviews these decisions there.
- **Keep it green.** `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass after each ticket. Balance may be off between tickets; the game must not be broken. Delete or rewrite tests for removed mechanics instead of keeping them alive.
- **Never run the full bot** (`bot`, `bot campaign`, `bot batch`, `bot phases`); `bot check` only. The bot only needs to keep working, not to measure anything.
- **The trailer and store clips are paused** (tickets 021 to 026 are drafts). `tests/clips/` may break, and you need not fix them; delete a clip only if it stops `test` or `boot` passing. Shot lists in `tests/shots/` that show removed things may be trimmed.
- **Docs:** update `redesign.md` as above. The other docs are rewritten in the last ticket, so leave them alone unless a test reads them.
- Follow CLAUDE.md and `docs/architecture.md` (rules in `src/sim/`, kinds in `src/kinds/` and `data/kinds/`, upgrades in `data/upgrades/`), except where the redesign changes them.

## Done when
- Every child ticket is done.

## Decided
- All work lands on main.
- The balance pass is guesswork and fast, with no full bot run.

## Your call

## Pointers
- `docs/design/redesign.md` — the spec
- `docs/architecture.md` — code layout and tests

## Feedback

## Notes
