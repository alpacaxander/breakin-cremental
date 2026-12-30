---
id: 406
title: Animation preset for Invaders (level 8), version 2, Character
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Invaders (level 8) on the combined boss-builds page, from the **Character** angle (383's Shared brief).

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
- Preset: **Mothership**, `plan/mockups-ball/r/382/invaders-2.json` (on Invaders's tab after Plain sight; in the gallery, version 1798665366-8fe3): `hitFlash`, `breakFx`, `arrive`, `unfold`, `smear`, `recoil`.
- Why: the squadrons as aliens out of a mothership. Each one grows out of the boss's face (unfold) and swells as it turns solid (arrive), the slide-out 375 settled on. The smear barely shows in the sweeps, but at the wall, where every squadron steps at once, the whole formation surges in a dim streak. That is the pattern's one big beat, and the Saucer's drop to C major marks the same step. A hit alien flinches (recoil) and flashes, and it bursts when it breaks.
- My call, left out: the warning glow, the landing beats, overshoot, wind-up, shiver and elastic do nothing here or fire only when a squadron waits at the wall. The idle bob would suit the Saucer's vibrato, but at 40 rows it moves about 0.6 px, so you can't see it. Stretch keeps the aliens 1.5× long the whole time, so the files merge into bars.
- Checked in headless Chrome: the preset loads from its file and lights up, with no errors. At 25, 33 and 67% the picture never strays more than 7 units from where the ball meets an alien, and that is only the unfold's growth.
- Question 1: the arcade's hard tick (stepped slide) is what this angle wants first, but on Invaders it is broken. FX extrapolates a brick's speed to the next hard frame. Invaders' moves never land and turn at every wall, so at 25% each step lunges up to 7 columns past its end and back, and the aliens poke past the top and bottom walls. From 33%, a squadron waiting at the wall lands, which sets the hard frame to the whole move's length, and the picture is thrown up to 1,900 units off. Wave and row cascade have the same flaw (up to 505 and 237 units off at 25%). So 069's Clockwork, Ripple and Built at the back draw this level's squadrons out of place. Should FX be fixed so a hard frame holds its last real position and the lag uses past positions? With that fixed, stepped and rows would make the arcade march, the formation hopping row by row, and I'd add them here.
