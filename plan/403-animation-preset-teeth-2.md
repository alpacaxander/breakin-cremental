---
id: 403
title: Animation preset for Teeth (level 7), version 2, Character
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Teeth (level 7) on the combined boss-builds page, from the **Character** angle (383's Shared brief).

## Done when
- The preset is on Teeth's tab of the boss-builds page, as a file in 382's format, in the live gallery too, with its name and a line on why under Notes.

## Your call
- The preset itself.

## Pointers
- 383's Shared brief; 382's Notes; Teeth's boss-builds ticket, `plan/374-*.md`.

## Feedback

> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

(Closed. Every preset goes into the game to be picked there: 425 to 429.)

## Notes
- **Snap** (`plan/mockups-ball/r/382/teeth-2.json`, on Teeth's tab after 069's seven; in the gallery as `r/382/teeth-2.json`, version 1798664587-84a2): `landShake`, `landSquares`, `arrive`, `hitFlash`, `breakFx`, `overshoot`.
- Why: Teeth is a jaw (Jaw's music: the silence after each snap is the jaw shut; Battlements' stone walls). Each bite and wall switch clenches 3 units past and settles, chips fly off the tips and the field jolts, then nothing moves until the next bite; a grown tooth flares as it sets solid. Left out what bends or keeps moving (stretch, smear, bob, recoil, the wave and the cascade, which would break a tooth's bricks apart), unfold (it grows sideways out of the boss, where 374's teeth grow out of the walls), and the warning, shiver and wind-up, which do nothing or jerk on Teeth since its page draws no warning (wind-up's lean would jump 3 units back at the slide's start).
- Checked in headless Chrome: the preset shows on Teeth's tab and lights with its note. The motion was not watched running (headless time stood at 0:00); 382 checked that the landings, arrivals, hits and breaks fire on Teeth.
- Question: the shake fires on the switches too, not only the bites (the toggles can't tell them apart), so about four jolts every 2.52 s half. Too busy for a jaw that should rest between snaps? If so, drop `landShake` and let the squares carry the snap.
