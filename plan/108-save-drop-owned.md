---
id: 108
title: The save drops its list of owned nodes; copies owned say it
status: done
kind: build
blocked_by: []
---

## Original ask
> Write a save cleanup ticket and mark it ready.

From 093's simplify pass (`380d891`), which skipped it: "dropping `Progress.owned`, since ranks now give it (two reviewers flagged it, but it changes the save format and about 16 files: worth a ticket)".

## Intent
Since 093 the web has one node per upgrade, so the copies owned (`Progress.ranks`) already say which nodes are owned. The save stops storing the separate `owned` list, and everything that reads it reads the ranks instead.

## Done when
- `Progress` has no `owned` list, and the save no longer writes one.
- An existing save that has `owned` still loads with the same copies and coins.
- Every reader (hub, web, summary, play log, hints, Admin panel, bot, tests) uses the ranks.
- `docs/design/overview.md` (save data) and `docs/architecture.md` say the new save contents.
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Your call
- What happens to the refund rule that today keys on owned nodes (`Progress._load`), as long as the save refund rule in the docs still holds.
- Whether `owned` survives as a function derived from the ranks, or its callers ask `rank()` directly.

## Pointers
- `src/autoload/progress.gd`: the save layout comment at its top, `owned`, `buy()`, `_load`.
- Readers found by `grep -rln "owned"`: `src/autoload/hints.gd`, `src/level/summary.gd`, `src/level/play_log.gd`, `src/debug/admin.gd`, `src/hub/web.gd`, `tests/balance.gd`, and the cases in `tests/cases/` (hub, state, loop, contracts, menu, level, play_level, play_hub_menu, hints_hub, hints_level). Not every match is `Progress.owned`.

## Feedback

## Notes
- `Progress.owned` is gone and the save writes no `owned`; an older file's list is ignored, so its copies and coins load unchanged (state.gd checks it). `buy` and `undo` lost their node argument; `HubWeb.owns` asks `Progress.rank`, `copies()` derives from the ranks in scene order, and a new `Progress.owned_count()` serves the summary and hint O3 (tests set ranks to 0, so `ranks.is_empty()` would lie).
- Refund rule: a renamed node keeps its copies (they are its upgrade's ranks); an upgrade with a file but no node in `web.tscn` is refunded every copy at today's prices, checked on every load. overview.md and architecture.md say so.
- `tests/run.sh test`, `boot` and `bot check` pass.
