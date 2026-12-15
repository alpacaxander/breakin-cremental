---
id: 073
title: Mockup of the on-hit procs
status: done
kind: explore
parent: 070
blocked_by: [071]
---

## Original ask
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

## Intent
Each proc of the ball build (070's Intent) needs a look that reads as its own thing at play size: Explosion, Chain Lightning, Frag, Burn, Crit and Echo. The mockup animates each on its own in a slice of the arena, so the user can pick a look for each.

## Done when
- A round in the gallery shows each of the six procs, animated, in a slice of a field at the game's zoom, with a few variants where the look is open.
- Explosion starts from today's blast effect and says what changes, if anything.
- Frag shards can't be mistaken for the ball.
- Crit and Echo read without numbers.
- Notes list the hue each proc takes and the questions for the user.

## Decided
- See 070's Decided: no damage numbers; the hole shows the percent of HP lost.

## Your call
- The hues, within 060's decisions so far (blue for "good for the player"; amber, orange, red for the heat; danger red; violet for the boss). Say where a proc's hue clashes with something.
- How a burning brick looks while it burns, and how Burn spreads.
- Whether lightning is drawn as squares and stepped lines or otherwise, given the rule of no circles.

## Pointers
- `docs/art.md`: "Effects" (the blast, the Zap, the combo's heat) and "Rules".
- `docs/palette.md`, `plan/mockups/r/060-2-red-bricks.html`: the palette and its open collapse.
- `src/level/fx/fx.gd`: today's blast and Zap effects and their numbers.
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen.

## Feedback
> 73: Explosion C; Chain lightning Show me more versions of C with varying levels of intensity and different variations; Frag C; Burn C; Crit A; Scrap Echo.

Round 2: Chain Lightning only, more versions of C (the jagged zigzag in blue) at varying intensity and with different variations. The other procs are settled: Explosion C, Frag C, Burn C, Crit A; Echo is scrapped.


On round 2:
> Can you update the mockup to alloy toggling / interchanging these variables?

Round 3: one Chain Lightning panel (or a few side by side) where each of round 2's variables can be set and combined freely: intensity, shape, motion add-ons, jump timing (0.06 s or 0.15 s), where the first bolt starts and how far it reaches, and Storm on or off.


On round 3:
> 73: Round 1; wide; pixel; centre; flicker on; forked on; linger off; jump 0.15s; from brick hit; reach 90-200; jumps is an upgrade; storm could be an upgrade later.

## Notes
Round 1 (`plan/mockups-ball/r/073-1-procs.html`): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m073-1

17 looping panels, each a 400 × 304 px slice of the field (21 columns by 4 brick rows) at level 2's zoom (1.1875; level 1 draws them 1.33 times bigger, level 3 at 0.8). Bloom is faked by two blurred copies of the lit shapes. Switches: speed 1× or ¼×, and plain bricks magenta or coral (060's open red). Field bricks start whole, so every hole on screen is the proc's.

- **Explosion.** A is today's blast to the numbers in `fx.gd` (rings 96 and 160, light pool, 24 squares, shake 0.55, 0.05 s freeze, flash). B is what I'd change for a proc that fires often: the same shapes with no freeze and no flash, the pool at half (12%), 14 squares and shake 0.25. C is B in blue. Each panel chains three blasts 0.15 s apart (a brick a blast breaks rolls another), to show the frequency.
- **Chain Lightning.** Drawn as lines with square corners and an 8-unit square node at each brick, never a circle. It jumps 4 times to bricks 40 to 120 units away, 0.06 s a jump, not the chain's 0.15 s, since slower jumps read as separate zaps. A is stepped, running along the grid's axes with a jog at each step, in blue; B is the same in lemon (today's Zap); C is a jagged zigzag in blue.
- **Frag.** A broken brick throws 5 needles (2 × 9 units, turned along their way, 450 units/s, up to 260) that hit the first brick they meet. They can't be mistaken for the ball: thin, coloured and turned, where the ball is a white 12-unit square. A is lemon with a short tail, B the brick's colour with a dark rim (the hardest to see), and C blue with a tail. In a dense field the shards hit the next brick point-blank and barely show, so this field is sparser.
- **Burn.** A brick burns for 2.1 s, taking 1 damage every 0.4 s, so its hole grows in steps. When it breaks, 3 embers arc to each brick beside it (up, down, left, right) and those catch 0.15 s later. In A and B the burning brick's rim flickers in the burn's hue and embers rise off it; A is orange and B green. In C (smoulder, orange) only the hole's edge glows and each tick spits sparks out of the hole.
- **Crit.** Each panel shows a plain hit first, then a crit for 4 times the damage, whose hole jumps. A (Heavy) adds no hue: the ball swells to 22 units for an instant (white, but it is the ball's own body), the brick swells 14 units, 16 chips fly twice as far, with a 0.06 s freeze, a shake and a flash. B (Slash) adds a lemon cut across the brick; C (Lock) has four lemon corner brackets snap onto it.
- **Echo.** The hit lands again 0.12 s later: a second swell, a second set of chips and a second step of the hole. A (Ghost) leaves a hollow blue square the ball's size where it struck, which strikes again; B (Double) gives the second hit blue chips and a blue outline growing off the brick.

Hues and clashes:
- Explosion: lemon. Cutting the powers (070) frees lemon, so it can be the procs' hue. 060 proposed moving it to blue, and blue (C) would make every proc a "good effect" in one hue.
- Lightning: blue. It sits near the player's cyan but reads apart from it at this size.
- Frag: lemon or blue.
- Burn: orange is the combo's middle stop, so a burn reads as combo heat, and on coral bricks it all but vanishes. Green is free once Knockback goes and stays apart from everything, but reads as poison.
- Crit: no hue of its own in A; lemon in B and C.
- Echo: blue.

Questions:
1. Explosion: today's (A), lighter (B) or lighter in blue (C)?
2. The procs' hue: lemon for all of them, blue for all of them, or a hue each as listed?
3. Lightning: stepped or jagged? And does it jump at 0.06 s, or at the chain's 0.15 s like everything else?
4. Frag: which needle (A, B or C)?
5. Burn: embers or smoulder, and orange (the heat's clash) or green?
6. Crit: Heavy, Slash or Lock? Heavy breaks no colour rule, but it grows the ball itself.
7. Echo: Ghost or Double?
8. Next round: show them together in a crowded late field, to check they still read apart when they overlap?

Round 2 (`plan/mockups-ball/r/073-2-lightning.html`): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m073-2

Chain Lightning only: 15 panels of round 1's C, a jagged zigzag in blue (`0098dc`), in the same field and switches as round 1. Every panel uses one seed, so the bolts take the same path in each and only the look differs. The kinks now swing to alternate sides, so each bolt zigzags rather than wanders. C2 is round 1's C to these numbers: 4 jumps, 0.06 s a jump, 2 units wide, 5 kinks swinging up to 9 units, an 8-unit node, fading over 0.3 s.

- **Intensity.** C1 Faint: 1.25 wide, 3 jumps, a 4-unit node, 0.2 s, no shake. C2 Round 1's C. C3 Bright: 3 wide on a dim blue (`00396d`) band, more bloom, a 10-unit node, more shake. C4 Heavy: 4.5 wide on the band, 5 jumps, with the Zap's 0.035 s freeze and a flash on the first jump. No lit colour is paler than blue, because a pale core would show as white, and white is the ball's.
- **Shape.** C5 Fine kinks: 9 kinks swinging 5 units. C6 Wide kinks: 3 kinks swinging 16 units. C7 Pixel: the zigzag drawn as squares on a 2-unit grid. C8 Edge to edge: each bolt runs from brick edge to brick edge, so it never crosses a brick's face (it shows only in the gaps).
- **Motion.** C9 Flicker: each bolt re-jags every 0.035 s while it lives. C10 Forked: short branches that end in the air off its kinks. C11 Linger: the whole chain stays lit and fades as one 0.35 s after its last jump.
- **Chain.** C12 Storm: each jump splits to 2 bricks, 3 generations, with some forks (up to 14 bricks). C13 At the chain's beat: 0.15 s a jump (round 1's question 3). C14 From the ball: the first bolt leaps from the ball where it struck, not from the brick it hit. C15 Long reach: jumps to bricks 90 to 200 units away, not 40 to 120.

The knobs mix freely (Bright with Flicker and Linger, say); the panels show one change each, apart from Heavy and Storm.

Questions:
1. Which intensity is the base look: C1, C2, C3 or C4? Or should it grow with the upgrade's rank (Faint at rank 1, up to Heavy at the top)?
2. Which shape: plain (C2), fine kinks, wide kinks, pixel or edge to edge?
3. Which of Flicker, Forked and Linger, if any, go on top?
4. A jump every 0.06 s (C2) or every 0.15 s like the rest of the chain (C13)?
5. Does the first bolt leave from the brick hit (C2) or from the ball (C14)? And how far does it reach: 40 to 120 units (C2) or 90 to 200 (C15)?
6. Is Storm (splitting) a late node of its own, or not wanted?

Round 3 (`plan/mockups-ball/r/073-3-lightning-toggles.html`): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m073-3

Two panels, A and B, side by side, in round 2's field and seed, so both bolts take the same path and only the look differs. Each has its own knobs, and every knob mixes with every other; a change restarts that panel's loop at once, and a line under each panel spells out its mix (quote it back as your pick). A starts at round 2's C2; B at Bright with Flicker and Linger, the mix round 2's notes named. The page switches are speed, brick hue and Game size (the slice at the game's own pixels, the default) or Large (stretched to the column, to look closely).

The knobs, all round 2's numbers:
- **Intensity:** Faint, Round 1, Bright, Heavy. It sets width, life, node size, the dim band, shake, and Heavy's freeze and flash. It no longer sets the jump count (its own knob now), and it scales the kinks' swing (0.7× Faint, 1.1× Bright, 1.3× Heavy) on top of the Kinks knob.
- **Kinks:** Plain (5 swinging 9), Fine (9 swinging 5), Wide (3 swinging 16).
- **Drawn:** Lines or Pixel; **Ends:** Centre or Edge to edge (with edge, the node shrinks to 4 units at most). Round 2 made Pixel and Edge to edge shapes of their own; here they stack on any kinks.
- **Flicker, Forked, Linger:** each on or off.
- **A jump:** 0.06 s or 0.15 s. **From:** the brick hit or the ball. **Reach:** 40 to 120 or 90 to 200 units.
- **Jumps:** 3, 4 or 5. **Storm:** on splits each jump to 2 bricks. Round 2's Storm also set 3 jumps, forks and a wider line; here those are the other knobs. With 5 jumps it can reach every brick in range.

Questions: the same as round 2's, answered by a mix:
1. Which mix is the base look? Paste the line under the panel.
2. Should the look grow with the upgrade's rank (say Faint at rank 1 to Heavy at the top), and if so which knobs change with rank?
3. Is Storm a late node of its own, or not wanted?
