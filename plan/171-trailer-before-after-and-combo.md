---
id: 171
title: "Trailer chapters 4 and 5: before and after, and the combo"
status: done
kind: explore
parent: 169
---

## Original ask
See 169.

## Intent
Chapter 4, before and after (a fresh level wiped into a maxed one), and chapter 5, the combo climbing, from today's game: the sky blue, the bricks of 1 to 4 squares, the combo still multiplying.

## Done when
- New masters for these chapters, recorded from the game as it is now, in the shared `raw/` (169).
- A draft of the chapters, with alternatives for anything changed or gone, committed on this ticket's branch as `tests/media/trailer/drafts/ch4-5.txt`, with its clip scripts.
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
Artifact: https://claude.ai/artifact/ViR8qEtwP7vQvWELFvkwsn (every alternative in one video, buttons to jump to each).

Masters, in the shared `raw/` (all from the launch on, the balance bot's player at the mouse, no pointer drawn, so the cursor rule doesn't come up):
- `tb2_ch4_fresh` (`tests/clips/tb2_ch4_fresh.gd`): level 1, fresh save, seed 7. Knobs `level`, `phase` (a phase-table save), `start`.
- `tb2_ch4_maxed` (`tb2_ch4_maxed.gd`): the same level, seed and player with every node owned. Its combo goes x1 to x33 in 7.9 s and cashes 81,576 at 8.05 s.
- `tb2_ch4_wipe` (`tests/media/beats/tb2_ch4_wipe.sh`, b4c.sh's recipe on the new masters, line and label in today's sky): fresh wiped into maxed, from 2.4 s into both, the line moving on beats 4 to 10, 6.5 s.
- `tb2_ch5_climb` (`tb2_ch5_climb.gd`): level 3, every node owned, seed 7: x1 to x45 in 10.4 s, cashing 182,160 at 10.5 s (then a second combo to x19). It prints the time of every multiplier change.

Draft: `tests/media/trailer/drafts/ch4-5.txt`, one chapter block per alternative:
- 4a, the wipe: 16 beats (5.9 s), replaces 4.1 (tb_b4c_wipe).
- 4b, hard cuts (fresh 4, maxed 4, fresh 2, maxed 6 beats into the cash-out, one clock across both masters): 16 beats, replaces 4.1.
- 4c, side by side (`a+b`, labelled FRESH / EVERY UPGRADE): 16 beats, replaces 4.1.
- 5a, six jump cuts up one combo (x2, x5, x10, x20, x31, x44 into the cash-out): 22 beats (8.0 s), replaces 5.1 to 5.6 (tb_b5b_climb).
- 5b, the same combo in one take (x8 to x45 and the cash-out): 19 beats (7.0 s), replaces 5.1 to 5.6.

My calls: level 1 for chapter 4 (the barest before there is: two plain columns, one slow ball, +8 coins); level 3 for chapter 5 (the longest climb); one seed for both of chapter 4's masters. The wipe script is a new file beside the clips (`tests/media/beats/`), as b4c.sh was.

Questions:
1. Chapter 4: 4a, 4b or 4c?
2. The after has Arena Size, so its board holds six columns where the before shows two, and the wipe changes the board as well as what is in it. Keep that, or leave Arena Size out of the after so the two boards line up under the line?
3. Chapter 4 as level 3 on arrival against level 3 maxed instead (closer to a real before and after, but the before is less bare)?
4. Chapter 5: 5a or 5b?
