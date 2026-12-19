---
id: 159
title: Every blue in the game becomes sky, with dim 0069aa
status: done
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
- `Palette.PLAYER` is `00cdf9`, `PLAYER_DIM` `0069aa`; palette.md's blue row (now "sky blue", lit it shows `00d2ff`) and logo row, art.md's five hex mentions, and the on-screen `00b1ff` in palette.gd and architecture.md give the new colours. palette.md's Endesga reference list already holds both and is unchanged.
- Hard-codes: nothing in `src/` or the tests outside `Palette` names the old blue. `tests/media/brand.sh` (the Discord emoji and palette sheet) still does, but it is from the purged design (Black Holes, cyan player) and stale throughout, so I left it.
- Logo: cyan unchanged. Lit sky shows `00d2ff` to the logo's `0cf1ff`; in `shots menu` the PLAY button under "BUST THE" reads as nearly the same cyan, told apart only by its fill being a button. palette.md's logo row now says so and waits on the owner (158 question 3).
- `test`, `boot` and `shots hub level fx menu` pass; the shots show sky on the web's Procs nodes, PLAY, the Shield, the paddle, splitters and the blast.
