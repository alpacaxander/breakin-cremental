---
id: 003
title: Until the first purchase, a Summary that can afford a node offers only Upgrades
status: done
kind: build
---

## Original ask
> Next item is the player not really going to the upgrade screen like they should cause they are not familiar with the genre. On first completing a level maybe they should go straight to the upgrade screen. What do you think?

> This sounds good with the only button being to upgrades.

What "this" refers to, the planner's suggestion the user approved:
> Until the save has bought its first node, a Summary that can afford one offers only Upgrades, and the Upgrades screen already pulses the node to buy. Once the player has bought something, the redirect stops and the current Summary takes over.

## Intent
Players who don't know the genre keep pressing Retry or Next and never visit the upgrade screen, so they never learn the game's loop. The Summary already steers them there (Upgrades comes first while a node can be bought, and a hint line says to spend the coins), but they can ignore it. The fix is to leave them no other way on until they have bought a node: they still see the round's tally, and Upgrades is the only way out.

## Done when
- On a save that has bought no web node, a Summary shown when a node can be bought has only the Upgrades button: no Retry and no Next.
- Once the save owns a bought node, every Summary is as it is today.
- A Summary that can't afford a node is as it is today, even on a save with nothing bought.
- Back and Esc on that Summary still go to Upgrades.
- The demo's end screen still takes over the first way out of the Summary that wins the demo.
- `docs/design/overview.md` (the Summary row) describes the new rule, and a check in `tests/` fails if the rule breaks.

## Decided
- The only button on that Summary is Upgrades. It is not an automatic jump: the player reads the tally and then presses Upgrades.
- The trigger is the first round that can afford a node, not the first clear of a level. It stops once the save has bought a node.

## Your call
- What "bought a node" means for the check, for example whether a node the player undid still counts. Starting nodes and anything owned by default must not count *(assumed)*.
- Whether the Summary's hint line needs new text for this case.

## Pointers
- `src/level/summary.gd` — builds the Summary's buttons; `_can_buy()` and the Upgrades-first ordering are the rule to extend.
- `src/level/level.gd` — wires the Summary's buttons and `_ending()` (the end-screen takeover).
- `src/hub/web.gd` — `buyable` and the web's owned nodes.
- `src/autoload/progress.gd` — the save: owned nodes and ranks.
- `src/autoload/hints.gd` — the Summary hints that point at Upgrades, and the hub's `seed` hint that pulses the first node to buy.
- `docs/design/overview.md` — the Summary row of the phase table.
- `tests/cases/` — one case file per lane; put the check in the one that tests the Summary.

## Feedback

## Notes
- `src/level/summary.gd`: when `_can_buy()` and `Progress.owned` is empty, the buttons are only Upgrades; otherwise as before. Back and Esc, and the end screen's takeover through `_leave()`/`_ending()`, are untouched.
- "Bought a node" is `Progress.owned` not empty: nothing is owned by default (the seed is only on offer), and a node bought then undone no longer counts, since undo takes it out of `owned`.
- No new hint text: the existing Summary lines (keep_coins, lost, key) already say to spend the coins in Upgrades.
- Check in `tests/cases/hints_level.gd` (`_o1_o2_o10`): a fresh save that can afford a node gets only Upgrades (and Back); with a node owned it gets Upgrades then Retry. overview.md's Summary row states the rule. `play_level.gd`'s one-of-each save now owns PaddleSpeed, so its Summaries keep Retry and Next. Full `tests/run.sh test` passes.
