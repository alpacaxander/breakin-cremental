---
id: 093
title: The upgrade web and card for the ball build
status: running
kind: build
parent: 078
blocked_by: [092, 102, 104, 077, 106]
cleanup: simplify
---

## Original ask
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

> 77:
> 1. Option B
> 2. Mix
> 3. Procks as blue
> 4. Remove the count of copies and total copies ie the '4/10'
> 5. I will need to do a rebalance pass later. Use best guess for now.

## Intent
With every upgrade built, lay out the web as the 072 list and 077's mockup (after the user's feedback on it) give it: the categories and their colours, the nodes and their connections, and the card showing a stat's current and next value.

## Done when
- The web holds every upgrade of the list, in its categories and colours, laid out as 077's Feedback settles, with key nodes for the mechanics `docs/` gates behind keys.
- The card shows the current and next value of what a node changes, and no count of copies ("4/10").
- The standing rules in 078 hold.

## Decided
- See 078 (The web): one node per upgrade holding its ranks, categories mixed, Procs blue, no count of copies on the card, prices and order a best guess.

## Your call
- None beyond 077.

## Pointers
- `plan/077-ball-build-web-mockup.md`: its Feedback; `plan/mockups-ball/r/077-1-upgrade-web.html`: option B, the card.
- `src/hub/web.tscn`, `src/hub/web.gd`, `src/hub/card.gd`, `src/hub/upgrade_node.gd`, `src/ui/upgrade_icon.gd`, `src/ui/palette.gd`.

## Feedback

## Notes
