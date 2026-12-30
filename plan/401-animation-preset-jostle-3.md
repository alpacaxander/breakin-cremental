---
id: 401
title: Animation preset for Jostle (level 6), version 3, Bold
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Jostle (level 6) on the combined boss-builds page, from the **Bold** angle (383's Shared brief).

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
- **Rough and tumble** (`plan/mockups-ball/r/382/jostle-3.json`, in the gallery as `r/382/jostle-3.json`, version `1798664729-0d02`; the JSON is not committed): the game's six beats plus `unfold`, `stretch`, `smear`, `recoil`, `elastic` and `bob`.
- Why: Bold means everything Jostle's motion can carry. Laid strips unfold out of the boss's face, shoot out stretched and smeared as ghosts, and swell as they turn solid. A ball's hit knocks a crate back (recoil), a shoved crate springs past and wobbles home (elastic), and the racks heave on a slow wave (bob), so the field reads as loose crates on a moving deck.
- Left out on purpose: `wave` and `rows` (the field never stops, so their lag shows as a constant shear, not a ripple), `stepped` (it would ratchet the whole creep and fight the physics), and `windup`, `overshoot` and `shiver` (no warning and no landing at the creep, so they would do almost nothing). `warn` is on with the game's beats, but Jostle draws no warning strip, so it changes nothing.
- Seen in headless Chrome at 1×, 25%, round 3: stills at 4 to 17 s and one push (13.7 to 14.5 s). At the creep the stretch is about 17%, and the gaps between bricks still show. Not seen by a person in motion.
- Question: the creep keeps every crate a little stretched and smeared all the time (as on 069's Creep). Is that wanted on Bold, or should stretch and smear fire only on the laying slide and on knocks?
