---
id: 049
title: Mockup of the upgrade web with icons only, hover details and a Play button
status: running
kind: explore
parent: 046
---

## Original ask
> Also, Set up another mockup for the upgrade web to just include icons on the web, no text / cost. Also with a new hover detail instead of the panel on the right for detail. Also a simple play button which pops up the level selecter instead of that section on the right panel.

## Intent
A cleaner upgrade screen: the web's nodes show only their icons, with no name or price; a node's details appear on hover instead of in the right-hand panel; and a simple Play button opens the level selector as a pop-up, instead of the level section in that panel. With both jobs gone the right-hand panel goes, and the web can use the room *(assumed)*.

## Done when
- A round in the mockups artifact shows the upgrade screen at 1280 × 720 with icon-only nodes, a hover detail on a node, the Play button, and the level selector popped up from it.
- Node states (locked, buyable, owned, can't afford) still read without text.
- Notes say what each variant does and the questions for the user.

## Decided
- Nodes show icons only: no name, no cost.
- Details show on hover, not in the right-hand panel.
- A simple Play button pops up the level selector, replacing the panel's level section.

## Your call
- The hover detail's look, place and contents (today's panel shows name, effect, copies, price, undo), and how it works without a mouse (touch, keyboard) *(assumed to matter for the Web build)*.
- Where Play sits, and the pop-up's layout.
- How buying and undo work once the panel is gone (click to buy, right click to undo already exist).
- Whether to use today's web or the redesign's categories (Arena, Bricks, Powers; ticket 043).

## Pointers
- `docs/art.md` — "Upgrade screen" and "UI pieces".
- `docs/design/upgrades.md` — the web, node states, keys, previews and undo.
- `docs/design/redesign.md` — the categories and upgrades after the redesign.
- `src/hub/web.gd`, `src/hub/upgrade_node.gd`, `src/hub/detail_panel.gd`, `src/hub/level_panel.gd` — today's screen.
- The "Upgrade map with keys" mockup, https://claude.ai/artifact/XetVZauZWvffj7YuEMVCef, linked from art.md.
