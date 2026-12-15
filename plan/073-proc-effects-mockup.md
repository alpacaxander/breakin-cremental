---
id: 073
title: Mockup of the on-hit procs
status: ready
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
