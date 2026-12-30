---
id: 399
title: Animation preset for Jostle (level 6), version 1, Readable
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Jostle (level 6) on the combined boss-builds page, from the **Readable** angle (383's Shared brief).

## Done when
- The preset is on Jostle's tab of the boss-builds page, as a file in 382's format, in the live gallery too, with its name and a line on why under Notes.

## Your call
- The preset itself.

## Pointers
- 383's Shared brief; 382's Notes; Jostle's boss-builds ticket, `plan/377-*.md`.

## Feedback

> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

(Closed. Every preset goes into the game to be picked there: 425 to 429.)

## Notes
- The preset: **Clear crates**, `plan/mockups-ball/r/382/jostle-1.json`, `on`: `arrive`, `hitFlash`, `breakFx`. In the gallery as `r/382/jostle-1.json` (version `1798664636-9dc8`); it shows on Jostle's tab after 069's seven.
- Why: a ghost crate swells as it turns solid, so you see when it starts to count, and hits and breaks answer the ball. Jostle never lands (the camera creeps the field at 22 units a second, over the 3 the module counts as a move), so the landing beats would fire only when a knocked crate slows to the field's speed and turns back with it, a shake with no event behind it. Every idea is left out because each one draws the crate somewhere other than where the ball meets it. Recoil would double the real knock, stretch and smear would run on the whole field all the time, and the wave and cascade would offset the back of the creeping field by up to about 20 units. Unfold is left out too: the crates already slide out from under the boss, and the unfold restarts a half-out crate at zero width. The warning glow is left off since Jostle draws none.
- Checked in headless Chrome off a local copy: the file loads, the button shows after a separator, clicking it lights it and sets exactly these three toggles, no errors. I saw no motion, only a still.
- Question: on Jostle, the landing beats fire as a knocked crate turns back with the field (the module reads motion on screen, not against the field). Should FX read a level's motion relative to its creep, so a knocked crate "lands" when it comes to rest on the rack?
