---
id: 111
title: Cut the Spare Ball upgrade
status: running
kind: build
blocked_by: [110]
---

## Original ask
> Add a ticket to remove spare balls upgrades mark as ready

## Intent
The Spare Ball upgrade is removed from the game: its upgrade, its node on the web and the rule it adds to how a round ends.

## Done when
- No Spare Ball upgrade, node, icon or rule is left in the code or the docs; losing the last ball ends the round with nothing waiting on the paddle.
- The web stays connected: every node still reachable from the seed, and nothing that hung off Spare Ball's node is stranded.
- A save that owns Spare Ball copies loads, and those copies are refunded by the save refund rule.
- The docs' upgrade counts, copy totals and coin totals are updated (`docs/design/upgrades.md`, and CLAUDE.md's summary where it counts upgrades).
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Your call
- How the web is reconnected where Spare Ball's node was, and whether level 1 needs something in its place (upgrades.md, "Mechanics by level", lists it as one of level 1's).
- What happens to the phase table, the bot's buyer and the onboarding hints that name it.

## Pointers
- `data/upgrades/spare_ball.tres`, `src/hub/web.tscn`, `src/ui/upgrade_icon.gd`, `src/sim/balance.gd`, `data/balance.tres`.
- `src/sim/round.gd` (the round's end with a Spare Ball left), `src/level/play_log.gd`, `src/debug/phases.gd`, `tests/balance.gd`.
- Tests that name it: `tests/cases/` hub, fuzz_physics, fuzz_logic, hints_hub, play_hub_menu, state, level, rules.
- Docs that name it: `docs/design.md`, `docs/design/overview.md`, `docs/design/physics.md`, `docs/design/upgrades.md` (lines 44, 67, 80, 125), `docs/art.md`, `docs/devtools.md`, `docs/architecture.md`, `CLAUDE.md`.
- `src/autoload/progress.gd`, `_load`: the refund for an upgrade with no node (108).

## Feedback

## Notes
