---
id: 408
title: Animation preset for Locks (level 9), version 1, Readable
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Locks (level 9) on the combined boss-builds page, from the **Readable** angle (383's Shared brief).

## Done when
- The preset is on Locks's tab of the boss-builds page, as a file in 382's format, in the live gallery too, with its name and a line on why under Notes.

## Your call
- The preset itself.

## Pointers
- 383's Shared brief; 382's Notes; Locks's boss-builds ticket, `plan/376-*.md`.

## Feedback

> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

(Closed. Every preset goes into the game to be picked there: 425 to 429.)

## Notes
- **Steady doors** (`plan/mockups-ball/r/382/locks-1.json`, in the gallery at `r/382/locks-1.json`; Locks's tab, round 3, after 069's seven): `warn`, `arrive`, `hitFlash`, `breakFx`, no ideas. Today less the landing shake and the landing squares.
- Why: Locks plays against a beat (close, move, open, move, a field step every 0.91 s) and doors that shut across the ball's way, so the readable cues are the warning strip before each beat, the swell when a laid ghost turns solid (the moment the ball starts hitting it), and the hit and the break. The shake would jitter the field about every half second, and 44 rows of moved bricks each throwing squares would bury the doors; every idea moves or bends a brick off its true place (overshoot, stretch, recoil) or adds trails, so none is on.
- Checked in headless Chrome: the preset shows on Locks's tab and lights with its note.
- Question: should Readable keep the landing squares on the doors' shut only (the door's end against the wall), if the FX module could tell a door's shut from a field step? Today it can't, so they are off.
