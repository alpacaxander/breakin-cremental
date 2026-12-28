---
id: 277
title: "Cannon mockup: a Bob toggle for every look"
status: done
kind: build
parent: 250
---

## Original ask
> Give me a version for the canon with plus bob. And have it bob up and down in the arena.

(Asked which look: "Make it a toggle for any of the looks".)

## Intent
A Bob toggle in 265's Cannon mockup that makes whichever look is chosen bob up and down the arena, in the spirit of 271's "Old: Bob", travelling up and down across the arena's height rather than rocking in place. *(assumed)*

## Done when
- A Bob toggle in the panel works with every look in the switch (the page's own and those from the look files), and the cannon moves up and down the arena while it is on.
- Its shots still leave from where the cannon is when it fires, along that row.
- Checked in headless Chrome with each look, Bob on and off, with no error.
- The page is committed with the ticket and published to the gallery alone (re-read the live version just before). Look files are not touched, unless one breaks with Bob on; say which in Notes.

## Decided
- Bob as a toggle for any of the looks; it bobs up and down in the arena (Original ask and answer).

## Your call
- The motion: its range (the whole height or part of it), speed, easing, whether it holds still to fire, and how it sits with "Old: Bob"'s own motion and the Slide and Roll looks' movement.
- UI text minimal: the toggle's name only.

## Pointers
- `plan/265-cannon-one-mockup.md` Notes: the page and its look format. `plan/mockups-ball/r/265-1-cannon-one.html`.
- `plan/271-old-cannon-moves.md` Notes and `plan/mockups-ball/r/265-1-old-moves.js`: Bob, Slide and Roll.

## Feedback
- Approved: asked for directly.

## Notes
A Bob button in the panel (`?bob=1` too) of 265's page: each set-up cannon, in any look, travels its row up and down the arena between the top and bottom rows' centres, a 6 s sine round trip (easing at the ends, about 235 units/s at the middle), starting from its own row. It holds still 0.12 s as it fires and eases back to speed over 0.3 s; shots leave from where it is, along that height. Off, it eases back to its row. The close-up strip doesn't bob. Gallery version `1798419402-d546`.
**My calls:** the page moves the cannon's row (`c.y`, its own row kept as `c.home` for the merge), so every look's own motion (Old: Bob's swell, Slide's rail, Roll's recoil, the drones' lean) rides on top. Old: Bob's swell phase came from `c.y` and buzzed while travelling: `265-1-old-moves.js` now reads `c.home` (one line), and went to the gallery with the page; it is committed here too, as it had never been.
Checked in headless Chrome: all 19 looks, Bob on and off, 30 s of play each from the 20 s still, no errors; every shot left within the cannon's box (Coil 32 off-centre at the field's edges, as without Bob); with Bob on each cannon covered the full height.
