---
id: 005
title: A Summary that pays keys offers only Upgrades, and the hub highlights the key nodes
status: ready
kind: build
blocked_by: [003]
---

## Original ask
> Related to 'going straight to upgrades' is that after getting a key the player should go straight to upgrades as well for the same reason and highlight the key upgrades if it doesn't currently. Does that make sense?

## Intent
This extends ticket 003, for the same reason: players new to the genre don't go to the upgrade screen on their own. A level's first clear pays keys (1, 2 and 5 for levels 1 to 3), and keys can only be spent on key nodes in Upgrades. So the Summary that pays them should offer only Upgrades, as 003's Summary does before the first purchase, and the hub should then highlight the key nodes.

What exists today: the Summary's `key` hint ("Spend keys on a node marked KEY in Upgrades") and the hub's `keys` hint, which pulses the key nodes. Each shows once in a save's life, so only after the first key. Key nodes also have a gold frame while they can be bought.

## Done when
- The Summary of a level's first clear (the one that pays its keys) has only the Upgrades button: no Retry and no Next. This holds for every level's first clear, not only the first one in the save.
- On the hub visit that follows, the key nodes the player can buy are highlighted. This happens after each first clear, not only the first.
- On the Summary that wins the demo, the end screen still takes over its first way out, and Keep Playing still leads to Upgrades.
- Every other Summary is as it is today, or as ticket 003 left it.
- `docs/design/overview.md` (the Summary row) and the hint table in `src/autoload/hints.gd` describe the new rule, and a check in `tests/` fails if it breaks.

## Decided
- The Summary keeps the tally on screen and Upgrades is its only button, as in ticket 003. It is not an automatic jump.
- Use the same mechanism as ticket 003 for the Upgrades-only Summary, extended to this trigger.

## Your call
- How the key nodes are highlighted: reuse the `keys` hint's pulse and let it show again, or something else.
- Whether the highlight covers every key node, or only those the player has enough keys to buy.

## Pointers
- `src/level/summary.gd` — the Summary's buttons, and the Upgrades-only rule ticket 003 added.
- `src/level/level.gd` — `first_clear` in the Summary's context, and `_ending()` (the end-screen takeover).
- `src/autoload/hints.gd` — the `key` (Summary) and `keys` (hub pulse) hints, and how `times` limits a hint.
- `src/hub/hub.gd` — sets the hub's hint context, `keys` included.
- `src/hub/upgrade_node.gd` — key nodes (`keyed`) and their gold frame.
- `docs/design/overview.md` — the Summary row of the phase table.
- `plan/003-first-buy-summary-only-upgrades.md` — the ticket this extends; its Notes say what it built.

## Feedback

## Notes
