---
id: 059
title: Mockup of earned coins and keys flying to their counters
status: ready
kind: explore
parent: 046
---

## Original ask
> 2. The coins don't feel as connected to the goal of the level anymore because passing the level is related to the boss, not a high score. [...] This might be resolved by giving all resource gain an animation / system. For example, bosses dropping keys which have an animation much like the combo moving coins into inventory.

> Good, except no traveleing resources when you spend it. That is too much.

(Claude had suggested every resource physically travel both to where it is counted and to where it is spent.)

## Intent
Coins no longer feel tied to the level's goal. Every resource the player earns should be seen arriving: the boss drops its keys, which fly to a key counter the way the combo's cash-out moves coins into the coin counter. The mockup shows how each gain during a round reaches its counter. Spending shows no travel.

## Done when
- A round in the mockups artifact shows, animated and repeatable: the boss dying and dropping its keys, which fly to a key counter; and coins arriving at the coin counter from every source they come from in a round.
- A few variants where the choice is open, labelled A, B, C.
- Notes say what each variant does and the questions for the user.

## Decided
- Earned resources are animated into their counter. Keys drop from the boss and fly, like the combo's cash-out squares fly to the coins.
- Nothing travels when a resource is spent.
- Keys are violet, matching the boss.
- Enemies and a third currency are out of scope (after the demo).

## Your call
- Where the key counter sits during play: 052's top bar holds only pause, combo and coins.
- Whether coins from a plain hit or break also travel, or only lump sums (the cash-out, the boss's lump sum).
- How the Summary shows what was earned, if it changes.

## Pointers
- `docs/combo-effects.md`: the cash-out, whose flying squares are the model.
- `src/level/fx/fx.gd`, `src/level/hud.gd`: today's cash-out and counters.
- `docs/design/redesign.md`: "Pay and keys", and Decided entry 044 (the boss's lump sum).
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen to draw on.

## Feedback

## Notes
