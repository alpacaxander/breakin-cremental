---
id: 159
title: Every blue in the game becomes sky, with dim 0069aa
status: ready
kind: build
parent: 133
---

## Original ask
> Give me another mockup to change all the blue in game to this sky color.

> Do the Sky blue with dim 0069aa. Mark implementation as ready.

## Intent
The player's blue becomes sky everywhere it's used: lit `0098dc` becomes `00cdf9`, and dim `00396d` becomes `0069aa`, as 158's mockup showed.

## Done when
- `Palette.PLAYER` is `00cdf9` and `Palette.PLAYER_DIM` is `0069aa`, and every use of the player's blue shows it.
- `docs/palette.md` (the blue row, the colour list, the logo's cyan row) and any other doc naming the old hex give the new colours.
- `tests/run.sh test` and `boot` pass, and `tests/run.sh shots hub level fx menu` show the sky.

## Decided
- Lit `00cdf9`, dim `0069aa` (158).

## Your call
- Whether anything outside `Palette.PLAYER`/`PLAYER_DIM` hard-codes the old blue.
- The logo's cyan stays as it is *(assumed: the user left 158's question about it open)*. Notes say how near the menu's PLAY button now sits to it.

## Pointers
- `plan/158-sky-blue-mockup.md` (Notes: how the mockup's shots were made, and what sky makes hard to tell apart), `plan/mockups-ball/r/158-1-sky-blue.html`.
- `src/ui/palette.gd` (`PLAYER`, `PLAYER_DIM`), `docs/palette.md`, `docs/art.md`.

## Feedback

## Notes
