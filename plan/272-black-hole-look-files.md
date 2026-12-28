---
id: 272
title: "Black hole mockup: room for three more looks"
status: running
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
