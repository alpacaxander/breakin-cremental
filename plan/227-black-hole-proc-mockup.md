---
id: 227
title: Black hole (mockup)
status: done
kind: explore
---

## Original ask
> Create two new mockups for Cannon & Black hole. Make as many assumptions as you need for these mockups.

(Asked right after "What kind of procs do I have?", so as new procs *(assumed)*.)

## Intent
A mockup of a new Black hole for the ball build. Assumptions are fine.

## Done when
- A gallery round (`plan/mockups-ball/r/227-1-*.html`, linked from `plan/mockups-ball/index.html`) shows the Black hole in play, with what it does, its trigger and its upgrades written beside it.

## Decided
- Make as many assumptions as needed.

## Your call
- Everything: whether it is a proc with its own trigger as the four are (`docs/design/bricks.md` "Procs"), what it does, its upgrades, its look, and how many designs.

## Pointers
- `docs/design/bricks.md` "Procs" and `docs/design/upgrades.md`: the four procs and how they are triggered and upgraded.
- An older, cut design had a Black Hole brick that spawned holes pulling, holding and sending out balls: `plan/037-black-hole-brick.md`; `git log --grep="Black Hole"` finds it. Ideas only, not a spec.
- Gallery rounds of the procs for the look: `plan/mockups-ball/r/073-1-procs.html`, `r/125-2-explosive-cascade.html`; `docs/art.md` and CLAUDE.md's rendering rules.
- Rounds 225, 226 and 227 go into the gallery at the same time: add your `M` line to `plan/mockups-ball/index.html` and publish just after re-reading both it and the live version, so no other round's line is lost.

## Feedback
- Approved: asked for directly.
- Round 1: "For black hole, Give a few different mockups on what the black could actually look like."
- Closed. Round 2 is 255 (group) and its children 256 to 259, one look each.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m227-1 (gallery round 227-1, `plan/mockups-ball/r/227-1-black-hole.html`, gallery version `1798319261-725f`; the round and its gallery line are in the working tree, not committed). Headless Chrome stills (`?t=2&hole=1&pull=swallow&build=max` and the like) show it with no error.

What I chose (all assumed):
- **A proc with its own trigger**, a fifth key node past the demo (1 key), in Procs and sky like the four.
- **Trigger, Mass:** every level brick that breaks, however it broke, adds its squares (1 to 4) to a field meter (a row of squares atop the arena); at 24 the break that fills it opens a hole where that brick stood. A hole's breaks, and what they set off, add none, or a Maxed build ran away. No other proc counts breaks, so it pays off a build that already chains. The alternative, **Dark brick**, is a toggle: a rare 2 × 2 dormant hole rolled into the pattern like an explosive brick (the cut 037's idea).
- **What it does:** a hollow 2 × 2 square (base fill that eats the glow, lit sky rim, a turning inner square, dim squares falling in and turning as they close), 3 s long. Every 0.25 s each level brick in its reach (64 units, a blast's) takes a proc hit of 25% of the hit's damage, pieces spiralling in; a brick it breaks is swallowed and feeds it (+0.25 s, +4 units, up to 1.5× its reach). Then it collapses: one 100% proc hit on everything in twice its reach. Its hits are proc hits (set off explosive bricks, spread burns, grow the combo); the boss takes one hit a pulse.
- **Pull, two looks:** Grind keeps bricks on the grid; Swallow drags them off it, turning and shrinking, and crushes what reaches the hole (picks up the off-grid motion of 223). Balls bend toward it (toggle), never caught.
- **Upgrades:** Black Hole (1 key); Accretion (4 copies, 4 less mass each, 24 to 8); Event Horizon (2 copies, +16 units reach); Black Hole Damage (30 copies, pulses +5%); Singularity (gold, 3 copies, the collapse leaves one more small hole, half reach and time). The page's Build toggle shows Base, Some and Maxed.

Questions:
1. Trigger: Mass (counts breaks) or Dark brick (on the field)?
2. Pull: Grind (on the grid) or Swallow (off it)?
3. Should holes bend balls?
4. Is it a fifth key node for a level past the demo, or does it replace one of the four?
