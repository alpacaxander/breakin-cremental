---
id: 382
title: 069's movement animations on the boss-builds page
status: done
kind: explore
parent: 367
blocked_by: [381]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
The combined boss-builds page (381) can play each level with 069's movement animations: its toggles and presets, on that level's own motion and on the sections the boss lays.

## Done when
- On 381's page, each level has 069's animation toggles and its presets (round 3, `plan/mockups-ball/r/069-3-brick-animation-presets.html`), working on that level's movement, the boss's laying and its ghosts.
- A level's presets are read from files of their own, one a preset, so the 30 agents of 383 can each add one without editing the page; the ticket's Notes say where those files go and their format.

## Decided
- It goes on the combined page 381 makes (the owner chose one combined page).
- Presets one a file (the next step, 383, has 30 agents adding them at once).

## Your call
- How 069's effects are brought over (shared code or rebuilt), which of them fit a level whose motion differs from 069's field, and the preset file's format.

## Pointers
- 069: `plan/069-brick-movement-mockup.md` and its rounds 2 and 3, `plan/mockups-ball/r/069-2-brick-animations.html`, `r/069-3-brick-animation-presets.html`.
- 381: `plan/381-boss-builds-one-page.md` and the page it makes; the levels' tickets `plan/368-*.md` to `plan/377-*.md`.

## Feedback

> 3. I cannot decide on the animations based on the mockup and need to see all of the presets for each level in engine.

> For the movement animations per level, I want to see each preset in engine before making a decision. Include this in the plan

(Closed. In the game as 425's children, 426 to 429.)

## Notes
- Started on 2026-12-30 with 381 at needs-input, its page made: the owner's order was the boss-builds changes, then this, then the presets.
- The page: `plan/mockups-ball/r/381-2-boss-builds-animations.html`, in the gallery only: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m382-1 (the gallery now opens on it; 381-1 stays beside it). 381-1's level tabs and round switch (1, 2, 3, Today), and under them a Preset row (069 round 3's seven, then the level's own, edged in dim magenta) and a Toggles drawer at the right (the game's six beats and the twelve ideas, with None and All). A preset stays lit while the toggles match it, its note beside the buttons. The toggles are kept across levels and remembered in the browser. Checked in headless Chrome: every level's round 3 and Today with every idea on, Rush and Clockwork, no errors; on each level the landings, unfolds, arrivals, hits and breaks fire (none land on Scatter and Invaders, as their fields never stand still); each round 3 page still runs alone with no errors. Not seen by a person.
- Your call, how 069's effects come over: rebuilt once, as a module (`FX`) in the 381-2 page, handed into the framed round page (fetched, as 381-1 does for Today, with `window.FX` set before its script runs). Each round 3 page got a few hook lines (10 to 28 changed lines a page): an FX per canvas, `begin` in its draw, `r` on each brick's rect, `hit` on a hit or break, `draw` after the bricks. Without FX (alone, in 381-1, in the gallery) they play exactly as before. The module reads each brick's motion off where the page draws it, frame to frame (a move starts when a brick goes faster than 3 units a second and lands when it stops), so the same effects work on every level's own motion without knowing its rules, and the ideas change only the picture, as on 069. A new round copied from a round 3 page keeps the hooks; rounds 1 and 2 have none, so the animation bar dims on them.
- Your call, which fit:
  - The slide is not a toggle: every move slides (305), and these pages' pushes and ghosts depend on it. 069's presets are kept, less the slide.
  - Warning glow turns the page's own warning strip on and off (Columns, March, Checkerboard, Stairs, Locks, Blocks; Scatter, Jostle, Teeth and Invaders draw none). Break pop replaces the page's own break burst (Jostle's explosive bricks keep their red one), and the landing shake replaces Blocks' own. The pages' own ghost looks, lay glows, face flares and Scatter's flash as a ghost turns solid stay as designed.
  - Arrival swell: a brick that comes into view past the back wall (Today), or a laid ghost turning solid. Unfold in: a brick that comes into view, or one the boss lays, grows out of the back wall or the boss's face (its centre past the face, then 0.25 s).
  - Moves in any direction: overshoot, stretch, smear and the landing squares follow the move's own direction (Teeth's bites, Invaders' sweeps and Locks' doors are vertical), and the elastic shove is any move away from the paddle (Jostle's knocked crates).
  - Fields that never stand still (Scatter's and Jostle's creep, Invaders' squadrons, which move for the whole of every beat) never land, so landing shake, squares, overshoot, squash and the elastic shove don't show there; stretch and smear show all the time at their speed, as on 069's Creep.
  - Blocks uses 069's Heavy numbers (5 squares, shake 0.7, swell 10), without the open-face test for the squares; particles are capped at 700 a canvas. Jostle tracks each painted brick by its 16 × 64 cell, unturned, and the look is applied in its crate's turned frame.
  - Everything is drawn magenta (these pages' bricks are) and in game units, so at the late levels' zoom the effects are as much smaller as they would be in the game.
- **Preset files (for 383):** one file a preset, `plan/mockups-ball/r/382/<level>-<n>.json`, where `<level>` is the level's file name as in the page's `LEVELS` (`columns`, `march`, `checkerboard`, `scatter`, `stairs`, `jostle`, `teeth`, `invaders`, `locks`, `blocks`) and `<n>` is 1 to 9 (383's three agents on a level take 1, 2 and 3). In the gallery it is served at the same path under the artifact: `publish_files` with only that file, `as` = `r/382/<level>-<n>.json` (patch, the default; on a version conflict, read the version again and retry). The page reads them itself; nothing else is edited. The format, JSON:
  ```json
  {"name": "Short name", "on": ["warn", "hitFlash", "breakFx", "unfold"], "note": "One line: what it is and why it suits this level."}
  ```
  `on` lists the toggles turned on; every other toggle is off. The ids: the game's `warn`, `landShake`, `landSquares`, `arrive`, `hitFlash`, `breakFx`; the ideas `wave`, `rows`, `windup`, `overshoot`, `stretch`, `smear`, `stepped`, `shiver`, `bob`, `recoil`, `unfold`, `elastic`. An unknown id is ignored and a missing or broken file is skipped. The level's presets show after 069's seven, in `<n>` order.
- Questions:
  1. Do the effects read right on each level's own motion, and on the boss's laying (unfold out of its face, the swell as a ghost turns solid)? Anything that should behave differently on a level?
  2. Should a level's preset also be able to set the page's own switches (density, speed), or stay toggles only? (069 round 3's question 2.)
