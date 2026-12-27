---
id: 258
title: "Black hole look: Pit"
status: done
kind: explore
parent: 255
---

## Original ask
> For black hole, Give a few different mockups on what the black could actually look like.

## Intent
Mock up the Pit look for the Black hole. 256 to 259 each make one look, at the same time.

## Done when
- A gallery round, `plan/mockups-ball/r/258-1-black-hole-pit.html`, shows the hole in play in this look: opening, pulling and feeding, and collapsing. Its behaviour is written beside it.
- Its `M` line is in `plan/mockups-ball/index.html` and the gallery is published, as 255's Pointers say.
- Notes give the link, the calls made and the questions for the user.

## Decided
- Everything in 255's Decided.
- The concept, as proposed by the planner and approved: A square tunnel going into the screen: concentric squares stepping down into the dark, the rim lit and the inner squares fading, like looking down a shaft. What it pulls in falls down the steps.

## Your call
- Everything within the concept and 255's rules.

## Pointers
- `plan/255-black-hole-looks.md`: the shared brief and pointers.

## Feedback
- 2026-12-27: "For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look. Do the same for cannon. Also include some new variations of 'cannon drone'." Closed; the looks go into one mockup (264 Black hole, 265 Cannon; Drone variations 266 to 268).

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m258-1 (gallery round 258-1, `plan/mockups-ball/r/258-1-black-hole-pit.html`, gallery version `1798411219-9141`; the round and its gallery line are in the working tree, not committed). Headless Chrome stills (`?t=1.4&hole=1&view=3&seed=7`, with `shaft=tilt`, `pull=swallow`, `trig=dark`; collapse at `t=10.56` and `10.75` with `seed=7`) show it with no error.

What I chose (all within the concept; behaviour is 227's unchanged):
- **The shaft:** each step down is 0.78 the size of the one above, outlined in a ladder from lit sky (the rim, the only lit step) through `0098dc`, `0069aa`, `00396d`, `0c2e44`, `03193f`, each floor a shade darker toward the base, which eats the glow. Two faint dim terraces stand between the rim and the edge of its reach, so the ground slopes in. The lit rim is only the lip; nothing turns (round 1's spinning inner square is gone).
- **Opening:** the rim at once, 15% wide and settling in 0.2 s, and a step dug every 0.04 s under it; one sky square closes in from twice the mouth.
- **Pulling:** each pulse runs a light down the whole slope, reach edge to floor, in 0.24 s. Pieces slide to the rim (0.3 of their life), then drop step by step, resting on each, shrinking by the step's ratio and losing their glow past the first step.
- **Feeding:** a swallowed brick falls in whole as a square its size, with 6 pieces; the rim flashes and grows 12 units; the mouth widens with the reach (32 to 48 at 1.5×) and the shaft digs a step deeper (4, up to 8). Swallow's crush still happens at round 1's 16 units, so a dragged brick slips under the pit's dark before it falls.
- **Collapse:** the steps cave in from the rim down over 0.2 s, the lit lip falling to the floor; then three square rings (sky, sky, dim) 0.05 s apart, with round 1's pool and squares. Its damage lands 0.2 s after the hole ends (round 1: 0.12 s).
- **Dark brick:** a closed pit, the 2 × 2 with its rim at 70% and two still steps.
- **Kept** round 1's Pull and Balls toggles (255's default). **Added** Shaft (straight down, or tilted: the deep steps lean toward the screen's middle with dim lines down its corners) and View (Field, or Close at 3× easing to the newest hole), and `?seed=` for repeatable stills.
- Noticed, not changed: round 1's feeding has no cap on time, so a hole in Grind can last 10 s on a full field (`seed=7`).

Questions:
1. Does the shaft read as a pit at field size, or does it need Close's size to read (a bigger mouth than the 2 × 2)?
2. Straight down or tilted?
3. Do the falling pieces' step-by-step drop and the pulse's light down the slope read, or is it too busy beside the bricks?
