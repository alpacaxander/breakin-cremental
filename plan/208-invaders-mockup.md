---
id: 208
title: Mockups of brick movement in the style of Space Invaders
status: done
kind: explore
parent: 202
---

## Original ask
> - Another one space invader style movement of bricks.

## Intent
A new concept whose movement is like Space Invaders: a formation sweeps across, and on reaching a wall steps toward the player and sweeps back. Here the field comes from the right, so the sweep is up and down and the step is toward the paddle *(assumed)*. Several designs.

## Done when
- A round in the gallery (`plan/mockups-ball/r/208-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several designs of invader-style movement, each moving through its whole movement cycle.

## Decided
- The movement is Space Invaders style.
- C Squadrons.
- It speeds up a little as it thins.
- The sweep turns at the edge of the bricks still standing.
- A bigger arena makes the squadrons taller, to keep about the same density.
- The density ranks pack it as round 2 does: rank 1 puts the aliens and squadrons closer, rank 2 makes the aliens wider.
- The boss throws a new, small squadron.
- A squadron steps 4 columns at the wall.

## Your call
- The formation's shape, the sweep's step and speed, and whether it speeds up as it thins.
- How the formation and its repeats behind it move together.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1, the user's answers: "1. C Squadrons 2. Speed up (a little bit) 3. At the edge of bricks still standing 4. I am not sure yet. Use your own default." And, for all six concepts: "I need versions of all of these which handle the increased arena size and density changes from upgrades." Round 2 (`r/208-2-*.html`): the pick, at each Arena Size copy (0 to 3, +4 rows each) and each Brick Density rank (0 to 2), as levels.md "Arena size" describes them for the three levels today. How this level grows and packs is the implementer's call. Question 4 (the boss and the formation) is the implementer's call.

- Round 2, the user: "208: Defered"

- Round 2, the user: "A. Bigger arena should make squadrons taller to keep the rough density. B. Good C. New, small squadron D. 4 Mark this as decided / approved." (A to D are round 2's four questions.) Closed; the build is 222.


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m208-1 (gallery round 208-1, `plan/mockups-ball/r/208-1-invaders.html`; the round's file and its gallery line are in the working tree, not committed).

What I chose:
- Field: 24 rows (90 × 24, zoom 0.79), as 203. The pattern is 5 squadrons from column 44, one every 15 columns, each 4 files × 6 aliens; an alien is 2 painted bricks side by side, the aliens 6 squares apart and the files 3 columns apart (27% fill). Then a 4-column moat and the 48-column boss at column 119. Plain bricks with some explosive ones (8%), not cut into pieces, a ball playing itself, the loss line and boss as in 131. No boss throws.
- Movement: a formation ticks a square up or down; at the top or bottom wall its tick is a step toward the paddle instead, and it sweeps back. An untouched formation sweeps 14 squares, so the tick is the step ÷ 15 s, which comes to 1 column a second. Before a step its paddle-side faces glow ("Moving level"), and every move slides over about 0.12 s.
- Four designs, from one formation to many: A Fleet (the whole field one formation); B Rippling fleet (A, but each tick ripples front to back across the view, as the arcade moved one alien a frame); C Squadrons (each repeat its own formation, neighbours sweeping opposite ways); D Files (each file of aliens its own, odd and even files sweeping opposite ways, which makes a weave). In C and D formations keep their own columns, at least 1 apart: a formation at the wall whose step would close on the one ahead waits there until that one has stepped.
- The boss is in every row and never sweeps: it owes 1 column a second and takes it when nothing is in the way, so it follows the field.
- A formation never waits for the ball (the game's 2 s wait would stop the whole formation): its move shoves the ball along, and back to the far side of the brick if a wall is in the way.
- Controls: the step at the wall (2, 4 or 8 columns; the tick scales with it), as it thins (same pace, or the classic speed-up: the tick shortens with the formation's bricks left, to 4× at its last), sweeps by (its live bricks, so clearing its top and bottom aliens lets it sweep further and step less often, or its painted box), formation marks, and time. A readout shows the field's columns a second so far.
- In A and B the speed-up barely shows, because the fleet is the whole field, offscreen repeats included. In D a slowed front file holds up every file behind it.

Questions:
- Which design (or mix), and which step at the wall?
- Speed up as it thins (it punishes breaking bricks, as in the arcade), or keep the pace?
- Sweep by live bricks (clearing the edges slows the advance) or by the painted box?
- Should the boss throw new aliens into the formation, or join the fleet's sweep in some way?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m208-2 (gallery round 208-2, `plan/mockups-ball/r/208-2-squadrons-sizes.html`; the round's file and its gallery line are in the working tree, not committed).

What I chose:
- One design, C Squadrons, on twelve live screens: a section for each Arena Size copy (24, 28, 32, 36 rows) and a screen for each Brick Density rank. Only the screens in view run.
- Decided as given: a squadron's sweep turns at the edge of its bricks still standing (the painted-box option is gone), and its tick gets quicker as it thins, up to 1.5× at its last brick (round 1's speed-up went to 4×).
- Arena Size: as levels.md has it, the squadrons keep their columns and the length grows by the 15 columns added, so each copy adds one squadron (5, 6, 7, 8 at density 0). Each file gets taller instead of the pattern tiling down: it holds as many aliens as fit while leaving the rank's least sweep room (6, 7, 8 and 10 aliens at density 0, sweeping 14, 16, 18 and 14 squares). The tick is the step divided by the sweep room + 1, so an untouched squadron still advances 1 column a second at every size. The boss is rows × 2 columns wide, with the same HP. 36 rows goes past the 32-row ceiling in levels.md, because this level starts at 24.
- Brick Density: rank 0 is round 1 (aliens 2 bricks wide, a file every 3 columns, an alien every 6 squares, a squadron every 15 columns: 27%). Rank 1 puts the aliens half a row apart (every 5 squares) and a squadron every 13 columns (36 to 42%, depending on the size). Rank 2 has aliens 3 wide, a file every 4 columns, aliens every 5 squares, and leaves at least 9 squares of sweep room, a squadron every 16 columns (48 to 52%). At ranks 1 and 2 the squadrons are 2 and 1 columns apart, so a squadron at the wall usually waits for the one ahead and they step in close order.
- The boss (round 1's question 4): it never sweeps, as in round 1, and it throws as the game's boss does (on its own every 20 s, every 10 s below a third of its HP, and on a ball's hit at most every 5 s). A throw is the next file of aliens. It lands just in front of the moat, in the rearmost squadron's alien rows, and joins that squadron's sweep (the share for its speed-up counts it). It throws nothing if the file would not be at least a column clear of that squadron, or would land within 6 columns of the loss line or on the ball.
- Kept from round 1: the step at the wall control (2, 4 or 8; 4 by default, still not picked), formations shown, time, and a ball playing itself.

Questions:
- Does a squadron more each Arena Size copy, with taller files, read right? Or should the squadrons stay as they are and get more room to sweep (fewer steps, so a slower advance unless the tick speeds up)?
- Do the density ranks pack it the right way: rank 1's tighter aliens and squadrons, rank 2's wider aliens?
- The boss throws a file into the rearmost squadron. Keep that, or have it throw a whole new squadron?
- Which step at the wall: 2, 4 or 8 columns?
