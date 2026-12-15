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

## Notes
