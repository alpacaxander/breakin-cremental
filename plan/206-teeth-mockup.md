---
id: 206
title: Mockups of Teeth, interleaved combs from the top and bottom walls
status: done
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
- C Molars, moving as C2 Relay (the combs switch walls one at a time) with C7 Hard behind's timing (the bottom comb 0.15 s after the top).
- The combs switch walls a second apart (Relay), not hard behind.
- Brick Density widens the teeth.
- The teeth grow with the arena.

## Your call
- The designs: tooth length, width and spacing, and the timing between the two combs.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1: "Give some iterations on C with more interesting movement patterns. Sides switching sides; Sides snapping back and forth; etc" Round 2 (`r/206-2-*.html`): iterations on C Molars with more interesting movement patterns, such as the sides switching sides and the sides snapping back and forth. Round 1's four questions left unanswered.
- Round 2: "C from round 1 but some versions where the bricks move together or very soon after each other or waves." Round 3 (`r/206-3-*.html`): round 1's C Molars, in versions where the bricks move together, or very soon after each other, or in waves. Round 2's three questions left unanswered.
- Round 3, the user's answers: "1. C2 swap with the hard behind movement from c7". Asked whether that meant C1 Swap or C2 Relay, they chose "C2 Relay". And, for all six concepts: "I need versions of all of these which handle the increased arena size and density changes from upgrades." Round 4 (`r/206-4-*.html`): the pick, at each Arena Size copy (0 to 3, +4 rows each) and each Brick Density rank (0 to 2), as levels.md "Arena size" describes them for the three levels today. How this level grows and packs is the implementer's call.

- Round 4, the user: "1. Relay 2. Density should widen the teeth 3. It should grow with the arena"


## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m206-1 (`plan/mockups-ball/r/206-1-teeth.html`, linked in the gallery; the gallery files are left for the planner's gallery commit). Five live designs on a 24-row field (90 columns, about level 5's size), each running its cycle with a ball playing itself:
  - A Comb: a spine on each wall, teeth 2 wide, 3 apart, 7 of 10 bricks long; each comb steps 3 every 3 s, the whole gap, so the teeth bite (a top tooth closes onto the bottom one in front, then the bottom comb opens it). 40% fill.
  - B Fangs: no spine, teeth 1 wide, 2 apart, 10 of 12 long; steps 2 every 2 s, a bite. 28%.
  - C Molars: no spine, 4 wide, 4 apart, 7 long (a 2-brick overlap); steps 4 every 4 s, a bite. 30%.
  - D Saw: spines, 2 wide, 3 apart, teeth 8 and 4 long by turns (some places deep, some open straight through); steps 2 of the 3-column gap, so the channel narrows to 1 column and never shuts. 37%.
  - E Zipper: no spine, 1 wide, 1 apart, 9 long; steps 1 every second, a bite. 37%.
- My calls: all at 1 column a second; the bottom comb steps half a cycle after the top (a toggle offers right after, 0.15 s). A brick's comb comes from where it stands in the pattern (spine rows by wall, then the tooth columns; a brick in a gap goes with the nearer wall), so thrown bricks fit the existing rule. A step that waits 2 s on a ball and carries it into the tooth in front pushes the ball out toward that tooth's tip (counted on screen as "ball pinched"); in 120 s simulated runs of each design it never happened. Toggles: bricks 3 hits or unbreakable (to watch the channel), combs shown.
- Questions: which designs to keep, if any? Should the teeth bite (step the whole gap, A B C E) or only narrow the channel (D)? Spines or bare teeth? Half a cycle or right after?
- Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m206-2 (`plan/mockups-ball/r/206-2-molars-moves.html`, linked in the gallery; the gallery files are left for the planner's gallery commit). Round 1's C Molars geometry in every design (4 wide, 4 apart, 7 of 12 long, no spine, 29% fill, 24 rows), round 1's C beside it for comparison, and five new movement cycles, each gaining 4 columns every 4 s:
  - C1 Swap (8 s): top steps 4, bottom steps 4, then the combs switch walls at once, the teeth sliding past each other (their columns never overlap); the comb now on the ceiling steps first next cycle, then they switch back.
  - C2 Relay (8 s): the same steps, but the combs switch one at a time: the top teeth drop to the floor (the whole ceiling an open lane for 1 s), then the bottom teeth rise; on the way back the floor comb rises first, so the floor opens.
  - C3 Gnash (4 s): after the two steps, the top teeth snap 3 bricks down and back (0.4 s), then the bottom teeth 3 up and back: tips within 2 bricks of the far wall, a lane along their own wall.
  - C4 Chatter (4 s): each comb snaps forward into the gap, back across into the gap behind, then home, 0.4 s apart (a bite on both sides), then top and bottom step as in round 1.
  - C5 Scissors (4 s): both combs at once, opposite ways (2 each, then 4 each the other way, then both forward, the top 6 and the bottom 2), so one gap of each pair shuts from both sides while the other opens to 8.
- My calls (round 2): the advance keeps "top steps, then bottom" in every design but Scissors; the boss goes with the bottom comb's forward steps only, up to its net gain a cycle (it never snaps back or moves up or down); a vertical slide moves a brick in one go once its end place is free, waiting up to 2 s for the ball like a step, eased over about 0.2 s; a ball carried into a brick is put at the nearest free spot (counted as "ball pinched"). The pre-move glow shows on the side a brick is about to move to. In 600 s headless runs of each design no bricks overlapped; with unbreakable bricks Swap pinched the ball 8 times and Relay 5 (a tooth sliding onto it after its 2 s wait), the others never.
- Questions (round 2): which movement, if any, to keep? Should switching sides be at once (Swap) or one at a time (Relay)? Should the boss join a comb's snaps, or only its steps as now?
- Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m206-3 (`plan/mockups-ball/r/206-3-molars-waves.html`, linked in the gallery; the gallery files are left for the planner's gallery commit). Round 1's C Molars, geometry and cycle (4 columns gained every 4 s), beside six versions where the bricks move together, very soon after each other or in waves:
  - C6 Together: both combs step 4 at once; the zigzag never bites, it lurches a tooth and holds.
  - C7 Hard behind: the bottom comb 0.15 s after the top, one heavy double clack.
  - C8 Ripple: round 1's cycle with each comb's step a wave from the paddle end across the screen over 1.2 s (0.2 s a tooth); the bottom wave 2 s after the top.
  - C9 Zip: one wave for both combs, top, bottom, top, from the paddle end over 1.5 s (0.13 s a tooth).
  - C10 Backwash: C9 from the boss end toward the paddle.
  - C11 Whip: C7 with a wave down each tooth, tip first, each brick nearer the wall 0.06 s later, so the teeth bend.
- My calls (round 3): a wave's timing comes from where each tooth's front stands on screen at the start of the cycle (everything past the right edge, and the boss, at the edge), so a wave sweeps the view whatever the level's length; the boss is its own "tooth", so in Backwash it moves first and in Zip and Ripple last. In 600 s headless runs of each design, 3 hits and unbreakable, no bricks overlapped and the ball was never pinched.
- Questions (round 3): which version, if any, to keep? If a wave, should it run from the paddle (Ripple, Zip) or from the boss (Backwash), and how fast? Is a wave down each tooth (Whip) worth keeping on top of a field-wide one?
- Round 4: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m206-4 (`plan/mockups-ball/r/206-4-relay-grow.html`, linked in the gallery; the gallery files are left for the planner's gallery commit). The pick, live at each Arena Size copy (rows down the page: 24, 28, 32 and 36 rows) and each Brick Density rank (three across), 12 screens:
  - The cycle (8 s, 8 columns gained, the same at every size and rank): the ceiling comb steps 4 and the floor comb 0.15 s after it; at 2 s the top teeth drop to the floor, then the bottom teeth rise to the ceiling; at 4 s the comb now on the ceiling steps, the floor comb 0.15 s after; at 6 s the floor comb rises, then the ceiling comb drops. A toggle sets the second comb of a wall switch 1 s behind (Relay's open lane, the default) or 0.15 s (hard behind, like the steps).
  - Arena Size: teeth keep their width and the 4-column gap; they grow longer with the walls, the same share of the column (7 of 12, 8 of 14, 9 of 16, 11 of 18 at rank 0), so fill holds at about 29%. The columns as painted keep their place and the pattern runs 15 columns longer a copy; the boss comes in as far past it.
  - Brick Density: the teeth widen, 4, 6 and 8 columns, and at rank 2 reach 3/4 of the column (9 of 12 up to 14 of 18); the gap between teeth, and so the 4-column step and the bite, stay. Fill 29%, 32 to 37%, 47 to 51%. The channel narrows only in depth: at rank 2 the tip of a tooth stops 3 or 4 bricks from the far wall.
- My calls (round 4): the walls switch a second apart by default, since the open lane was what set Relay apart from Swap; the boss goes with the floor comb's forward steps as before. 36 rows is past today's 32-row ceiling (levels.md), which assumes level 3 is the largest; Teeth at 24 rows, maxed, would raise it. In 600 s headless runs of all 12, both switch timings, 3 hits and unbreakable: no bricks overlapped; with 3 hits the ball was never pinched; with unbreakable bricks it was pinched up to 7 times (1 s switch) or 10 (hard behind), at ranks 0 and 1, by a switching tooth sliding onto it after its 2 s wait (round 2's Relay did the same), never at rank 2.
- Questions (round 4): should the walls switch a second apart or hard behind? Is widening the teeth the right way for density to pack, or should the channel narrow instead (the gap closing from 4 columns to 3 or 2, which slows the advance or takes a shorter step)? Should the teeth grow with the arena, as here, or keep their length so the bigger arena opens a wider middle lane?
