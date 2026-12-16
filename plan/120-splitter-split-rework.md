---
id: 120
title: Splitter Split reuses the breaking brick's mechanism
status: done
kind: build
parent: 113
blocked_by: [116]
---

## Original ask
> 12. Splitter split should be reworked to use this same mechanism / reuse code but it should be its own upgrades.

(Answer 12 in `plan/115-breaking-brick-mockup.md`'s Feedback, to "Splitter Split already leaves 2 small splitters, which is look A in blue: fold Splitter Split into this, or keep both?")

## Intent
A broken splitter that leaves small splitters (Splitter Split) does it through the same mechanism and code the breaking brick (116) uses, instead of its own. Splitter Split stays a separate upgrade, on the splitter's line.

## Done when
- Splitter Split's small splitters are made by 116's break code, with no separate path left for them.
- Splitter Split is still its own upgrade, and the breaking brick's upgrades don't affect splitters *(assumed)*.
- A rules test covers a splitter breaking into small splitters through the shared code.
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass, and the docs (`docs/design/bricks.md`, "Splitters") match.

## Decided
- Same mechanism and code as the breaking brick; its own upgrades (115's answer 12).

## Your call
- What changes for small splitters once they use the shared code: their HP and pay (the breaking brick's pieces take a proportional share of HP and pay by it), their look (seams, one hole a piece), and whether they still split balls.
- Whether Fault Lines-style extra breaks apply to splitters (115's answer 11 limits the breaking brick to plain bricks).

## Pointers
- `plan/116-breaking-brick.md` (its Notes, once built).
- `src/sim/round.gd`: Splitter Split and the small splitters (`Brick.halves`); `src/sim/brick.gd`.
- `docs/design/bricks.md`, "Splitters"; `data/upgrades/splitter_split.tres`.

## Feedback

## Notes
- Built: with Splitter Split, `Round._make` gives a splitter one whole piece with one break (`breaks`, shared with the Fracture roll), so `Round._fracture` breaks it into its two small splitters; `Brick.halves`, `Board.half`, the halves branch in `hit_brick` and the arena's own draw are gone. Rules test `_splitters` covers it; bricks.md "Splitters", art.md and architecture.md updated.
- My calls: small splitters take the shared rules as they are: each half has half its splitter's hits (a 1-hit splitter's halves take 1 hit each, a 3-hit one's 2 each, as a hit takes at most 1) and pays by its share, so the halves pay the splitter's worth once more (before, each small one paid a full hit's worth: 3 hits' worth in all for a 1-hit splitter, now 2). The cell counts one break, when its last small one goes. Look is the Fracture brick's in blue: a hairline while whole, one hole a small one. They still split balls.
- Fault Lines and Fracture don't apply to splitters (one break always; the Fracture roll stays after the splitter roll).
- Checked: `tests/run.sh test`, `boot`, `bot check` pass. Not seen in the game.
