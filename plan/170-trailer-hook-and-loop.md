---
id: 170
title: "Trailer chapters 1 and 2: the hook and the loop"
status: done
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
- Every master now starts its save at 0 coins (the `coins` lines are gone from the clips), so the HUD's balance climbs from 0 in each. All four masters are in the shared `raw/`, recorded from main at 57ec905: `tb2_ch1_rung` (39 s, level 1 fresh: a break +3, the round 60, the first loop buying 2 Damage for 8 and 10), `tb2_ch1_l1` (95 s, level 1 phase 3: combos x3, a cash-out +360 at 41.7, the round 1,174), `tb2_ch2_loop` (135 s, level 2 phase 3: a first cash-out +2,961 at 12.0, the round 9,749 ending on LINE CROSSED, then UPGRADES, 1 Damage % bought for 4,725, PLAY, PLAY, the next launch) and `tb2_ch1_l3` (63 s, level 3 with every node: a 410 combo cashes out +111,825 at 6.7, the round 217,613, LEVEL CLEARED). `tb2_ch2_loop` buys 1 copy: the second Damage % copy costs more than the 5,024 left, so the clip's second click bought nothing and I dropped it.
- The draft, `tests/media/trailer/drafts/ch1-2.txt`, cuts (`trailers.sh trailer`) to 79 beats, 28.9 s for all four blocks:
  - **1A "3 to 111,825"**, 16 beats (5.9 s), replaces 1.1 to 1.4 (15 beats). The climb in play, one rung a cut, the pay each time bigger: a +3 break on a fresh level 1 (3 beats), level 1's +360 cash-out (4), level 2's +2,961 (4), level 3's 410 combo building to +111,825 (6). The music builds b, bh, bhd, bhdl123 as main.txt's chapter 1 does.
  - **1B "60 to 217,613"**, 18 beats (6.6 s), replaces 1.1 to 1.4. The same four rounds' Summaries counting up: 60, 1,174, 9,749, 217,613.
  - **2A "The loop, once (level 2)"**, 23 beats (8.4 s), replaces 2.1 to 2.5 (28 beats). LAUNCH (3), BREAK (7: a combo to its +2,961 cash-out), PAY (5: the Summary counting to 9,749), BUY (4: Damage %, 25% to 50%, for 4,725), AGAIN (4: the dialog's PLAY and the launch).
  - **2B "The loop, once (the first loop)"**, 21 beats, as before: the same beats on a fresh level 1 (+3 breaks, 60, two Damage for 8 and 10).
- Level 1 phase 3 has the combo now (the old note said it had none), so the climb has a cash-out at every rung but the first.
- Questions:
  1. Chapter 1: 1A (the pay in play) or 1B (the Summaries)? 1A moves more; 1B reads the numbers plainly. Either could take the other's last cut as its finish.
  2. Chapter 2: 2A (level 2, a real cash-out and a four-figure buy) or 2B (the first loop, +3 and 8-coin buys)? If chapter 1 is 1A, 2A repeats its +2,961 cash-out.
  3. 2A's PAY Summary reads LINE CROSSED (the boss crossed the line: the round ended lost, though it paid 9,749). Fine, or re-record on a seed that ends on the boss's kill or a lost ball?
  4. `tb2_ch1_l3`'s audio peaks at +0.3 dBFS (the others -2 to -3): fine under the music bed, or lower the clip limiter?
- Closed by the planner: per the Feedback above, its four questions move to 174's one artifact, beside the cuts they are about.
