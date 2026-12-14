---
id: 054
title: The upgrade screen goes icon-only, with a card on hover and a Play button
status: running
kind: build
parent: 027
blocked_by: [043, 056]
cleanup: simplify
---

## Original ask
> Also, Set up another mockup for the upgrade web to just include icons on the web, no text / cost. Also with a new hover detail instead of the panel on the right for detail. Also a simple play button which pops up the level selecter instead of that section on the right panel.

> Iterate on upgrade option A · Card at the node, click buys. Claude has a habit of over explaining in ui. Remove the click to buy right click to undo hint. Remove the catagory name (ie bricks), available, 'you own 1. Each one raises the rest', and 'click to buy'.

> We can compact the upgrade web upgrade card a little more by putting the cost on the same row as the name.

> On the upgrade web choose a level modal, remove the 'key paid' section & the level name & the cleared info & the esc to close hint & the choose a level title.

> Remove the arrow and the level & name from the play button on both the upgrade page and the level select modal for the next mockup..

> Add a ticket to implement this mockup and mark it as ready

## Intent
Build the upgrade screen of mockup 049, round 6. The web's nodes show only their icons; pointing at a node opens a small card beside it with the name and price on one row and the effect under it; the right-hand panel goes; a plain PLAY button opens a level dialog of pictures only.

## Done when
- The upgrade screen matches `plan/mockups/r/049-6-upgrade-web-back.html` (variants A and X), on the web 043 builds.
- Nodes show only their icons: no name or price; owned, can buy, can't afford and preview read from the tile itself; key nodes keep their frame.
- Pointing at a node (or selecting it with the keyboard) opens the card beside it: name and price on one row, the effect under it, nothing else. A click buys and a right click undoes, with no hint text for either.
- The right-hand detail and level panels are gone, and the web uses the width.
- PLAY, top right in the top bar, says just PLAY and opens the level dialog: one picture per level, a padlock on a locked level (not pickable), a tick on a cleared one, no mark on a playable one, no title, names, key line or hints; its BACK and PLAY buttons, PLAY with no arrow or level.
- Both back buttons use the line arrow (`Shape.BACK`).
- `tests/run.sh test`, `boot` and `bot check` pass; `tests/run.sh shots hub` shows the new screen.

## Decided
- Round 6 of mockup 049 as drawn, with the sizes in its Notes (72 px tiles on a 104 px pitch, the card's 304 px width, the padlock and tick on the upgrade icons' 16-unit grid).
- 72 px tiles and PLAY at the top right (the user: "72 is fine. Top right is fine.").
- On-screen text is kept to the essentials (the user: "Claude has a habit of over explaining in ui").
- The padlock and tick join the game's drawn symbols *(assumed, from Claude's symbol review the user acted on)*.

## Your call
- How the card behaves at the screen's edges and with touch and the keyboard (round 1's Notes have a proposal).
- What becomes of the undo hint, the hub's onboarding hints that pointed at the panels, and the "opens the ones next to it" hint.
- Whether the unused zoom symbols (`Shape.PLUS`, `Shape.MINUS` in `src/ui/glyph.gd`) go *(assumed: nothing uses them)*.

## Pointers
- `plan/049-upgrade-web-mockup.md` — Notes for rounds 1–6: sizes, states, what each round cut.
- `plan/mockups/r/049-6-upgrade-web-back.html` — the mockup.
- `src/hub/hub.gd`, `src/hub/web.gd`, `src/hub/upgrade_node.gd`, `src/hub/detail_panel.gd`, `src/hub/level_panel.gd` — today's screen.
- `src/ui/glyph.gd`, `src/ui/back_button.gd`, `src/ui/top_bar.gd`, `src/ui/upgrade_icon.gd` — symbols, the back button, the top bar, the pixel icons.
- `src/autoload/hints.gd` — the hub's hints.
- `docs/art.md` ("Upgrade screen", "UI pieces") — today's description; 045 updates it.

## Feedback

## Notes
