---
id: 238
title: Drag to change connections in the compass web's edit mode
status: running
kind: build
parent: 229
---

## Original ask
> Make the edit mode much easier to modify the connections. I would like some way to click and drag to modify connections between nodes.

(Said of round 6 of the compass web, `232-6-branches.html`.)

## Intent
In round 6's edit mode, let the user change which node a node hangs off (its parent) by clicking and dragging, rather than only by the Parent dropdown in the edit panel.

## Done when
- In edit mode on round 6, a node's parent can be changed with a click and drag, and the web redraws with the new connection; Undo undoes it and an export carries it, as other edits do.
- Dragging a node to another slot (and Drag subtree) still works, and still looks like a move, not a connection change.
- No cycle can be made (a node can't hang off itself or one of its descendants), and the root keeps no parent.
- Checked in headless Chrome: a connection changed by drag with each Damage, Health and Arena choice still draws with no error; the existing edit and export checks from 234 still pass.
- The page is updated in the gallery (re-read the live version just before; publish only the page, so the variation files and other rounds stay). No game code or doc changes.

## Decided
- Click and drag to change connections between nodes (Original ask).

## Your call
- The gesture: for example dragging from a node's line, a handle on the node, or a modifier key while dragging, and how it shows the connection being made. Keep it clearly apart from moving a node.
- Whether a connection may cross branches (the Parent dropdown allows it today).
- Whether to edit the round 6 page in place or add it as a new round; in place keeps the variation files working.
- Minimal UI text (no hint lines).

## Pointers
- `plan/mockups-ball/r/232-6-branches.html`: the edit code (`Editing:` comment, `pointerdown` handlers, `form()`, `commit()`, `desc()`).
- `plan/234-web-branch-switcher.md` Notes: how edits are kept per mix and exported, and how the gallery is published.

## Feedback
- Approved: asked for directly.

## Notes
