---
id: 191
title: Trailer music remixed for the two trailers
status: done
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

> Mark all outstanding needs input tickets / mockups as done.

## Notes
- **Built (aaeb38c on branch worktree-agent-adeed2a63e7643bfa, cherry-picked to main):** both threads remixed; both put a change on the first beat of Checkerboard's Push section (beat 64, 23.4 s). New optional `gain <dB>` line in the trailer format (header of main.txt; applied before the limiter in trailers.sh); features.txt uses `gain 1.9`.
  - T1: -17.2 LUFS, -4.6 dBTP. bd from the first frame, a layer per hook cut (bhd, bhdl, bhdl1), heat 2 mid-spree, heat 3 on the combo, all four on the x42 cash-out; breaks to bed and drums as the boss walks on (T1.4f.2, 21.2 s), all back on Push (23.4 s, 2 beats into T1.4f.3); bed under the card.
  - T2: -17.1 LUFS (was -19.7), -2.9 dBTP. bhd under the loop, lead on the blasts, heat 1 on their combo, lead and heat out for Summary and buy, back for the launch; the wipe on bhd, lead on Gate 2 (beat 32), two heat layers on the "after"; mechanics add a heat layer at a time; the levels get all four from Push; bed under the card.
  - Artifact version 1797807618-255f (read owner): new videos and music lanes, a "Music (191)" row, previous mixes archived as R3.T1 and R3.T2, 41 open questions kept. Not checked in a browser.
- **Needs input:** review both trailers on the page. Listen for: T1's break at 21.2 s (tension or sag?), with the drop back on the music 0.7 s after the T1.4f.3 cut (`music 4f.3` moves it to the cut); whether T2's opening is too busy for the slower trailer; squashed hits on T2's explosions under the +1.9 dB gain. 190's 41 open questions are on the page by cut, including T1's unused 11 s and T2's cold open.
