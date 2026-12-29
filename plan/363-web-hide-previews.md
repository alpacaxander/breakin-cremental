---
id: 363
title: The upgrade web shows no previews
status: done
kind: build
blocked_by: []
---

## Original ask
> Upgrade tree currently has purchasable (whether you can afford them or not) upgrades and their connected nodes visible. The connected, non purchasable nodes should not be visible.

## Intent
The upgrade screen shows only nodes you can buy (afford them or not) and nodes you own. A node linked to one you could buy, but not buyable itself, is hidden with its lines, until it becomes buyable.

## Done when
- In play, the web shows the owned and the available nodes and nothing else; a node appears when it becomes available.
- Nothing is previewed behind a key node either *(assumed: those are connected, non-purchasable nodes too)*.
- The Admin panel's Show all still shows every node.
- `tests/run.sh test` and `boot` pass, and `tests/run.sh shots hub` is re-run and looked at.
- The docs say so: `docs/art.md` ("What shows"), `docs/design/upgrades.md` and anything else that describes previews.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Only purchasable nodes (afford them or not) and owned ones are visible (the owner).

## Your call
- What becomes of the preview look and its code (removed, or left only for Show all), and of anything else built on previews (hints, sounds).
- Key nodes before the first key is paid: they stay hidden as today unless the ask reads otherwise to you; record it.

## Pointers
- `src/hub/web.gd` (`PREVIEW`, `PEEK`, `_behind`, the state rule), `src/hub/upgrade_node.gd`, `src/hub/hub.gd`; `tests/cases/hub.gd`, `tests/cases/hints_hub.gd`, `tests/shots/hub.gd`.
- `docs/art.md` "Upgrade screen" ("What shows"), `docs/design/upgrades.md` ("Rules"), `docs/devtools.md` (Show all).

## Feedback

## Notes
- `HubWeb.state` now gives OWNED, AVAILABLE or LOCKED; the preview rule, `PEEK` and `_behind`/`_read_behind` are gone, so nothing shows past an on-offer node or behind a key node. Tests (hub, loop) now expect those nodes LOCKED; the `card_preview` shot is dropped. Docs: art.md "What shows" and the state table, upgrades.md "Rules", architecture.md's hub line.
- `tests/run.sh test` and `boot` pass; `shots hub` re-run, `mid_flat` and `card_key` looked at: only owned and dashed on-offer nodes, nothing behind Chain Lightning's key node.

### For review
- The PREVIEW state and its look are kept only for the Admin panel's Show all (locked nodes show dimmed, selectable, can't-afford on click), and hub.gd's preview click test now runs under Show all. Other options: drop PREVIEW entirely and have Show all show locked nodes as AVAILABLE (would read as buyable), or as LOCKED-but-visible with a new look. Kept because it was the smallest change and Show all still needs a "not for sale" look.
- Key nodes stay hidden until the first key is paid, as before; once keys are paid a key node shows only when on offer, like any other node. Nothing in the ask asked to reveal them earlier.
- No hint or sound was built on previews: O9's pulse goes to key nodes on offer, unchanged; the can't-afford cue on a preview now only plays under Show all.
