---
id: 014
title: Combo Reach, an upgrade that grows the paddle with the combo
status: done
kind: build
---

## Original ask
> Add a ticket to implement this but make it 1% growth per combo per copy, no cap.

Asked whether the 1% is of the base paddle:
> 014: The 1% refers to the size of the paddle including paddle size upgrades.

"This" is the Combo Reach mockup from ticket 011: https://claude.ai/artifact/4dAUiArEs6xdhWFLK7jh3v

## Intent
Build Combo Reach, a new upgrade bought in the web: while a combo runs, the paddle grows with it. Each copy owned adds 1% growth for every point of combo, and there is no ceiling, unlike the mockup's +30% per copy.

1% is a share of the paddle's length including Paddle Size, not of the base paddle. The growth is counted on that length and not on itself, so it does not compound *(assumed)*. So at combo 50 one copy adds +50% of that length and three copies add +150%.

## Done when
- A new upgrade, Combo Reach, can be bought in the upgrade web.
- In play, with N copies owned, the paddle is longer by N × combo × 1% of the paddle's length with Paddle Size while the combo runs, and back to its normal length once the combo ends.
- The growth has no ceiling of its own.
- The grown length is visible as the combo's, not Paddle Size's.
- The docs that list upgrades, their costs and the web (`docs/design/upgrades.md`, and any other doc that counts the upgrades or nodes) include it.
- `tests/run.sh test` passes, with a check that fails if the growth rule breaks.

## Decided
- Growth is 1% per point of combo per copy (the user).
- No cap on the growth (the user).
- It is an upgrade bought in the web, and the paddle's size follows the combo's (ticket 011).
- The 1% is of the paddle's length including Paddle Size (the user).

## Your call
- What happens when the paddle would be longer than the arena: the arena's height is a physical limit even with no cap on the upgrade. Pick something and say what in Notes.
- The max rank, cost and growth, and where the node sits in the web. The mockup proposed 3 copies at 300 / 1,500 / 7,500, in Arena, two steps left of the upper Combo Window (ticket 011's Notes).
- Whether it grows smoothly with every point of combo or in steps, and how it shrinks when the combo ends. The mockup's picks were the ×N steps and "burn off", but 1% per combo reads as smooth.
- How the grown part is drawn. The mockup drew it at both ends in the combo's colours.
- Whether the balance bot learns to buy it now. Ticket 013 rebalances later.

## Pointers
- `plan/011-combo-paddle-growth-mockup.md` — the mockup's Notes: name, place, price, look, and the variants that were shown.
- `src/sim/paddle.gd`, `data/upgrades/paddle_size.tres` — the paddle and how Paddle Size adds length.
- `src/sim/combo.gd` — how the combo counts and ends.
- `src/hub/web.tscn` — the upgrade web's layout and connections.
- `docs/design/upgrades.md` — categories, the web and every upgrade's cost.
- `docs/combo-effects.md`, `docs/palette.md`, `docs/art.md` — combo visuals and colours, paddle drawing.

## Feedback

## Notes
- Smooth: `Round._reach` sets the length to paddle_size × (1 + combo_reach × combo), and it snaps back to paddle_size when the combo resets (no burn-off). It runs in step 1 with the paddle's move, not on the hit: growing mid-step put balls inside the paddle (the physics fuzz caught it), and the move already lets such a ball out.
- The arena's limit: the length stops at twice the board's height, where the paddle covers the lane wherever its centre is; the upgrade itself has no cap.
- 3 copies at 300 / 1,500 / 7,500 (×5), Arena, at cells (0,-7), (0,-9), (0,-11) above the third Paddle Size: the spot left of the upper Combo Window had no free cell two steps from every node and clear of the links. Web is now 40 upgrades, 92 nodes.
- Drawn: the added length at both ends of the paddle, body in the combo's dim `8a4836` and stripe in its fire (art.md, palette.md).
- The bot buys it with no change (it takes the cheapest node on offer); the "What the bot measured" figures predate it, as upgrades.md says.
