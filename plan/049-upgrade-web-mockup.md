---
id: 049
title: Mockup of the upgrade web with icons only, hover details and a Play button
status: done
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

## Feedback
> Iterate on upgrade option A · Card at the node, click buys. Claude has a habit of over explaining in ui. Remove the click to buy right click to undo hint. Remove the catagory name (ie bricks), available, 'you own 1. Each one raises the rest', and 'click to buy'. I am refering to these parts of the box so if there are other things that could be in these text places, remove those as well.

Round 2: variant A only.

> We can compact the upgrade web upgrade card a little more by putting the cost on the same row as the name.

Round 3: the round 2 card with the cost on the name's row.

> On the upgrade web choose a level modal, remove the 'key paid' section & the level name & the cleared info & the esc to close hint & the choose a level title.

Round 4: round 3 with the level selector as X, the modal, stripped of those.

> Remove the arrow and the level & name from the play button on both the upgrade page and the level select modal for the next mockup..

Round 5: round 4 with the Play button on the upgrade page and in the level dialog stripped of its arrow and its level number and name.

> How would you update the mockup to act on this?

(Claude: back button as the game's line arrow; drop variants B, C and Y, with their arrows and close; padlock and tick redrawn on the upgrade icons' 16-unit grid.)

> Make this mockup.

Round 6: round 5 with those three changes.

> Add a ticket to implement this mockup and mark it as ready

Closed: ticket 054 builds round 6.

## Notes
Round 1: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m049-1 (file `plan/mockups/r/049-1-upgrade-web-icons.html`). Every screen is live: hover, click, right click, drag, wheel, arrows, Enter, Backspace, Esc and Play all work.

What every variant shares (my calls):
- **No right-hand panel.** The web view takes the whole width below the top bar, 1232 × 608. Tiles are 72 × 72 on a 104 px pitch, down from 96 on 136, since a tile now holds only the icon (48 px, the owner's `upgrade-web-v2.html` glyphs, with new ones for Cannon, Black Hole, Valve, Knockback, Volley and Multiply). The view opens fitted to what shows, at zoom 0.5 to 1.
- **States without text** are today's: owned is a dim fill with a lit border that glows; can buy is a dashed lit border that pulses; can't afford is a dashed dim border that stays still; preview is a slate border with a grey icon. Key nodes add the outer frame, gold when enough keys are held. A legend at the bottom of the page shows them all; the game has no legend.
- **Web content:** today's web shape with the redesign's upgrades in place of removed ones, in three categories: Arena cyan, Bricks magenta, Powers lemon. It is a stand-in for what ticket 043 builds. Zap and Blast cost 1 key, Black Hole and Valve 2.
- **Buying and undo:** in A and B a click buys and a right click undoes, with no second step. The card or strip says what a click will do, or how many coins or keys are missing. A double click no longer has a job there. In C a click opens the card and a double click buys, as today.
- **Touch:** in A and B, the first tap on a node shows its detail and a second tap on the same node buys. **Keyboard:** the arrows move the selection, the detail follows it, Enter buys, Backspace undoes and Esc closes.
- **Play** is the primary button at the right end of the top bar, after the keys and coins, and names its level ("LEVEL 2 · PAIRS"). Key lines read "FIRST KILL PAYS 3 KEYS", since bosses now pay the keys.

Variants:
- **A, card at the node:** pointing at a node opens a 304 px card beside it (flipping left at the edge) with the category, state, name, effect, note, price and what a click does. It is the fastest for the mouse, but it covers the nodes to its right while it shows.
- **B, strip under the web:** the same detail in a 96 px strip along the bottom, with Buy and Undo buttons for touch and the keyboard. It never covers the web, but the web loses 104 px of height and your eye has to leave the node.
- **C, name tip, then a card on click:** hovering shows only the name. A click pins the full card with Buy or Undo and a close button. It is the same with mouse, touch and keyboard, but it is the slowest for the mouse.
- **X, level dialog:** all three levels as cards over the dimmed screen, with status, thumbnail and key line each. Back and Play are at the bottom.
- **Y, level drop-down:** today's level panel, with its ◄ ► stepper, dropped down under Play. Nothing is dimmed, and a click outside closes it.

Questions:
1. Which hover detail: A, B or C?
2. Which level selector: X or Y?
3. In A and B a single click buys straight away. Is that OK, or do you want a confirm step (C's click-then-Buy)?
4. Is Play right at the top right? The other spot is a large button floating in the web view's bottom-right corner.
5. Tiles shrank from 96 to 72 px now that they hold no text. Keep 72, or go back to 96?

Round 2: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m049-2 (file `plan/mockups/r/049-2-upgrade-web-card.html`). Variant A only, with these cuts:
- The top bar's "CLICK TO BUY · RIGHT CLICK TO UNDO" hint is gone.
- The card holds only the name, the effect and the price. The category, the state word, the note line ("YOU OWN 1 ...", "NONE OWNED YET", "COSTS 1 KEY, NO COINS", "BUY A NODE NEXT TO IT FIRST" and the rest) and the action line ("CLICK TO BUY", "RIGHT CLICK TO UNDO", "40 MORE NEEDED", "IN USE", "LOCKED") are all gone.
- My calls: the "PRICE" / "REFUND" label above the price went too, since the coin or key glyph says it. An owned node shows no price, only its name and effect, since there is nothing left to pay. The price is gold when you can afford it and grey when you can't. The card's coloured top edge still shows the category.
- Clicks, touch, keyboard and Play are unchanged from round 1. Play still opens X.

Questions:
1. Is the card right now, or should anything else go (the effect text, say) or come back?
2. Still open from round 1: X or Y for the level selector, Play at the top right or not, and 72 or 96 px tiles.

Round 3: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m049-3 (file `plan/mockups/r/049-3-upgrade-web-card.html`). Round 2's card with the price moved up to the right end of the name's row. That takes away the divider line and the price row, so the card is about 50 px shorter. Everything else is as round 2 has it.
- My calls: the name and the price share a baseline. A long name ("Knockback Distance") wraps onto a second line, and the price stays at the right of its first line. An owned node still shows no price.

Questions:
1. Is the card right now?
2. Still open from round 1: X or Y for the level selector, Play at the top right or not, and 72 or 96 px tiles.

Round 4: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m049-4 (file `plan/mockups/r/049-4-upgrade-web-levels.html`). Round 3 with dialog X stripped: no "CHOOSE A LEVEL" title, no "ESC TO CLOSE", no level number or name, no cleared line and no key line. Each card is just its level's picture. The page now shows X open as well, under the web. Everything else is round 3's.
- **Telling levels apart:** by the layout picture (Columns, Pairs and Checkerboard look nothing alike) and by order, left to right. The Play button in the dialog still says "PLAY LEVEL 2".
- **State:** locked is a dimmed picture with a slate padlock over it, and the card can't be picked. Cleared has a cyan tick badge on the card's top-right corner. Playable but not yet cleared has no mark. The level that's picked gets the cyan glow border, as before.
- My calls: the picture grew from 240 × 98 to 240 × 120 (2:1, the arena's shape), since it now does all the work. The dialog is centred top to bottom, now that it's shorter. Since locked cards can't be picked, the old "CLEAR LEVEL 2 FIRST" button never shows. The level names are still in the top bar's Play button ("LEVEL 2 · PAIRS"), which this round leaves alone.

Questions:
1. Is X right now? Should the tick or the padlock go, or should the top bar's Play label lose the level name too?
2. Still open from round 1: X or Y, Play at the top right or not, and 72 or 96 px tiles.

Round 5: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m049-5 (file `plan/mockups/r/049-5-upgrade-web-play.html`). Round 4 with both Play buttons cut to the one word PLAY: the top bar's loses its arrow and "LEVEL 2 · PAIRS", the level dialog's loses its arrow and "LEVEL 2". Everything else is round 4's.
- My calls: the top bar's button keeps its height and colour, with even padding now that the arrow is gone, so it is narrower.

Questions:
1. Is the Play button right now?
2. Still open from round 1: X or Y, Play at the top right or not, and 72 or 96 px tiles.

Round 6: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m049-6 (file `plan/mockups/r/049-6-upgrade-web-back.html`). Round 5 with the three changes:
- **Back arrow:** both back buttons (the top bar's icon button and the level dialog's BACK) draw `Shape.BACK` from `src/ui/glyph.gd`: its two polylines in a 16 × 16 box with a 2.5 stroke, at 16 px, the size `UiTheme.icon()` gives the 44 px icon button. My call: butt ends and mitred corners, which is how Godot's antialiased polyline draws them.
- **Only A and X:** the code for B, C and Y is gone, and with it the ◄ ► arrows, the close ×, the strip and the name tip. The intro says the page shows A with X, and the headings lose "click buys".
- **Padlock and tick** are on the upgrade icons' 16-unit grid, crisp rects only. My calls: the padlock is at 3 px a unit (48 px, the size the web draws its icons at, about round 5's 40 × 48), with a stepped shackle, a 12 × 7 body and a 2 × 3 keyhole. The tick is at 1.5 px a unit (24 px in the 32 px badge), built from 2 × 4 steps, with every edge on an even unit so it lands on whole pixels.

Questions:
1. Are the arrow, padlock and tick right now?
2. Still open from round 1: Play at the top right or not, and 72 or 96 px tiles.
