---
id: 054
title: The upgrade screen goes icon-only, with a card on hover and a Play button
status: done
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
Built as drawn: icon-only 72 px tiles on a 104 px pitch over the full-width view, the card at the node (name and price on one row, the effect under it), PLAY at the top right opening the level dialog (pictures only, padlock, tick, BACK and PLAY), both back buttons on `Shape.BACK`. `src/hub/detail_panel.*` became `card.*`, `level_panel.gd` became `level_dialog.gd` (built in code; its scene is gone).

My calls (each also in `docs/design/redesign.md`, "Decided by implementers", 054):
- **Card behaviour.** Shows while the pointer is on a node; after a key press on the web it follows the selection until the pointer moves on a node again. 12 px right of the node (past the key frame), flips left at the view's right edge, clamped 4 px inside the view. Takes no clicks.
- **Clicks.** A click buys, a right click undoes, each only if the pointer stays within 4 px (more is a pan, so a drag that ends on its node buys nothing). Enter/Space buys the selected node, Backspace/Delete undoes it. A click on an owned node does nothing (so a double click never buys twice or undoes); on a preview it plays can't afford. Nodes never take a mouse press (`button_mask = 0`) and are in `Sfx.QUIET`.
- **Touch:** a tap buys at once (Godot turns it into a click). Round 1's "first tap shows, second buys" waits for a touch build.
- **Level dialog:** click picks, double click plays, focus starts on PLAY, arrows and Tab stay inside, Esc/BACK/a click on the dim close it (not the second press of a double click on the top bar's PLAY). The picked level drives the hub's music; a newly unlocked level is picked.
- **Hints:** the undo line, O12's pan line and the "opens the ones next to it" line are gone (no control hints or explanations), with the PANNED moment; O3 pulses the seed, then PLAY. The Summary's key hint now reads "Spend keys on a framed node in Upgrades", since no node says KEY.
- **Unused bits removed:** `Shape.PLUS`, `Shape.MINUS`, `UiPrice.short`, the `NodeName` theme variation. Padlock and tick are `UpgradeIcon` glyphs (`&"lock"`, `&"tick"`).
- The top bar's keys and coins moved to the 37 px `Number` size to match the mockup and the play screen.

Note: planner commit 5601f7b ("plan: 060 round 2") swept up this ticket's staged renames (detail_panel → card, level_panel → level_dialog, level_panel.tscn removed), so 5601f7b to the 054 commit do not load.

Gaps: `docs/art.md` still describes the old screen (045 rewrites it). The shot harness's "mid" save shows −5 keys, because `own_first` owns key nodes without paying keys (it did before too). Tests rewritten for the new screen: hub, hints_hub, play_hub_menu, loop, play_level, audio; no check was loosened beyond what the screen no longer has.
