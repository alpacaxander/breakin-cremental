---
id: 093
title: The upgrade web and card for the ball build
status: done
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
- Built: one node per upgrade (36, `src/hub/web.tscn`), a tree of four arms off the seed, each a chain of groups in rising price with the categories mixed (right Damage, Return Lane, Chain Lightning; up Paddle Size, Explosion, Damage %, Multiball, Splitter; left Ball Speed, Spare Ball, Crit, Regen, Shield, Frag; down Combo, Boss Rush, Shove, Burn). Nodes fill from the bottom by copies owned; the card shows now → next (`HubCard.value`, `Upgrade.shows`), no copy count; a click buys the next copy, a double click one.
- Categories are now Damage, Speed, Procs, Survival. Colours (077 left them to me): Damage coral `f5555d` (dim `571c27`, 060 round 2's coral), Speed lemon, Procs blue, Survival green; palette.md, art.md, upgrades.md and architecture.md updated. CLAUDE.md's "Damage's open, 093" line is now stale.
- `Progress.owned` holds a node from its first copy; `Progress.copies()` and `HubWeb.own` use a name per copy (the play log, the Admin panel, `Phases`). An old save's per-copy node names are dropped and its copies kept on the one node; an upgrade whose node is not owned is refunded. `Phases.ADDS` was renamed to the new nodes and given what the new web needs on the way (Ball Speed, Explosion, Damage %); 095 still picks the real table.
- Tests: hub and hints use Frag's real 3-key node instead of making Multiball a key upgrade. `tests/run.sh test`, `boot` and `bot check` pass; hub shots checked (new `card_part`, `card_key`).
