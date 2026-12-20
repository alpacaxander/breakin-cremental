---
id: 191
title: Trailer music remixed for the two trailers
status: running
kind: explore
parent: 169
blocked_by: [190]
---

## Original ask
> Once this is done do a quick pass on both trailers to update the music for both trailers since the music was not mixed for this kind of layout.

## Intent
A quick pass on the music of both trailers from 190. Their music threads were mixed for the one long trailer, so each trailer gets a thread mixed for its own length and chapters. The artifact shows both trailers with the new music.

## Done when
- Both trailer files have reworked music threads, and `tests/media/trailers.sh` cuts both with exit 0.
- The artifact https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe is updated in place with both re-cut trailers, and the previous mixes are in its archive.

## Decided
- A quick pass: the music only, not the cuts.

## Your call
- The stems and where they change in each trailer.

## Pointers
- The music thread's format atop `tests/media/trailer/main.txt`; `docs/audio.md` (the music and its stems).
- `plan/190-trailer-round-3.md` (Notes: the two trailer files).

## Feedback

## Notes
