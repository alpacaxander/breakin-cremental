---
id: 105
title: Audit the docs and propose what to purge and reorganize
status: running
kind: explore
blocked_by: [095]
---

## Original ask
> I want you to audit the current documentation. This should be a low priority ticket. The goal is to purge and reorganize documentation.

## Intent
Audit the current documentation, with the goal of purging and reorganizing it. Low priority: it waits until the ball build's tickets have finished changing the docs *(assumed: blocked on 095, the last build ticket)*.

## Done when
- The user has a list of what to delete, what to merge or move, and what is stale, with a proposed layout for `docs/`, to approve before anything is changed.

## Decided
- Low priority.

## Your call
- How to present the audit (a short report under Notes, or an artifact if a before/after layout reads better).
- What counts as purgeable: suggestions are history the code and git already record (cut designs, "what the ball build cut", pointer-only files such as `docs/design/redesign.md`), repeated facts across files, and text describing code that no longer exists.
- Whether `CLAUDE.md`'s doc list and summary are in scope *(assumed yes, since it indexes the docs)*.

## Pointers
- `docs/` (2,314 lines in `docs/*.md`, `docs/design/*.md`, `docs/business/*.md`) and `docs/business/media/`.
- `CLAUDE.md`, "Docs" section: the current index of what each doc is for.

## Feedback

## Notes
