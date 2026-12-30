---
id: 069
title: Mockup of brick movement animations, with toggles
status: done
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
> 69 has a lot of good designs but they do not have a place in game yet. Can you document this mockup somehow to possibly comback to later? Would marking it as backlog be good for this?

Shelved on 2026-12-15 as a catalogue of brick-movement ideas, not yet reviewed idea by idea. Reopen it (set it to needs-input) when the game has a place for one; the questions under Notes still stand.

> Revive this brick movement animations and update it to be in the mockup exploreres

(Revived on 2026-12-30, round 2: the mockup as a page in the ball build gallery (`plan/mockups-ball/`, its "mockup explorer"), beside the others, instead of its own artifact. *(assumed)* Its "In the game" set is brought up to today's game (since 305 every move slides steadily, and 366's reel shows each motion), its ideas kept with their toggles. The owner raised it while the boss-builds mockups (368 to 377) are deciding how a spawned section comes out of the boss.)

> Add a few preset ideas of combinations of toggles for 069.

(Round 3: a few presets, each a named combination of the toggles, on round 2's page.)

> 069 - Mark this as completed.

## Notes
Built on 2026-12-14 in the main chat: [Brick movement animations](https://claude.ai/artifact/WFxoNEJ29ib8wR3nMVBa3V).

A live arena on a Columns-like field (16 rows, zoom 1.1875) that advances on the beat, with balls breaking bricks and green bricks setting off a 2-column knockback.

- **In the game (on by default):** warning glow, slide (0.12 s ease-out), landing shake, landing squares, arrival swell, hit flash, break pop.
- **Ideas (off by default):** column wave, row cascade, wind-up, overshoot, stretch and squash, smear, stepped slide, shiver, idle bob, hit recoil, unfold in from the back wall, elastic knockback. None and All buttons (All leaves out the stepped slide, which fights the overshoot).
- **Controls:** Step, Knockback, the beat (0.8, 1.0, 1.2 s), balls 0 to 5, slow motion ×0.25.

Not yet seen rendered; the simulation ran clean for 50 s headless in Node. The bloom is faked (contrast threshold plus blur), and balls collide with the rules' position, so under a long wave a ball can bounce off a brick before its picture arrives.

Questions for the review: which ideas to keep, at what numbers, and whether any replace a current animation rather than add to it.

Round 2 (2026-12-30): [Brick movement animations, round 2](https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m069-2), in the gallery as `r/069-2-brick-animations.html` (no separate artifact; round 1 stays its own artifact, linked from the page).

- **What changed from round 1:** the "In the game" set is today's (art.md, "Moving level"; fx.gd's SHIFT_ and HEAVY_): every move slides steadily, no easing, over the slide time and pushes a ball ahead (305), with the ball meeting the face where the slide has it; Slide off shows the jump before 305. A shove brick pushes the field back 1 column (round 1: 2) the same way. Today's colours (magenta, explosive red, splitter sky, shove green, booster chevrons on dim sky; sky paddle stripe), bricks of 1 to 4 squares, the paddle at 98 units in and the loss line at column 11, bricks crossing it in danger red. The beat select (Columns, Pairs, Checkerboard) is gone, replaced by Advance and Pace.
- **My calls:** Advance has four kinds: Step (lanes front to back 0.05 s apart, sliding over half the cycle), Quarter step (Teeth, a Locks door), Heavy (Blocks: 0.6 s glow, 5 units, 85%; shake 0.7; 5 squares off open faces only; arrival swell 10) and Creep (Scatter, Jostle: the whole cycle, so no glow, landing or arrival swell). Pace 1, 1.59 or 2.61 columns a second (levels 1 to 3, 7, 10). The field is a test field (walls 3 columns thick, a gap after each), not a level's pattern. The ideas are retuned to a steady slide and change only the picture: overshoot now lands 3 units past and settles in 0.2 s after the steady slide (round 1 eased the whole slide), stretch scales with the slide's speed, smear is a 0.15 s trail (a full trail would fill the 1 s slide's gap), wind-up leans back and releases over the first 0.15 s, the elastic knockback (now "elastic shove") wobbles 0.6 s after the shove's steady slide. Round 1's beat-era numbers for the column wave (8 ms) and row cascade (22 ms) are kept.
- Not seen rendered; ran clean headless in Node for 240 s across the four kinds, game and ideas, 5 balls and a shove every 5 s. The bloom is faked as in round 1.

Questions:
1. Which ideas to keep, at what numbers, and do any replace a current beat rather than add to it? (Round 1's question, still open.)
2. While 368 to 377 decide how a spawned section comes out of the boss (sliding out as a ghost, or materializing in front), should this page also try ideas for that spawn (for example the unfold, a fade or a ghost-to-solid flash), or stay on the field's advance?

Round 3 (2026-12-30): [Brick movement animations, round 3: presets](https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m069-3), in the gallery as `r/069-3-brick-animation-presets.html`, beside round 2.

- **What changed from round 2:** a Preset row in the sticky controls. A preset sets every toggle, the game's and the ideas', to its combination; its button stays lit, with a line under the field saying what it is, while the toggles match it, and goes dark once one is changed by hand. The simulation is round 2's, untouched.
- **My calls:** seven presets, each a look, set by toggles only (none changes the advance, pace or balls):
  - **Today:** the game's seven beats, no ideas (the page's start, and a reset).
  - **Quiet:** only the slide, the hit flash and the break pop; no warning, landing or swell.
  - **Springy:** today's beats plus wind-up, overshoot, stretch and squash, hit recoil and elastic shove (the cartoon set).
  - **Rush:** today's beats plus wind-up, stretch and squash and smear (speed; strongest at 2.61 and on the quarter step).
  - **Ripple:** today's beats plus column wave, row cascade and idle bob (the field as one body).
  - **Clockwork:** today's beats plus stepped slide and shiver (a machine ratcheting; best on Heavy).
  - **Built at the back:** today's beats plus unfold in, column wave and row cascade, a try at round 2's question 2 (a section coming out of the boss, 368 to 377).
- Not seen rendered; the script parses clean in Node. The bloom is faked as before.

Questions:
1. Do any of the presets (or a mix of them) read as the game's look? Which, and should it replace today's set or ride on it? (Round 2's question 1, by preset.)
2. Should a preset also pick its advance and pace (Clockwork on Heavy, Rush at 2.61), or stay toggles only?
