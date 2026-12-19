---
id: 174
title: "Trailer: put the chapters together, with its own artifact"
status: ready
kind: explore
parent: 169
blocked_by: [170]
---

## Original ask
See 169, and:
> 170 + other trailer tickets:
> Every step start at 0
> Set up an artifact where I can see the full trailer and see each part broken into chapters & cuts. Look at the old artifact we used where there are chapters and cuts within those chapters so that I can direct very descrete changes. I want to see all the work from seperate agents on specific chapters & cuts consolidated in one artifact.

## Intent
Put the drafts of 170 to 173 together into the new main trailer, with chapter 3 held by the old chapter 3 or a gap, and make one artifact for it. It shows the full trailer and breaks it into chapters and the cuts within them, as the old trailer artifact did, so the user can direct discrete changes to a single cut. All the work of the separate chapter agents is gathered there: every chapter's alternatives and cuts, and the questions 170 to 173 left open.

## Done when
- `tests/media/trailer/main.txt` holds the new cut from the drafts (one alternative a chapter as the default), the music thread fitted to it, and chapter 3 as the old section or a marked gap until 175. `tests/media/trailers.sh main` exits 0.
- Every rung and clip starts at 0 coins: masters from 170 to 173 that open with coins in hand are re-recorded from 0.
- One new artifact (its own, not the gallery) plays the full trailer, and lists every chapter with its cuts by id (as `4a.2`). Each cut shows its master, in-point, beats and caption and can be played alone. Every alternative from 170 to 173 is there under its chapter, beside the default. The open questions of 170 to 173 sit by the cuts they are about. Its top lists what changed from the old trailer and what is pending (chapter 3). Notes give its link.

## Decided
- See 169.
- "Every step start at 0".
- One artifact holds the work of every chapter agent, in chapters and cuts, modelled on the old trailer artifact (021's, link in Pointers).

## Your call
- The default alternative of each chapter, the music thread, and the artifact's layout. The teaser and gameplay cuts stay as they are.

## Pointers
- See 169, and the drafts in `tests/media/trailer/drafts/`.
- The old trailer artifact: https://claude.ai/artifact/1eXvkQmFYZdo4foW8NYmEf.

## Feedback

## Notes
