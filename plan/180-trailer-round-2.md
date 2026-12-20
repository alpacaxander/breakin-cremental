---
id: 180
title: "Trailer round 2: put it together in the same artifact"
status: running
kind: explore
parent: 169
blocked_by: [175, 179, 181, 182]
---

## Original ask
> Put 2A in the cut.

See also 174's Feedback.

## Intent
The trailer cut takes 2a in place of 2b, and the new work of 175, 181, 182 and 179 (chapter 3, the re-recorded openings, 1a.2, chapter 8). The trailer's artifact from 174 is updated with it, in the same chapters-and-cuts layout, still with every alternative and the open questions.

## Done when
- `tests/media/trailer/main.txt` uses 2a for chapter 2, 182's 1a.2, 175's chapter 3 in the gap, 179's chapter 8, and 181's re-recorded masters. The music thread fits. `tests/media/trailers.sh main` exits 0.
- The artifact https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe is updated in place: the cut, each chapter's cuts by id and alternatives, what changed this round at the top, and the questions still open from 174 and those new from 175, 179, 181 and 182, by their cuts.

## Decided
- "Put 2A in the cut."
- See 169. Every clip starts at 0 coins (174).

## Your call
- The default alternative of chapters 3 and 8, the music thread.

## Pointers
- `plan/174-trailer-assemble.md` (Notes: how the artifact is made, the open questions), `tests/media/trailer/main.txt`, `tests/media/trailer/drafts/`.

## Feedback
> yes

## Notes
- From 181 (7e604ce): 16 masters with a volley were re-recorded and main.txt's in-points moved, but the drafts' in-points were not retimed. The alternatives in `tests/media/trailer/drafts/` need retiming against the new masters before the artifact shows them.
- From the planner: the masters of 170 to 175, 181 and 182 were recorded before 177 (Brick Density), so their maxed builds (1a.4, 4a after, 5a) show the patterns undense. 179 records on main with it. Raise it as a question in the artifact; no re-record unless the user asks.
