---
id: 015
title: The abilities colour becomes lemon
status: done
kind: build
---

## Original ask
> Add a ticket to implement the B Lemon For the color.

"The color" is the Power Brick colour from ticket 008's mockup: https://claude.ai/artifact/RG9Hky3SorUU3mv5537LDd. Option B is lemon `ffeb57`.

## Intent
The Power Brick's orange (`ff5000`) drifts toward the danger red under bloom, so it reads as locked or unavailable. Replace the abilities colour with lemon `ffeb57`, option B of ticket 008's mockup.

## Done when
- Everything drawn in the abilities colour is lemon: Power Bricks, drops, a charged ball's rim, the Zap, blasts, the HUD's ability readout and the Abilities upgrade nodes.
- Nothing that isn't an ability changed colour.
- `docs/palette.md` gives lemon as the abilities colour, and any other doc that names the old orange for abilities is updated.
- The screenshots (`tests/run.sh shots`) show the new colour and were looked at; `tests/run.sh test` passes.

## Decided
- Option B, lemon `ffeb57` (the user).
- The whole abilities colour moves, not only the brick (ticket 008).

## Your call
- The dim shade (owned node fill and wherever `ABILITY_DIM` is used). The mockup used `bf6f4a` because lemon has no readable darker shade in Endesga 64.
- Whether lemon needs any push to tell it apart from gold bricks (`ffc825`) on the same board. Check it in the screenshots and say in Notes.

## Pointers
- `plan/008-power-brick-colour.md` — the options and the mockup's Notes.
- `src/ui/palette.gd` — `ABILITY`, `ABILITY_DIM` and `lit()`.
- `docs/palette.md` — every meaning's colour and the one-colour-per-meaning rule.
- `src/level/hud.gd`, `src/level/arena.gd`, `src/level/fx/fx.gd` — where `ABILITY` is used.

## Feedback

## Notes
- **Changed:** `Palette.ABILITY` is lemon `ffeb57`, so everything drawn for abilities (Power Bricks, drops, the charged rim, the Zap, blasts, the catch, the HUD readout, the Abilities nodes) follows. Nothing else uses it. palette.md, art.md, levels.md, architecture.md, combo-effects.md, demo-release.md (the old `ability_pick.mp4` needs remaking), `tests/media/brand.sh` and the code comments now say lemon. Lit lemon shows as exactly `ffeb57` in the shots.
- **Dim (my call):** `bf6f4a`, the mockup's rust-tan. In `hub/mid_power_brick.png` the owned node's name reads on it, and the HUD's "ZAP ×0" reads as a dim warm tan.
- **Gold (my call):** no push. In `level/play_charged.png` a Power Brick beside a gold brick reads paler and greener (`ffeb57` against `ffc825`), and the legend names both.
- **Contract:** the white check failed on level 2 at the top of the bloom (0.73). The failing pixel was the Rear Paddle's grey body over a last-column Power Brick, brightened by that brick's bloom. `tests/shots/contracts.gd` now stops the cells short of the Rear Paddle, and the bricks themselves measure 0.60 at most. `tests/run.sh test` passes. The full `tests/run.sh shots` ran with this as its only error, and `shots contracts` passes after the fix.
