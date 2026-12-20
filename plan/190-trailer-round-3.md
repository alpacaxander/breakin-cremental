---
id: 190
title: "Trailer round 3: two trailers on one page, with an archive"
status: done
kind: explore
parent: 169
blocked_by: [186, 187, 188, 189]
---

## Original ask
> 7: Remove the subtext from 7
>
> From now on keep old clips somewhere as archive / depricated in the artifact.

See also 180's Feedback. Then (2026-12-20):

> I want to split the trailer into two. One trailer, the main trailer, will be the action packed quick impression of the game. The second trailer can take a little more time and show features in a little more detail. First trailer should aim for 30-45 seconds and I am not sure about the second. Both should have the same, current, end card.
>
> Trailer 1 should use the current chapters 1, 3, 5, & 8.
> Trailer 2 should have the remaining chapters for the time being.
>
> Once the existing trailer work is done update the artifact to handle 2 trailers on a single page. Change the naming scheme to handle this type of layout and reference different trailers & chapters & cuts.

## Intent
Once 186 to 189 are in, the one trailer becomes two:
- **Trailer 1, the main trailer:** the action-packed quick impression, 30 to 45 seconds. It is today's chapters 1, 3, 5 and 8, with 186's 1a.4 and 189's boss versions, then the current end card.
- **Trailer 2:** takes a little more time and shows features in a little more detail; no target length. It is today's remaining chapters, 2, 4, 6 and 7, with 187's chapter 2a and 188's 6a.3 and 6a.4, then the same end card.

Chapter 7 loses its captions (COLUMNS, MARCH, CHECKERBOARD), and 2a has none (187).

The trailer artifact is updated in place to hold both trailers on a single page. Its naming scheme changes so a name points at a trailer, a chapter in it and a cut in that chapter. Every cut or alternative this round replaces moves to an archive section, still playable.

## Done when
- Each trailer has its own file in `tests/media/trailer/`, cut by `tests/media/trailers.sh`, which exits 0 on both. Trailer 1 runs 30 to 45 s.
- Both end on the current end card, chapter 7 and 2a carry no captions, and each file has a music thread fitted well enough to play (191 remixes them).
- The artifact https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe is updated in place, with:
  - both trailers, each with its chapters, the cuts by their new names, and the alternatives;
  - the naming scheme explained in one line at the top, with what changed this round;
  - the archive section holding the cuts replaced this round;
  - the questions still open from 180 and the new ones from 186 to 189, by their cuts.

## Decided
- Trailer 1: chapters 1, 3, 5 and 8, 30 to 45 s. Trailer 2: chapters 2, 4, 6 and 7, for now. Both end on the current end card.
- Both trailers on a single page of the existing artifact.
- No captions in chapter 7.
- The archive (169's standing rules).

## Your call
- The naming scheme.
- The second trailer's file name.
- Whether chapters are renumbered within each trailer.
- Chapter 8a's default among 189's versions, and trims to land trailer 1 in 30 to 45 s.
- The archive's layout.

## Pointers
- `plan/180-trailer-round-2.md` and `plan/174-trailer-assemble.md` (Notes: how the artifact is made).
- `tests/media/trailer/main.txt` (the cut and its format), `tests/media/trailer/drafts/`.
- `tests/media/trailers.sh`: `trailers.sh trailer <file>` cuts any trailer file; `main)` names the current one.
- `docs/business/media/README.md`.

## Feedback

## Notes
- **Done (c4207ed on branch worktree-agent-a55a307f627c9658d, cherry-picked to main):** `tests/media/trailer/main.txt` is trailer 1, new `tests/media/trailer/features.txt` is trailer 2, `tests/media/trailers.sh` has a `features)` case (`trailer_features.mp4`/`.tsv`), `docs/business/media/README.md` lists both. No new recordings.
  - T1, main: 34.0 s, 93 beats, 19 cuts, -17.1 LUFS. T1.1a the hook (186's 1a.4), T1.2a the spree, T1.3a the combo, T1.4f the climax (189's all in, the agent's pick), the end card.
  - T2, features: 32.6 s, 89 beats, 15 cuts, -19.7 LUFS (2.6 dB quieter than T1: for 191). T2.1a the loop (187's 2a), T2.2a before and after, T2.3a mechanics (188's splitter and booster), T2.4 the levels (no captions), the end card.
  - Naming: trailer.chapter version.cut, e.g. T1.4f.3; chapters renumbered within each trailer; archived cuts keep their round 2 name with R2 (R2.8a.4). Inside a trailer file the T1./T2. prefix is dropped (the music parser reads `-` as an offset). `drafts/` keep their old numbers.
  - Artifact https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe, version 1797807128-f046, read owner, retitled "Trailers, chapters and cuts": naming line, Round 3 changes with the old-to-new map, each trailer's player with chapter/cut/music lanes, every version and cut, an archive (R2.1a.4, R2.2a, R2.6a.3, R2.6a.4, R2.7 with captions, R2.8a, playing from the round 2 cut), 41 open questions by cut. 179's 8b and 8c kept as T1.4b and T1.4c.
  - Build scratch: /tmp/nix-shell.7y4Gaj/claude-1000/s/737094465336/scratchpad/r190/.
- Closed as done so 191's music pass can run, as the user asked; the open questions stay on the page for the user's review after 191.
