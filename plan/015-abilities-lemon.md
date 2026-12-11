---
id: 015
title: The abilities colour becomes lemon
status: running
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
