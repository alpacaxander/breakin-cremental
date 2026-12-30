---
id: 396
title: Animation preset for Stairs (level 5), version 1, Readable
status: done
kind: explore
parent: 383
blocked_by: [382]
---

## Original ask
> After the new 'boss builds the level' changes go in: Create a way to include the 069 movement animations into the boss build the level mockups; Then spin up 3 agents for each level to select presents for that level.

## Intent
One preset of 069's movement animations for Stairs (level 5) on the combined boss-builds page, from the **Readable** angle (383's Shared brief).

## Done when
- The preset is on Stairs's tab of the boss-builds page, as a file in 382's format, in the live gallery too, with its name and a line on why under Notes.

## Your call
- The preset itself.

## Pointers
- 383's Shared brief; 382's Notes; Stairs's boss-builds ticket, `plan/372-*.md`.

## Feedback

> 4. I cannot decide on the presets based on the mockup and need to see all of them in engine.

(Closed. Every preset goes into the game to be picked there: 425 to 429.)

## Notes
- Preset: **Clear steps**, `plan/mockups-ball/r/382/stairs-1.json`, on Stairs's tab after 069's seven (https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m382-1, served at `r/382/stairs-1.json` in the gallery). On: `warn`, `arrive`, `hitFlash`, `breakFx`; everything else off. Checked in headless Chrome on round 3: it loads, and it lights while the toggles match it.
- Why (my call): Stairs's rows step one after another, 14 brick rows a 0.83 s cycle, so some row lands every 0.06 s. The warning strip is the cue to read: it shows which row steps next as the sweep runs down and back up. The arrival swell marks the moment a laid ghost goes solid and starts taking hits. The hit flash and the break pop show what the ball did. Landing shake and landing squares are off, because at that rate they would never stop: the shake fades in 0.2 s and the squares would spray off the whole front all the time. Every idea is off. Most of them draw the brick away from where the ball meets it (wave, rows, wind-up, overshoot, stretch, stepped, shiver, bob, recoil, elastic). Smear would trail half the field at any moment. Unfold narrows a step just as it comes out of the boss, and the ghost's slide out of the face already shows the boss laying it.
- Question: does the warning strip on its own read well enough as the sweep's cue at 1x? If not, Shiver is the one idea I would add, as it marks only the row about to step.
