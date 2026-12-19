---
id: 166
title: The brand stills in sky, before and after, for approval
status: ready
kind: explore
parent: 133
---

## Original ask
> 2. Queue it up but make sure there is a validation where you show me the before and after of the brand for me to approve.

## Intent
`tests/media/brand.sh` still draws the old blue and the cut placeables. Show the brand stills as they are now and as they would be with 159's sky (`00cdf9`, dim `0069aa`) and today's meanings, side by side, so the user can approve before anything is committed.

## Done when
- A gallery round (`plan/mockups-ball/r/166-1-*.html`, linked from the index) shows each brand still before and after: the icon, the emoji, the palette sheet, the capsules and the logo set.
- Nothing in the repo changes but the gallery: the "after" is made in a scratch worktree or copy, and Notes give the exact changes to brand.sh for 167 to apply.

## Decided
- Sky `00cdf9`, dim `0069aa` (159). The logo's cyan stays (the user: "Keep").

## Your call
- What replaces the placeables' rows and the Black Hole emoji.

## Pointers
- `tests/media/brand.sh` (lines naming `0098dc`/`00396d`, the palette sheet's rows, the `black_hole` emoji), `docs/business/media/brand/`, `docs/business/media/README.md`.
- `docs/palette.md` (the meanings now), `src/ui/palette.gd`.
- Render only with `tests/run.sh render` and the brand script (xvfb); never run Godot with a display.

## Feedback

## Notes
