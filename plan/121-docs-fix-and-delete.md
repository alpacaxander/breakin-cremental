---
id: 121
title: Docs: fix what is wrong and delete the history
status: done
kind: build
blocked_by: []
---

## Original ask
> I want you to audit the current documentation. This should be a low priority ticket. The goal is to purge and reorganize documentation.

> Lean toward deleting for all of these. Split to separate tickets as needed.

(The second is the answer to 105's five questions.)

## Intent
The first half of 105's follow-up: every fact 105 found wrong is fixed, and what it marked for deletion is gone. Moving facts to one home is 122.

## Done when
- Each row of 105's Notes, section 1 ("Wrong today") is true again, checked against the code at the time of the fix, not copied from the table (108 to 112 changed counts since: 35 upgrades now, Spare Ball cut).
- Section 2 ("Delete") is done: `docs/design/redesign.md` and `docs/combo-effects.md` are gone, J (the combo fire) is described in `art.md`, and the code comments that cited combo-effects' letter ids point at `art.md`; the cut history, provenance notes, pre-redesign mockup links, "Build order" and the cut onboarding items are gone; the store-kit drafts that pitch the retired hook and its numbers table are deleted.
- `CLAUDE.md` names no deleted file, and its intro states the build's state in a short paragraph.
- No doc links to a deleted file or section.
- `tests/run.sh test` passes (code comments changed).

## Decided
- Delete rather than keep, wherever 105 offered the choice (its answer: "Lean toward deleting for all of these").
- Delete `combo-effects.md`, moving J into `art.md` and repointing the comments (question 1).
- Delete the store-kit drafts now (question 2).
- Docs only; the old media is 123 and the code leftovers 124 (question 5).

## Your call
- What one line, if any, keeps the record where 105 suggested keeping one (the cuts, provenance, the old mockups).

## Pointers
- `plan/105-docs-audit.md`, Notes: sections 1 and 2.
- `docs/`, `CLAUDE.md`; the comments citing combo-effects ids are in `src/level/hud.gd`, `src/level/level.gd`, `src/level/fx/fx.gd`, `src/level/fx/fire.gd` and `tests/cases/level.gd` (105's list; grep for the rest).

## Feedback
- On CLAUDE.md now saying to find out which is wrong where the code and docs disagree, instead of "the docs are the target": "Claude.md keep 'find out which is wrong'"

## Notes

- Fixed every "Wrong today" row against the code as it is now (38 upgrades on 38 nodes, Spare Ball gone, Shove a brick): CLAUDE.md, design.md, architecture.md (categories, the level fields, the contracts paragraph, `ball_added`), art.md (intro, 38 nodes), demo-release.md (intro, items 9, 13, 14, cut line), devtools.md item 32 (4 keys), release-and-marketing.md.
- Deleted `design/redesign.md` and `combo-effects.md`; the combo fire is a "Combo fire" row in art.md's Effects, and the code and test comments that cited combo-effects' letters now cite art.md (or just name the effect). Cut history, provenance, the pre-redesign mockup links, "Build order" (its "Class names are global" kept under File layout), O4, O6, O7, O11, O12 and the Pierce and Catch hint are gone; store-kit's numbers table, short descriptions, About text and email body are gone, with a line saying they are still to be written.
- My call on the records kept: one line each. Cuts: `Progress.GONE` (upgrades.md, Rules). Provenance: design.md's "Where it stands" keeps its 072 line. Old mockups: one line in art.md's "behind the docs" list. The redesign spec's git refs went into CLAUDE.md's History, beside the purge's.
- CLAUDE.md's intro is now a short "what is built" paragraph and says to find out which is wrong where code and docs disagree, since the docs are no longer ahead of the code. `tests/run.sh test` passes; a link and anchor check over docs/ and CLAUDE.md finds nothing broken.
