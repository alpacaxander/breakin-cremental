---
id: 226
title: Cannon (mockup)
status: done
kind: explore
---

## Original ask
> Create two new mockups for Cannon & Black hole. Make as many assumptions as you need for these mockups.

(Asked right after "What kind of procs do I have?", so as new procs *(assumed)*.)

## Intent
A mockup of a new Cannon for the ball build. Assumptions are fine.

## Done when
- A gallery round (`plan/mockups-ball/r/226-1-*.html`, linked from `plan/mockups-ball/index.html`) shows the Cannon in play, with what it does, its trigger and its upgrades written beside it.

## Decided
- Make as many assumptions as needed.

## Your call
- Everything: whether it is a proc with its own trigger as the four are (`docs/design/bricks.md` "Procs"), what it does, its upgrades, its look, and how many designs.

## Pointers
- `docs/design/bricks.md` "Procs" and `docs/design/upgrades.md`: the four procs and how they are triggered and upgraded.
- An older, cut design had a Cannon brick: `plan/038-cannon-brick.md` and `plan/055-cannon-on-a-ball.md`; `git log --grep=Cannon` finds its commits. Ideas only, not a spec.
- Gallery rounds of the procs for the look: `plan/mockups-ball/r/073-1-procs.html`, `r/125-2-explosive-cascade.html`; `docs/art.md` and CLAUDE.md's rendering rules.
- Rounds 225, 226 and 227 go into the gallery at the same time: add your `M` line to `plan/mockups-ball/index.html` and publish just after re-reading both it and the live version, so no other round's line is lost.

## Feedback
- Approved: asked for directly.
- Round 1: "For cannon. I like the lazer beam ish look for the cannon firing but I don't like the design for the sentry. I want it to be something that is an indipendant object on the board and fires based on either being hit or the paddle being hit. Give me some new mockups including variations of what the cannon itself could look like."
- Closed. Round 2 is 250 (group) and its children 251 to 254, one look each.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m226-1 (gallery round 226-1, `plan/mockups-ball/r/226-1-cannon.html`, gallery version `1798319201-f745`; the round and its gallery line are in the working tree, not committed). Checked in headless Chrome with stills at several times, both looks.

My calls:
- The Cannon is a fifth proc with its own trigger, a key node in Procs (1 key) as the other key procs are. Its shot is the same in every design: a sky (`00cdf9`, the procs' colour) cannonball fired right that takes a proc hit of 200% of the ball's damage on each brick it meets (+25% a Cannon Damage copy, 30 copies), up to its Pierce (6 to start, +2 a Pierce copy), and ends at the back wall. The boss stops it, taking every pierce it has left in one hit, as it grounds an arc (written, not shown: no boss in the panels). It sets off what any proc hit does (explosive bricks, burn spread), nothing more.
- Three designs, one per trigger, none used by the four procs: **A Powder** (breaks: each break but the Cannon's own and the loss line's packs 1 powder, fires at 8 from the paddle's centre; the stripe is the gauge), **B Sweet spot** (a skill trigger: a catch on the paddle's middle 20% fires along the ball's way 0.05 s after it, bouncing off the walls as a shard) and **C Sentry** (the advance: every 4th step a gun on the rail behind the paddle slides to the row with the brick nearest the loss line and fires; a defence proc). Each has a fifth upgrade bought in gold: Grapeshot (3 shots), Twin (a second straight shot) and Broadside (the rows above and below too).
- Two looks for the shot: **Slug**, an 18-unit sky square (bigger than the ball's 12, sky so never taken for it) with a tail of shrinking squares and slate smoke puffs; **Rail**, an instant beam that thins and fades over 0.4 s. Both have a muzzle flash (two square rings, a light pool, sparks forward), the paddle or gun kicking back 8 units, a sky flash and a forward burst on each brick, and shake up to the procs' cap.
- Mockup numbers, not balance: plain bricks 1 HP (so the powder gauge fills in seconds), the field a column every 2.2 s, the paddle aiming for the sweet spot about a third of the time in B.

Questions:
1. Which trigger, A Powder, B Sweet spot or C Sentry (or a mix)?
2. Which look, Slug or Rail?
3. Is a fifth key proc right, or should it replace one of the four or sit behind one of them on the web?
