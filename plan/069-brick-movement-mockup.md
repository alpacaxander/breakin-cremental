---
id: 069
title: Mockup of brick movement animations, with toggles
status: needs-input
kind: explore
---

## Original ask
> Make a mockup of the some ideas for movement animation on bricks in an artifact and include the current animations. With the ability to toggle on / off different elements.

> Write a ticket to as ready to review this mockup for me to come back to later.

## Intent
The user wants to see ideas for how bricks move, beside the animations the game has now, and turn each element on or off to judge them alone and together. The mockup is built; this ticket holds it until the user reviews it.

## Done when
- The user has reviewed the mockup and said which ideas, if any, go into the game.

## Decided
- It is an artifact, and it includes the current animations.
- Each element can be toggled on and off.

## Your call
- Nothing until the user's review.

## Pointers
- `docs/art.md`: "Effects", the "Moving level (the advance)", "Brick hit that holds" and "Brick break" rows: the current animations the mockup copies.
- `src/level/fx/fx.gd`: the `SHIFT_`, `HIT_` and `BREAK_` constants.
- `docs/design/levels.md`: "The advance", the beats per level.

## Feedback
<!-- appended by the planner when the user responds to a needs-input ticket -->

## Notes
Built on 2026-12-14 in the main chat: [Brick movement animations](https://claude.ai/artifact/WFxoNEJ29ib8wR3nMVBa3V).

A live arena on a Columns-like field (16 rows, zoom 1.1875) that advances on the beat, with balls breaking bricks and green bricks setting off a 2-column knockback.

- **In the game (on by default):** warning glow, slide (0.12 s ease-out), landing shake, landing squares, arrival swell, hit flash, break pop.
- **Ideas (off by default):** column wave, row cascade, wind-up, overshoot, stretch and squash, smear, stepped slide, shiver, idle bob, hit recoil, unfold in from the back wall, elastic knockback. None and All buttons (All leaves out the stepped slide, which fights the overshoot).
- **Controls:** Step, Knockback, the beat (0.8, 1.0, 1.2 s), balls 0 to 5, slow motion ×0.25.

Not yet seen rendered; the simulation ran clean for 50 s headless in Node. The bloom is faked (contrast threshold plus blur), and balls collide with the rules' position, so under a long wave a ball can bounce off a brick before its picture arrives.

Questions for the review: which ideas to keep, at what numbers, and whether any replace a current animation rather than add to it.
