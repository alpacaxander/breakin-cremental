---
id: 407
title: Animation preset for Invaders (level 8), version 3, Bold
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Invaders (level 8) on the combined boss-builds page, from the **Bold** angle (383's Shared brief).

## Done when
- The preset is on Invaders's tab of the boss-builds page, as a file in 382's format, in the live gallery too, with its name and a line on why under Notes.

## Your call
- The preset itself.

## Pointers
- 383's Shared brief; 382's Notes; Invaders's boss-builds ticket, `plan/375-*.md`.

## Feedback

> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

(Closed. Every preset goes into the game to be picked there: 425 to 429.)

## Notes
- Preset: **Invasion**, `plan/mockups-ball/r/382/invaders-3.json` (on Invaders's tab after Plain sight and Mothership; in the gallery, version 1798665895-d4ff): `landShake`, `landSquares`, `arrive`, `hitFlash`, `breakFx`, `unfold`, `smear`, `recoil`, `windup`, `overshoot`.
- Why: Bold is everything this level can carry without moving the picture away from where the ball meets an alien. That is 406's Mothership (the squadrons unfold out of the boss's face and swell solid, the smear and the recoil) plus the landing beats, wind-up and overshoot. Those fire only when a squadron waits at the wall in the close order, so the field thuds and shakes as the formation jams toward the loss line, the level's danger beat: about 3 shakes in 150 s at 25%, one every 3 to 4 s at 33 and 50%.
- My call, left out: stretch (the aliens stay 1.5× long through every sweep, so the files merge into bars); stepped, wave and row cascade (they throw the picture off, at 33% by up to 1,892, 486 and 243 units, the same flaw as 406's question 1); and warn, shiver, elastic and bob (nothing on Invaders, or under a pixel at 40 rows).
- Checked in headless Chrome, over 150 s of play at 25, 33 and 50%: the preset loads from its file and stays lit with its note, and no alien is drawn more than 9 units off its real place (the recoil).
- Question: with 406's fix to FX (a hard frame holds the last real position, the lags use past positions), should Bold add the row cascade, so the formation ripples top to bottom as it turns at the wall?
