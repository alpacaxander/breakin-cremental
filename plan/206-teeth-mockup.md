---
id: 206
title: Mockups of Teeth, interleaved combs from the top and bottom walls
status: running
kind: explore
parent: 202
---

## Original ask
> 6. Mockups

The idea it answers, as the planner pitched it:

> **Teeth.** Combs hanging from the top wall and rising from the bottom, with their teeth interleaved. The top teeth step, then the bottom teeth. A ball that gets into the zigzag channel bounces a lot before it gets out.

## Intent
Several designs of Teeth, as pitched: combs from the top and bottom walls with interleaved teeth, the top teeth stepping, then the bottom teeth.

## Done when
- A round in the gallery (`plan/mockups-ball/r/206-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several designs of Teeth, each moving through its whole movement cycle.

## Decided
- The concept as pitched: interleaved combs, top teeth step, then bottom teeth.

## Your call
- The designs: tooth length, width and spacing, and the timing between the two combs.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1: "Give some iterations on C with more interesting movement patterns. Sides switching sides; Sides snapping back and forth; etc" Round 2 (`r/206-2-*.html`): iterations on C Molars with more interesting movement patterns, such as the sides switching sides and the sides snapping back and forth. Round 1's four questions left unanswered.

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m206-1 (`plan/mockups-ball/r/206-1-teeth.html`, linked in the gallery; the gallery files are left for the planner's gallery commit). Five live designs on a 24-row field (90 columns, about level 5's size), each running its cycle with a ball playing itself:
  - A Comb: a spine on each wall, teeth 2 wide, 3 apart, 7 of 10 bricks long; each comb steps 3 every 3 s, the whole gap, so the teeth bite (a top tooth closes onto the bottom one in front, then the bottom comb opens it). 40% fill.
  - B Fangs: no spine, teeth 1 wide, 2 apart, 10 of 12 long; steps 2 every 2 s, a bite. 28%.
  - C Molars: no spine, 4 wide, 4 apart, 7 long (a 2-brick overlap); steps 4 every 4 s, a bite. 30%.
  - D Saw: spines, 2 wide, 3 apart, teeth 8 and 4 long by turns (some places deep, some open straight through); steps 2 of the 3-column gap, so the channel narrows to 1 column and never shuts. 37%.
  - E Zipper: no spine, 1 wide, 1 apart, 9 long; steps 1 every second, a bite. 37%.
- My calls: all at 1 column a second; the bottom comb steps half a cycle after the top (a toggle offers right after, 0.15 s). A brick's comb comes from where it stands in the pattern (spine rows by wall, then the tooth columns; a brick in a gap goes with the nearer wall), so thrown bricks fit the existing rule. A step that waits 2 s on a ball and carries it into the tooth in front pushes the ball out toward that tooth's tip (counted on screen as "ball pinched"); in 120 s simulated runs of each design it never happened. Toggles: bricks 3 hits or unbreakable (to watch the channel), combs shown.
- Questions: which designs to keep, if any? Should the teeth bite (step the whole gap, A B C E) or only narrow the channel (D)? Spines or bare teeth? Half a cycle or right after?
