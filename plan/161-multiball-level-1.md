---
id: 161
title: Multiball's first rank at 1,000, in late level 1 phase 2
status: done
kind: build
parent: 133
---

## Original ask
> First rank of multiball should be late phase 2 of level 1. How much do you think it should cost based on other upgrades in this phase?

> Ok, make rank 1 1000.

## Intent
Multiball's first rank costs 1,000 coins (it was 2,500), so it is bought late in level 1's phase 2, after the Guide it hangs off.

## Done when
- `data/upgrades/multiball.tres` starts at 1,000, and `docs/design/upgrades.md` gives the new price and its level 1 phase 2 place.
- `src/debug/phases.gd` holds Multiball's first copy in level 1 phase 2 (after the Guide), not level 2, and the Admin presets and contracts still pass.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- 1,000 coins for the first rank. Its growth stays ×8, so the second costs 8,000 *(assumed: the user set only rank 1)*.
- No balance pass (145's Feedback): the phase table is edited by hand, as 149 did.

## Your call

## Pointers
- `data/upgrades/multiball.tres`, `data/upgrades/guide.tres`, `src/hub/web.tscn` (Multiball off the Guide), `src/debug/phases.gd`.
- `docs/design/upgrades.md`.

## Feedback

## Notes
- `multiball.tres` starts at 1,000 (growth ×8 kept: 8,000, 64,000 … 32,768,000); the two tests that pin its price (`state.gd`, `play_hub_menu.gd`) follow.
- `phases.gd`: the Guide and Multiball's first copy moved from level 2 phase 2 to the end of level 1 phase 2, Guide first; level 3 phase 1's Multiball is now the second copy. The Guide moved too, since Multiball hangs off it and it was still in level 2 (the docs already put it at "1, late").
- `upgrades.md`: the mechanics table moves Multiball to "1, late phase 2", the level 1 and 2 lines and the Phases paragraph say so, the full table has the new prices.
- `test`, `boot` and `bot check` pass (contracts covers the presets).
