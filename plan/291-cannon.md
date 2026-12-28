---
id: 291
title: The Cannon behind the paddle, with the layout moved in for good
status: done
kind: build
parent: 288
cleanup: simplify
---

## Original ask
> Now for how the cannon should work: An upgrade which extra ranks increase the number of cannons arround. They are always float behind the paddle. This means you need to move the paddle and the end line, return lane, shields etc up. The cannons fire if the paddle is hit while the paddle is near the cannon. The bob should be slower and generally follow the paddle with some randomness and some bounce when colliding into each other. Use bob + breech + rail design. The gap at the front of the cannon should be transparent (right now it looks just black) An upgrade to allow the cannon to trigger frag as well. Cannon scales its damage with the base damage like anything else and has no upgrades to increase its damage. It does have an upgrade to increase its piercing.

> Behind the shield / Near is based on the size of the paddle. If the cannon is behind the paddle. / A fraction of th balls damage. / The breach design with the shot as a rail and the movement of bobbing as described.

> For the cannon there is a 'round 2' preset. Add another preset for my current favarite values: 1.3 1 200 60 1 40 0 1.5 0.015 0.1 0.3

> The cannon I like lag at 0.6 and delay at 0.5. Add it to favorite

> Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete.

And on whether the layout move applies only while Cannon is owned: "Always".

## Intent
Build 279's Cannon in the game: each rank adds a Breech cannon floating behind the Shield, moving with the owner's Favourite settings. When the paddle is hit, every cannon behind the paddle's length fires a Rail along its aim for a fraction of the ball's damage. To make room, the paddle, the loss line, the Return Lane and the Shield move in on every level, always.

## Done when
- The paddle, the loss line, the Return Lane and the Shield sit further in on every level whether or not Cannon is owned, with room behind the Shield for the cannons.
- Each Cannon rank adds a cannon; they move as 279 round 4's Favourite preset does (follow, wander, float, bounce off each other and the walls, lean, the far cannons' lag and delay).
- A paddle hit fires each cannon then behind the paddle's length: a Rail along its aim that deals a fraction of the ball's damage and pierces. Pierce raises the pierce; Cannon Frag loads each shot with Frag as a ball is loaded.
- The look is the Breech with the bore's front gap see-through, the shot the Rail; the sound has a firing cue.
- Cannon, Pierce and Cannon Frag exist as resource files with placeholder prices, buyable from the Admin panel; 294 puts them on the web.
- `docs/design/physics.md`, `docs/design/levels.md`, `docs/design/bricks.md`, `docs/design/upgrades.md`, `docs/art.md` and `docs/audio.md` describe it; `tests/run.sh test` and `tests/run.sh bot check` pass, and `tests/run.sh shots` shows the new layout.

## Decided
- All of the Original ask, which 279 mocked up and the owner closed.
- The layout move applies always.
- The movement is 279 round 4's Favourite: Follow 1.3, Damping 1, Max speed 200, Spread 60, Wander 1, Float 40, Nudge 0, Bounce 1.5, Lean 0.015, Rock 0.1, Max tilt 0.3, Lag 0.6, Delay 0.5, Speed falloff 0 (279 Notes give each one's meaning).
- Damage is a fraction of the ball's damage, with no damage upgrade. Three upgrades: Cannon (ranks add cannons), Pierce, Cannon Frag.

## Your call
- How the move is paid for: 5 fewer columns, or a smaller zoom (279 Notes, "What the layout move costs").
- 279's open numbers: the cannon's size (64 × 12 or smaller, moving everything less), 50% of the ball's damage, pierce 2 +1 a rank, 5 cannon ranks, whether reach grows, whether the Rail bounces off the top and bottom walls or stops. Start from the mockup's.
- How the moved layout affects the pacing; the balance pass (296) retunes it.

## Pointers
- `plan/279-cannon-behind-paddle.md` (design, Notes, the Favourite values) and `plan/mockups-ball/r/279-4-cannon-lag.html` (the Favourite preset); `r/279-3-cannon-tune.html` (the sliders).
- `docs/design/physics.md` (paddle, Return Lane, Shield), `docs/design/levels.md` (the loss line, "Arena size"), `docs/art.md` (the arena's pixel layout), `data/balance.tres`.

## Feedback

## Notes
- Built: `paddle_inset` 18 -> 98 and Return Lane 80 -> 160 on every level, paid with 5 columns (the loss line moves 5 in; zoom and frame unchanged), so each level's boss reaches the line 5 s sooner (36/52/68 s); 296 retunes. Cannons float on round 4 Favourite in `Round` ("THE CANNON", own RNG so owning them changes no other draw; Nudge and Speed falloff are 0 and left out), fire on a paddle hit when within half the paddle's length of its middle, nearest first 0.04 s apart.
- Your call: Breech 64 x 12 at 40 units from the edge (drift 8); 50% of ball damage (no crit, a proc hit: pays, combos, sets off explosives); Pierce 2 +1 a rank (3 ranks), 5 Cannon ranks, reach does not grow; the Rail bounces off top/bottom walls (up to 4) and stops at the back wall; Cannon Frag throws Frag's charges' shards from the first bricks hit. Prices 40,000 x3 / 60,000 x3 / 200,000.
- Also: Admin's `_set_rank` ranks off-web upgrades (it crashed on 290's Black hole ones too); fuzz_physics' splitter model now skips splits when balls are at MAX_BALLS (a gap the new draws surfaced) and `_rates` leaves cannons out (they float step by step, TICK RATE notes it).
