---
id: 180
title: "Trailer round 2: put it together in the same artifact"
status: done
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
> I want to see 1a.4 with max level density and at the start of the clip should be timed so the bricks move into the chessboard pattern right after starting.

Written as 186.

> 2a. Remove the sub screen text ie 'launch', 'break', etc. I forgot the name of it, maybe sub text?
>
> 2a.2 Instead of lightning apearing in the clip I would like to see explosive brick 2x2 exploading.
>
> 2a.3 Show me a version with a relevant sized combo ending at the end of a round then the end of screen comming up and calculating. This may be a slightly longer clip which is ok.
>
> From now on keep old clips somewhere as archive / depricated in the artifact.
>
> 2a.4 Have it puchase the knockback brick instead.
>
> 6a.3 replace the burn with something like 6b.1 showing off the splitter.
>
> 6a.4 replace this with the booster but orchestrate it to have the line of balls fly through some booster and have max speed upgrades for the boosters. The booster bricks should have nothing behind it so the balls clearly fly out the back much faster.
>
> 7: Remove the subtext from 7
>
> 8a.4 (plus the rest of 8a.) The boss battle should be a little more exciting. Give me a few versions of this specifically.

Closed into 186 (1a.4), 187 (chapter 2a), 188 (chapter 6a), 189 (chapter 8a) and 190 (round 3 put together, 7's captions, the archive). The questions not answered here carry to 190.
> yes

## Notes
- From 181 (7e604ce): 16 masters with a volley were re-recorded and main.txt's in-points moved, but the drafts' in-points were not retimed. The alternatives in `tests/media/trailer/drafts/` need retiming against the new masters before the artifact shows them.
- From the planner: the masters of 170 to 175, 181 and 182 were recorded before 177 (Brick Density), so their maxed builds (1a.4, 4a after, 5a) show the patterns undense. 179 records on main with it. Raise it as a question in the artifact; no re-record unless the user asks.
- Artifact, updated in place: https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe ("Round 2" on top: what changed this round; then the old-to-new table, the full cut with its lanes, and each chapter's cuts by id beside every alternative, 31 open questions in gold by their cuts).

**Made.** `tests/media/trailer/main.txt`: 1a (1a.2 is 182's `tb2_ch1_two|7.6|4`), 2a for chapter 2, 175's 3a in the gap, 4a, 5a, 6a, 7, 179's take as 8a, end. 9 chapters, 33 cuts, 162 beats (59.3 s, was 55.6 s). `tests/media/trailers.sh main` exits 0: -17.6 LUFS, true peak -3.3 dBTP. The masters are 181's re-recordings where it made them (main.txt's in-points were already retimed in 181; 2a's tb2_ch2_loop is Store-driven and frame-identical past the opening, so the draft's in-points hold).
- Retimed `drafts/ch6-7.txt` against 181's masters: 6a as main.txt has it; 6c.3 burn 7.35, 6c.7 explosion 1.80 (the new seeds, matching 6a); 6b.4 respawn 11.85 (the lost ball now comes back at 12.62 s, from a 640x360 scout of the same tick-stepped round). 6b.2 booster stays at 1.00 (the volley going in). The Store-driven drafts (ch1-2, ch4-5) and ch3/ch8 (recorded after 181) needed nothing.
- Ids: as 174, a draft's bare id takes its letter in main.txt: 175's 3 is 3a, 179's 8 is 8a (173's tb2_ch8_kill takes are gone, so the old 8a/8b/8c ids are free; 8b and 8c are now 179's).
- The artifact's alternatives play from 720p cuts of each draft (scratch copies carrying the letter ids); the defaults play from the main cut with its music. All 88 files replaced, so no stale poster or video stays.

**My calls.**
- Chapter 3: **3a**. It spends chapter 1's own 111,825, so the story holds; 3b's million is the open question 175 raised about overclaiming.
- Chapter 8: **8a** (179's pick, 24 beats). It gives the boss 8 beats, which is what the user asked for, and keeps the trailer under 60 s (8c would make it 60.7 s).
- Music: the same thread on the new ids. bhd at 2a, bhdl from 2a.2 held into the spree, bhdl1 at 3a+12 as the buys speed up (175 timed the fast part for it), bhdl12 at 4a, bhdl123 at 5a.5, bhdl1234 at 8a (now 24 beats of it), b at the card.

**New questions** (in the artifact with the carried ones from 170 to 179 and the planner's Brick Density note on 1a.4, 4a.1 and 5a):
1. 2a.2 (9.4 to 12.0 s of tb2_ch2_loop) and 1a.3 (11.4 to 12.9 s) come from the same round, so the +2,961 cash-out plays twice, 4 s apart (174 warned of this). Keep it, end 2a.2 on the break at 5 beats, or give 1a.3 another cash-out?
2. 6b.4: on 181's re-record the respawned ball shows up 0.4 s before the master ends. Re-record tb2_ch6_respawn 1.5 s longer?
