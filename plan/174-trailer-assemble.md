---
id: 174
title: "Trailer: put the chapters together, with its own artifact"
status: done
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
> 1A.2: Two balls should be going fastish bouncing between two columns.
> Put 2A in the cut.
> The new upgrade tree is in so regenerate or work on whatever that unlocks.
> It looks like 7 (and maybe other parts) have a bug where at the start of the level the balls fly off of the center but the paddle is not there.
> Chapter 8 doesn't really show the boss much at all. Try to get more bricks at the start of the clip and the boss taking up much more of the screen before ending.

Closed into 177 (the launch bug), 178 (1a.2), 179 (chapter 8), 175 (chapter 3, unblocked by 176) and 180 (2a in the cut, the round put together in this artifact). The questions not answered here carry to 180.

## Notes
Artifact: https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe (its own, not the gallery). The full trailer on top with its chapter, cut and music lanes; what changed from the old trailer and what is pending; then each chapter with its own player, the cut it uses (in sky) beside every alternative from 170 to 173, each cut by id with its poster, master, in-point, beats and caption, playable alone, and the open questions in gold by the cut, alternative or chapter they are about.

**Made.** `tests/media/trailer/main.txt` is the new cut: 9 chapters, 31 cuts, 152 beats (55.6 s); `tests/media/trailers.sh main` exits 0 (-18.1 LUFS, true peak -4.1 dBTP).
- Ids carry the alternative's letter: 1a, 2b, 3, 4a, 5a, 6a, 7, 8a, end (4a, 5a and 8a are the drafts' 4, 5 and 8).
- Chapter 3 is a marked gap (16 beats): `raw/tb2_ch3_gap.mp4`, the backdrop with "CHAPTER 3: UPGRADE SPREE / TO COME (175)", from the new `tests/media/beats/tb2_ch3_gap.sh`. I didn't use the old spree because it opens with coins in hand and shows the old web.
- From 0 coins: of the masters from 170 to 173, only `tb2_ch8_kill` (and `tb2_ch8_boss`, which extends it) set coins (99,999). I removed the line and re-recorded both. The others start on a fresh or phase-table save at 0 (170 had already removed its `coins` lines). The re-recorded runs came out differently: the kill ends 0.5 s earlier, and `tb2_ch8_boss` now lasts 25 s, not 34 s. So I re-timed 8a.3 to 8a.5 (32.8, 34.3, 35.5) and 8b.3 to 8b.5 (20.2, 22.03, 23.5) by eye from frames, in main.txt and in `drafts/ch8-end.txt`.

**My calls.**
- Defaults: **1a** (it moves more than 1b). **2b**: with 1a, 2a would repeat 1a.3's +2,961 cash-out, and 2b starts from 0 literally. 2b.2's in-point is moved to a later break (8.6 s, not the draft's 2.6 s), which 1a.1 already shows. **4a** (the wipe). **5a** (jump cuts, as the old chapter was). **6a** (the procs read strongest, and the boss is left to chapter 8). **7**. **8a** (173's pick). The old end card is replaced by `tb2_end_card`.
- Music: the old thread on the new ids. b, bh, bhd, bhdl123 up the hook; bhd for the loop, bhdl from 2b.2, held through the gap; bhdl1 from beat 12 of chapter 3; bhdl12 at 4a; bhdl123 at 5a.5; bhdl1234 at 8a; b for the card.
- Artifact: 720p transcodes of the main cut and of each draft (drafts cut from scratch copies carrying the letter ids). A default cut plays from the main trailer, so it has the main music. An alternative plays from its draft's cut, so it has that draft's thread.

**Questions** (each is also in the artifact by its cut):
1. Chapter 1: 1a or 1b? (170)
2. Chapter 2: 2a or 2b? (170) 2a.3's Summary reads LINE CROSSED: fine, or re-record? (170)
3. 1a.4: `tb2_ch1_l3`'s sound peaks at +0.3 dBFS. Fine under the bed? (170)
4. 2b.1, 2b.5 and 2a.1 show the launch hint ("Click, or press Space..."), which 172's clips hide. Re-record `tb2_ch1_rung` and `tb2_ch2_loop` with it hidden? (174)
5. Chapter 3: keep 16 beats for 175 to fill? (174)
6. Chapter 4: 4a, 4b or 4c? Should Arena Size stay in the after? Should it be level 3 on arrival against level 3 maxed instead? (171)
7. Chapter 5: 5a or 5b? (171)
8. Chapter 6: 6a, 6b, 6c or a mix? Should the combo milestones be hidden? Does Burn (6a.3) read? Should the booster (6b.2) be cut or recorded on Columns? Keep the boss's small throw (6b.5, 6c.6)? (172)
9. Chapter 8: 8a, 8b or 8c? Is the edge kill (8a.3) enough, or should the boss be staged fully on screen? Is the unreachable full build fine? Do the re-timed kill, key and Summary land right? (173, 174)
10. End card: wait for the rename? (173)
