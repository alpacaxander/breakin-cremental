---
id: 111
title: Cut the Spare Ball upgrade
status: done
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
- Cut: `data/upgrades/spare_ball.tres`, its web node, the `loop` badge glyph, `Balance.spare_ball`, and Round's held-spare branch (`_spared`): losing the last ball now ends the round `BALL_LOST`. A save's copies are refunded through `Progress.GONE` at the shipped prices (40, 400, 4,000; state test added). Docs and CLAUDE.md now say 35 upgrades, 35 nodes, 111 copies, 4,516,997 coins.
- Web: Crit hangs off Ball Speed, and the rest of the left arm (Crit, Crit Damage, Regen, Recovery, Shield, Frag and its three) moved 3 cells right into the gap, so the web is 31 × 19 steps (art.md updated). Level 1 gets nothing in its place: it introduces Combo, Crit and Explosion, closer to the goal's few.
- Phase table: the three SpareBall copies dropped, nothing added. Bot buyer: nothing named it (only the `ranks` example and a comment in `tests/balance.gd`). Hints: none name it; the hints_hub/hub "near" lists just lose it. Tests that used it as a stand-in node now use Crit; the fuzz's Spare Ball bookkeeping is gone; `tests/clips/mechanic.gd`'s BASE loses it (clip not re-rendered).
- Checked: `test`, `boot` and `bot check` pass. Shots not re-run (`hub_click_node` now selects Crit).
