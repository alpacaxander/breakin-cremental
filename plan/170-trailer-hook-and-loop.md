---
id: 170
title: "Trailer chapters 1 and 2: the hook and the loop"
status: running
kind: explore
parent: 169
---

## Original ask
See 169.

## Intent
Chapter 1, the hook (today: "10 to 1 million", numbers going up), and chapter 2, the loop once (today: PLACE, LAUNCH, BREAK, CASH OUT), from today's game. Nothing is placed any more, so chapter 2's beats are today's loop: launch, break, the round's pay, buy, go again. A brick pays its size plus its level now, so the hook's numbers are smaller: show the climb as it is.

## Done when
- New masters for these chapters, recorded from the game as it is now, in the shared `raw/` (169).
- A draft of the chapters, with alternatives for anything changed or gone, committed on this ticket's branch as `tests/media/trailer/drafts/ch1-2.txt`, with its clip scripts.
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

Resume: every rung starts at 0 coins. Check `tb2_ch1_l1`, `tb2_ch1_l3` and `tb2_ch2_loop` exist (record any that don't) and re-record `tb2_ch2_loop` buying Damage % (`buy=DamagePercent`), then finish 1A, 1B and 2A in the draft. No artifact of its own: 174 makes the one artifact.

## Notes
- Partial: the run was ended before the cut and the artifact were made. One master is finished in the shared `raw/`: `tb2_ch1_rung` (39 s). It shows level 1 on a fresh save: a 28 s round where each break pays +3 and the round pays 60 in all, then the Summary, UPGRADES, two Damage copies bought for 8 and 10, PLAY, PLAY and the next launch. Three more were still recording: `tb2_ch1_l1` (level 1 phase 3), `tb2_ch1_l3` (level 3 with every node) and `tb2_ch2_loop` (level 2 phase 3 with the loop). Check that their mp4s exist. Each clip prints its breaks, cash-outs and loop steps with the clip's second.
- What a round pays, from the bot (median of 16 seeds): fresh level 1 61, level 1 phase 2 486, phase 3 517, level 2 phase 3 8,519, level 3 phase 3 45,246. Level 1 has no combo, so there is no cash-out before level 2.
- The draft holds only 2B: the first loop, from `tb2_ch1_rung`. It is 21 beats, replaces old cuts 2.1 to 2.5, and its captions are LAUNCH, BREAK, PAY, BUY and AGAIN. Still to do: 1A, the climb in play (+3, level 1 late, a level 2 cash-out, a level 3 cash-out; replaces 1.1 to 1.4). 1B, the Summaries' gains climbing. 2A, the loop at level 2. Then cut them all and publish the artifact.
- Question: rung 4 starts with 61,840 coins in hand, so its cash-outs climb toward six figures. Is a staged balance fine, or should every rung start at 0?
