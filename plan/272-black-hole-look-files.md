---
id: 272
title: "Black hole mockup: room for three more looks"
status: done
kind: build
parent: 255
---

## Original ask
> For the black hole, do some more iterations on the old look that include lens distortion but instead of the grid it currently uses, use something that looks more like the disk option.

(Of 264's Black hole mockup, `plan/mockups-ball/r/264-1-black-hole-looks.html`.)

## Intent
Let 273, 274 and 275 each add one look to 264's Look switch at the same time, without touching the page or each other's file.

## Done when
- The page loads `r/264-1-look-273.js`, `-274.js` and `-275.js` (or names of your choosing), each adding one look to the Look switch; a missing file adds nothing and breaks nothing.
- A look file can reuse the page's drawing of the Old look and of the Lens look's bend, so a new look can combine them (for example helpers it calls, or the Old and Lens looks themselves written in the file format).
- The five existing looks still draw as they do now.
- Notes give the file names and the format, with what a look can call.
- The page is committed with the ticket and published to the gallery alone (re-read the live version just before).

## Decided
- More iterations on the Old look, with the Lens look's distortion, bending something like the Disc look in place of the grid (Original ask); 273 to 275 make them.

## Your call
- The format, and what the page lends a look.

## Pointers
- `plan/264-black-hole-one-mockup.md` Notes: the page and its looks.
- `plan/265-cannon-one-mockup.md` Notes: the look-file format the Cannon page uses, a pattern to follow.

## Feedback
- Approved: asked for directly.

## Notes
Page updated in the gallery (`plan/mockups-ball/r/264-1-black-hole-looks.html`, version `1798418295-2489`). The five looks draw pixel for pixel as before (headless Chrome stills of each, field and Close, against the live copy); a test look combining Old, the bend and the disc rings drew with no error. The page loads three files, one each, and a missing one adds nothing: 273 `plan/mockups-ball/r/264-1-look-273.js`, 274 `-274.js`, 275 `-275.js`.

**Format:** `(window.BLACK_HOLE_LOOKS ??= []).push({id, name, about, base?, bend?, under?, hole?, brick?, open?, capture?, swallow?, copy?, exit?, close?})`. `id` unique, `name` the button, `about` the HTML beside the play. Each hook given replaces that of `base` (a built-in look, `'old'` by default; it also gives the pit's sinking ball); the rest come from `base`. Hooks, each with `S` last: `hole(h, S)` over the bricks; `under(h, S)` under the bricks, per hole, in place of Old's pull rings or Lens's grid, bent when the look bends; `brick(b, S)` the Black Hole brick; `open(h, S)`, `capture(b, h, S)`, `swallow(h, S)` (entry of a Wormhole), `copy(e, S)` (a copy leaving hole `e`), `exit(e, dir, S)` (a ball leaving `e` along `dir`), `close(h, S)` (its end). `bend: true` bends the field (walls, bricks, balls, paddle, and whatever `under` draws) as Lens does; a function `(h, S) => ({R, tw, A})` or null bends it its own way (reach, twist at the centre in radians, pull 0 to 0.9).
**What S lends:** every built-in piece by look, `S.hole(h, 'old')`, `S.close(h, 'lens')` (its ripple), `S.brick(b, L)`, `S.open`, `S.capture`, `S.swallow`, `S.copy`, `S.exit`; `S.bend(h)` the Lens bend's numbers, `S.grid()`, `S.pull(h)` Old's falling rings, `S.discRings(h)` the disc's rings without its core (with `S.nRings`, `S.ringHalf`, `S.endOf(h)` 0 to 1 over its last 0.6 s); drawing `S.rect`, `quad`, `box`, `line`, `spark`, `burst`, `ring`, `pool`, `add`, `later`, `kick`, `warp`; `S.ease`, `easeIn`, `backOut`, `clamp`, `rng`, `sqd`, `holding(h)`, `fade(b)`; `S.C` the colours, `S.REACH`, `HALF`, `HOLD`, `LIFE`, `S.G` the state (`holes`, `balls`, `clock`) and `S.clock`. A hole `h` has `x`, `y`, `t`, `life`, `spin`, `flash`, `feed`, `pt` (last beat), `ang[]`, `born[]` (the disc's rings); a look may keep its own fields on it.
Check with `?look=<id>&t=2.6&hit=1&bh=3&worm=2&seed=7`; each file goes to the gallery with publish_files under `r/` beside the page.
