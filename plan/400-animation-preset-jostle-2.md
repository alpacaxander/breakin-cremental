---
id: 400
title: Animation preset for Jostle (level 6), version 2, Character
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Jostle (level 6) on the combined boss-builds page, from the **Character** angle (383's Shared brief).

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
- **Knockabout** (`plan/mockups-ball/r/382/jostle-2.json`, in the gallery at `r/382/jostle-2.json`, version `1798664820-5a8a`; the JSON is in the working tree, not committed): `arrive`, `hitFlash`, `breakFx`, `landSquares`, `recoil`, `unfold`.
- Why: Jostle is wooden crates knocked about (Pileup's crates knocking crates, Braces' crate X), so the preset keeps to what a heavy crate does: pushed out of the boss's face (unfold, the slide-out the owner picked), swelling as it racks (arrival swell), a hit jolting and chipping the brick (recoil, hit flash), a knocked crate kicking up dust as it comes to rest (landing squares), a break bursting back the way the ball came. Left out: the landing shake (a crate sliding to rest is no impact, and with crates loose the field would shake every few seconds), the elastic shove and overshoot (crates don't spring), the wave, row cascade and bob (they shift the bricks inside a rigid crate), stretch and smear (the creep is a move, so they would show on every crate all the time), the warning glow and shiver (Jostle has no warning to fire them).
- Seen in headless Chrome on 381-2's page at 25%, round 3, before and after a push: the ghosts grow out of the boss's face and swell as they turn solid; the preset lights from its file.
- Found: 382's Notes say Jostle's field never lands, but on the page a crate knocked away from the paddle lands for a moment as its slide slows to the creep (about 30 brick landings in the first 14 s at 25%), so the landing beats and the elastic shove do show here.
- Question: 382 tracks each painted brick, so the recoil and the landing dust act brick by brick, not on the whole crate. Should they move or dust the whole crate instead?
