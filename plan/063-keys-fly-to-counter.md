---
id: 063
title: The dead boss drops its keys, which fly to a key counter in the top bar
status: running
kind: build
parent: 027
blocked_by: [062]
---

## Original ask
> 2. The coins don't feel as connected to the goal of the level anymore because passing the level is related to the boss, not a high score. [...] This might be resolved by giving all resource gain an animation / system. For example, bosses dropping keys which have an animation much like the combo moving coins into inventory.

> Good, except no traveleing resources when you spend it. That is too much.

> 59: Option A

## Intent
Build mockup 059 round 1's variant A. During play the top bar shows a key counter, left of the coins. When the boss dies, its keys pop out of it, hang briefly and fly one by one to the key counter, which swells and bursts squares as each lands, the way the combo's cash-out lands on the coins. The boss's lump sum flies to the coins after the cash-out lands. Nothing travels when a resource is spent.

## Done when
- The play screen's top bar shows the key balance left of the coins at all times.
- A boss kill that pays keys (a first kill) shows the keys popping out of the boss and flying one by one into that counter, which counts up as each lands.
- The boss's lump sum is shown at the boss and flies to the coins after the cash-out lands.
- `tests/run.sh shots` shows the bar with the key counter and a key in flight.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Variant A of `plan/mockups/r/059-1-earned-travel.html`: key counter always in the bar, left of the coins; keys pop out, hang about 0.4 s and fly one by one.
- Keys are violet, matching the boss.
- Nothing travels when coins or keys are spent.

## Your call
- Coins from single hits: the mockup's default was lump sums only (the cash-out and the boss's lump sum), since a hit's coins already arrive with the cash-out. The user didn't pick the toggle that shows the other way; keep the default.
- The key number's colour: violet is about 3:1 against the background, under the 7:1 text needs. The mockup suggested the number in primary text with a violet glyph. The palette's wider rework (060) is undecided, so change only what keys need.
- How the Summary shows keys, if it changes.

## Pointers
- `plan/mockups/r/059-1-earned-travel.html`: the mockup; `plan/059-earned-resources-travel-mockup.md` Notes describe it.
- `docs/combo-effects.md`: the cash-out, whose flight is the model.
- `src/level/hud.gd`: the top bar (052 built it).
- `src/level/fx/fx.gd`: the cash-out's flight.
- `docs/design/redesign.md`: "Pay and keys", Decided entry 044 (the lump sum).
- `docs/palette.md`, `src/ui/palette.gd`: keys are listed under gold today.

## Feedback

## Notes
