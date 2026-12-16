---
id: 122
title: Docs: one home for each fact, and the new layout
status: done
kind: build
blocked_by: [121]
---

## Original ask
> I want you to audit the current documentation. This should be a low priority ticket. The goal is to purge and reorganize documentation.

> Lean toward deleting for all of these. Split to separate tickets as needed.

## Intent
The second half of 105's follow-up: each fact stated in several docs is kept in one, the others link to it or drop it, and the docs take 105's proposed layout.

## Done when
- Each row of 105's Notes, section 3 ("Merge or move") has one home, as the table gives it, and the other places link to it or say nothing.
- The docs match 105's section 4 layout, apart from what 121 already did.
- The onboarding hints (the O-list and its cut line) live in one place.
- `CLAUDE.md`'s Docs list matches the files and what each holds.
- No doc links to a moved or removed section.

## Decided
- Lean toward deleting: where a fact is repeated, the copy goes (105's answer).

## Your call
- Whether onboarding goes into `design.md` (105's proposal) or its own `docs/design/onboarding.md` (the planner's suggestion when explaining question 4; the user's answer did not pick).

## Pointers
- `plan/105-docs-audit.md`, Notes: sections 3 and 4.
- `plan/121-docs-fix-and-delete.md`, Notes (once done).

## Feedback

## Notes

- Each of 105's section 3 rows has one home: design.md's Key mechanics is one line each with a link and no numbers, and names the four categories; the HP and boss numbers live only in levels.md's table (bricks.md keeps the formula, architecture.md names the fields, overview.md links); the upgrade screen section left upgrades.md (art.md already held all of it); art.md's Summary keeps the buttons' look and links overview.md for which show; the save's rules are in overview.md (the "turned into another" refund rule moved there), the file format in architecture.md, one link from upgrades.md and design.md; the combo numbers moved into design.md's open question 2, and upgrades.md's other open questions that repeated design.md's went.
- Also cut as repeats: bricks.md's splitter, shove and Fracture upgrade tables and the procs table's Upgrades column (upgrades.md lists them), demo-release.md's "loop is complete" status line and design.md's "Status: WIP".
- My call: onboarding went into design.md, Onboarding (105's proposal: one file fewer, and the hints are design). The O-list, "What the game already says" and the cut line moved whole; "Rules for every hint" folded into the section's opening paragraph. demo-release.md items 9 and 14 link it.
- CLAUDE.md's Docs list is updated. `tests/run.sh test` passes; a link and anchor check over docs/ and CLAUDE.md finds nothing broken.
