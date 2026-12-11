---
id: 019
title: The main menu's logo moves in a slow, perfect loop
status: done
kind: build
role: frontend
---

## Original ask
> Ticket for some adjustments to the title screen logo to give some motion. The hit indicator square should get bigger and fade slowly with new smaller squares popping into view so it is continually moving slowly. The particle effects should do something similar where they are semi random and spreading out. The logo as a whole including the previously mentioned movement should grow and shrink slowly. This should be done in a way that loops perfectly by making the timing of these effects converge.

## Intent
The "Bust the Brick" logo on the main menu is held still. Give it slow, continuous motion:
- **Hit square** (the square shockwaves centred on the K's stem face): each square grows and fades slowly, and new smaller squares keep appearing, so there is always a slow ripple outward.
- **Particles** (the thrown squares around the K): similar. They spread outward semi-randomly and fade, and new ones replace them, so they keep moving.
- **Whole logo**, including the two effects above, slowly grows and shrinks.
- Every motion's period fits a common loop, so the whole thing returns to exactly where it started and loops with no visible seam.

## Done when
- On the main menu, hit squares keep appearing small at the stem's face, then grow and fade out slowly, without pause.
- The particles keep spreading outward from the K and fading, with new ones replacing them, in a pattern that looks semi-random.
- The whole logo (text, K, hit squares, particles) slowly scales up and down.
- The animation loops exactly: the frame at the loop's end matches its first frame, with no jump. A test checks this.
- `docs/art.md` ("Main menu", the Logo bullet) describes the motion in place of "held still".
- `tests/run.sh test` and `tests/run.sh boot` pass.

## Decided
- Every effect's timing converges on one loop length, so the loop is perfect (the user's ask).

## Your call
- The loop length and each period (each must divide the loop), plus how slow "slowly" is, the scale range of the pulse and the pivot it scales about.
- How many hit squares are visible at once, their sizes, colours (today: the heat stops) and fade curve.
- How "semi-random" particles are made repeatable across loops (for example seeded per particle slot), plus their count, speed, lifetime and colours. Keep the pink squares thrown up the ball's arm and the fire squares all round, unless that fights the loop.
- Whether the K's ball path moves at all. The ask doesn't mention it; default to still *(assumed)*.
- Fading follows the art rules (`docs/art.md`, "Fading": brightness first, then alpha, through `Fx.SCREEN_GAMMA`).

## Pointers
- `src/menu/main_menu.gd`: `_draw_logo()` and its constants (WAVES, THROWS, SEED, LOGO_MID, ITALIC).
- `docs/art.md`, sections "Main menu" (the Logo bullet) and the "Fading" rule.
- `tests/cases/menu.gd`, `tests/shots/menu.gd`: the menu's test case and shot list.
- `plan/018-menu-attract-mode.md`: also animates this screen (the background arena). The two tickets don't depend on each other.

## Feedback

## Notes
- Built in `src/menu/main_menu.gd`: a static `motion(t)` gives the pulse, wave ages and thrown squares from time alone, and `_draw_logo()` draws from it. `tests/cases/menu.gd` checks motion(t) matches motion(t + LOOP) at 50 times (a period that doesn't divide LOOP fails it) and that the logo moves. art.md's Logo bullet is rewritten.
- The loop is 12 s. The pulse is ±3% about (screen middle, y 216) every 6 s. A wave every 2 s lives 6 s, so three show at once. Each grows 2 → 11 u (ease-out), its line goes 0.36 → 0.2 u and its colour `ffa214` → `ed7614`. The thrown squares keep their counts, sizes and colours and fly 4 s each, from 30% of their distance out to all of it (ease-out). Slots are staggered evenly through a flight.
- Semi-random: each flight's angle, distance and size come from an RNG seeded by hash(SEED, kind, slot, flight number mod 3), so a slot makes 3 different throws per loop and repeats them exactly. Fades go strength 4 → 0 through the Fading rule (dim, then alpha at the square). Waves and squares pop in at full strength, as asked. The K's path holds still.
- The squares no longer land where the mockup's Park-Miller put them. Verified on four frames (0, 1, 3 and 4.5 s) of `tests/run.sh shots menu` with temporary shot entries, which were not committed. Test and boot pass.
