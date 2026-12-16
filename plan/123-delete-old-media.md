---
id: 123
title: Delete the committed media from before the redesign
status: done
kind: build
blocked_by: []
---

## Original ask
> Lean toward deleting for all of these. Split to separate tickets as needed.

(The answer to 105's question 3: "The committed media from before the redesign: delete the root batch and the four that show cut mechanics now, and the rest at item 27's re-record? Or all of it now?")

## Intent
Every committed picture and clip in `docs/business/media/` that shows the game from before the redesign is deleted now, not at the re-record.

## Done when
- No committed file in `docs/business/media/` shows the pre-redesign game; 105 counted about 50 MB, among them the root batch (five PNGs, `clip.gif`, `clip.mp4`) and `gif/black_hole`, `wormhole`, `splitter` and `screenshots/03_setup`.
- Nothing left links to a deleted file (`docs/business/media/index.html`, `README.md`, `docs/demo-release.md`, the store-kit).
- Notes list what went and what stayed, and why each kept file is current.

## Decided
- All of it now (105's answer: "Lean toward deleting for all of these").

## Your call
- Which files are from before the redesign, where the name doesn't say (git dates, what they show).

## Pointers
- `plan/105-docs-audit.md`, Notes, section 2, the media item.
- `docs/business/media/` (`README.md`, `index.html`); `docs/demo-release.md` item 27.

## Feedback

## Notes
- Deleted 52 committed files (about 49 MB): the root batch (five PNGs, `clip.gif`, `clip.mp4`), all six GIFs, all ten screenshots, `brand/4k/*`, `brand/capsule/*` (13), the ten capsules and banners in `brand/logo/` (cut from the 4K frames), `brand/palette.png` (the old palette: timer, placeables, HP colours) and `brand/emoji/black_hole.png` (a cut mechanic). All dated 2026-12-03 except the logo capsules (12-11), which carry the 12-03 frames.
- Kept, as they show no game field: the icons (`icon.svg`'s K, 12-11, still the export icon), the ball, brick, coin and combo emoji (script-drawn glyphs of things still in the game), `brand/logo/avatar_1000.png` and `library_logo_1280x720.png` (the logo alone), and `render/logo/*` (the menu logo, 12-11).
- README's GIF, screenshot and brand sections now say what was deleted and how each comes back at item 27; demo-release.md items 27 and the 720p question updated; gallery.mjs drops its first-batch group; brand.sh's usage says the 4K frames need `render` first. `index.html` (git-ignored) regenerated.
- Left for the re-record: `brand.sh` still draws the `black_hole` emoji and the old palette sheet (noted in the README).
