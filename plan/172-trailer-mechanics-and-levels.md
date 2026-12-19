---
id: 172
title: "Trailer chapters 6 and 7: the mechanics and the levels"
status: done
kind: explore
parent: 169
blocked_by: [163]
---

## Original ask
See 169.

## Intent
Chapter 6, the mechanics (today: volley, Black Hole, shockwave, all gone or changed), from today's: Explosion, Chain Lightning, Frag, Burn, the splitter, the Valve booster, Multiball's respawn and the Guide, the boss throwing bricks, with alternatives for which to show. Chapter 7, a new level, with the three levels as they are now: COLUMNS, MARCH, CHECKERBOARD.

## Done when
- New masters for these chapters, recorded from the game as it is now, in the shared `raw/` (169).
- A draft of the chapters, with alternatives for anything changed or gone, committed on this ticket's branch as `tests/media/trailer/drafts/ch6-7.txt`, with its clip scripts.
- Notes say what each cut and alternative shows, how long it runs, which old cut it replaces, and the questions it raises.

## Decided
- See 169.

## Your call
- What each cut shows, its in-points and beats, and the alternatives.

## Pointers
- See 169. The old chapters' lines in `tests/media/trailer/main.txt`, and their old masters in `docs/business/media/raw/` (old design: compare, don't reuse).

## Feedback
> 170 + other trailer tickets:
> Every step start at 0
> Set up an artifact where I can see the full trailer and see each part broken into chapters & cuts. Look at the old artifact we used where there are chapters and cuts within those chapters so that I can direct very descrete changes. I want to see all the work from seperate agents on specific chapters & cuts consolidated in one artifact.

Closed: its alternatives and open questions move to 174's one artifact, where the picks are made cut by cut.

## Notes
Artifact: https://claude.ai/artifact/J2o2k2nB4XbvSLpCUNp8YF (the draft cut as one 22 s video with the music, every cut a click away, and the questions below).

**Made.** The draft is `tests/media/trailer/drafts/ch6-7.txt`: three alternatives for chapter 6 (6a, 6b, 6c, each 16 beats as the old chapter was) and one chapter 7 (12 beats). Its 13 masters are `raw/tb2_ch6_*.mp4` and `raw/tb2_ch7_*.mp4`, from `tests/clips/tb2_ch6_*.gd` and `tb2_ch7_*.gd`. Cut it alone with `MEDIA=/abs/docs/business/media OUT=<dir> tests/media/trailers.sh trailer tests/media/trailer/drafts/ch6-7.txt`.

**The cuts** (a beat is 0.366 s; the master's in-point follows the `|`):
- 6a, the procs. Replaces old 6.1 to 6.5 (volley, Black Hole, shockwave). 6a.1 Chain Lightning, with arcs jumping from the volley's first hits (lightning 1.10, 3 beats). 6a.2 Frag, with shards fanning off the first hits (frag 0.80, 3). 6a.3 Burn, which catches and then spreads (burn 2.20, 3). 6a.4 a chain of 1 × 1 blasts (blasts 3.05, 3). 6a.5 Payload, a 4 × 4 that goes off and throws 20 more (explosion 4.95, 4).
- 6b, bricks, balls and the boss. 6b.1 the splitter, with one ball becoming eight in a second, on March (splitter 1.00, 4). 6b.2 the booster, with balls passing through and speeding up (booster 1.00, 3). 6b.3 the Guide's line swaying before the launch (respawn 0.15, 3). 6b.4 a lost ball coming back on the paddle, line and all (respawn 10.80, 3). 6b.5 the boss throwing a brick on Columns (boss 3.75, 3).
- 6c, one of each at 2 beats a cut: Lightning, Frag, Burn, Splitter, the Guide, the boss's throw on March (boss_march 1.05), then Payload for 4 beats.
- 7, a new level. Replaces old 7.1 to 7.3 (level_columns, tb_b7b_pairs, level_checkerboard). COLUMNS, MARCH, CHECKERBOARD, 4 beats each from the launch (0.10), so each pattern shows whole as the first volley goes in. Pairs is gone, so the second caption stays MARCH.
- Music: one line, `bhdl123` from 6a, which is what main.txt holds there now.

**My calls.**
- One base, `tb2_ch6_kit.gd`. It takes a save from the phase table (`Phases.owned`), strips every proc, odd brick kind and ball node (MECHANICS) except those a clip keeps, and maxes the clip's own nodes. So each mechanic shows alone. All but the splitter clip also max Multiball: with a single ball, the bot breaks about one brick a second and a proc rarely shows.
- The kit steps the round itself, with the bot's player, as the old `_kit.gd` did, so a headless run of the same seed matches the recording tick for tick. I picked every seed from such a scout (a scratch scene in `tests/out/`, not committed); the printed times matched the recordings. The kit can also `skip` seconds before the first frame with the round's signals blocked. The boss clips need this: on Columns the boss comes into reach about 71 s in.
- Burn is on level 3's phase 2 save, not phase 3. A hit that breaks its brick sets nothing burning (`Round._ignite`), and on phase 3 every hit breaks its brick.
- The kit hides the HUD's launch line ("Click, or press Space...") while a ball waits, because the trailer shows no control hints. Masters are recorded with the music off, since the trailer's thread is the music.

**Questions.**
1. Which chapter 6: 6a, 6b, 6c, or a mix of their cuts?
2. The combo's milestone numbers (COMBO 10, 25, 50, 100) cover the play in about half the mechanics cuts. Should I record with that text hidden, or keep it because it is the real game?
3. The booster (6b.2) barely reads. At this zoom a booster is a thin sky sliver. Cut it, or record it on Columns, where the bricks are larger?
4. The boss's throw is small: one or two bricks landing in front of the moat, on Columns and on March. Keep it, or leave the boss to chapter 8?
5. Burn's fire is faint next to Lightning and Explosion. Does 6a.3 read as fire?
