---
id: 174
title: "Trailer: put the chapters together, with its own artifact"
status: ready
kind: explore
parent: 169
blocked_by: [170, 171, 172, 173]
---

## Original ask
See 169.

## Intent
Put the drafts of 170 to 173 together into the new main trailer, with chapter 3 held by the old chapter 3 or a gap, and give the trailer its own artifact where the user can watch it and the alternatives.

## Done when
- `tests/media/trailer/main.txt` holds the new cut from the drafts (one alternative a chapter as the default), the music thread fitted to it, and chapter 3 as the old section or a marked gap until 175.
- `tests/media/trailers.sh main` exits 0.
- A new artifact (its own, not the gallery) shows the cut, each chapter's alternatives, a list of what changed from the old trailer and what is pending (chapter 3), with Notes giving its link.

## Decided
- See 169.

## Your call
- The default alternative of each chapter, the music thread, and the artifact's layout. The teaser and gameplay cuts stay as they are.

## Pointers
- See 169, and the drafts in `tests/media/trailer/drafts/`.
- The old trailer artifact: https://claude.ai/artifact/1eXvkQmFYZdo4foW8NYmEf.

## Feedback

## Notes
