---
id: 173
title: "Trailer chapter 8 and the end card: the climax"
status: done
kind: explore
parent: 169
---

## Original ask
See 169.

## Intent
Chapter 8, the climax (a level 3 cash-out and chaos), from today's game, with the boss's kill (it pays the key, no lump sum) and the bigger procs, and the end card checked against today's look (sky, the logo kept).

## Done when
- New masters for these chapters, recorded from the game as it is now, in the shared `raw/` (169).
- A draft of the chapters, with alternatives for anything changed or gone, committed on this ticket's branch as `tests/media/trailer/drafts/ch8-end.txt`, with its clip scripts.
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
Artifact: https://claude.ai/artifact/PnDHG4YCTESKNVdxbFdvvB (the draft cut to a 22 s preview: 8, 8b, 8c, the card; each cut's master, in-point and beats).

Masters, in the shared `raw/`:
- `tb2_ch8_kill` (37.7 s, `tests/clips/tb2_ch8_kill.gd`): level 3's first clear (unlocked 3, so the kill pays its key), every node maxed with its two keys on Explosion and Chain Lightning (Frag and Splitter dropped), the bot at the mouse, seed 7. Real time to 8.8 s (combo to x23, 250 hits; it cashes out at 5.8 s for 63,664), then 6x through the empty middle (not to cut from, 8.8 to 16.4 s), then real time from the boss reaching the edge (16.4 s) to its kill (33.7 s), the key (34.3 to 35.5 s) and the Summary with +1 KEY (35.9 s on).
- `tb2_ch8_boss` (34 s, `tests/clips/tb2_ch8_boss.gd`): the same, without Boss Damage, Deep Strike, Execute, Boss Rush and Boss Slow. The real-time opening is short (4 s). The boss's face lights up at 29.2 s, it is killed at 30.0 s, and the Summary comes at 32.2 s.
- `tb2_end_card` (8 s): `tests/media/beats/ecc.sh render` re-run unchanged (MEDIA to scratch, then copied), so the card now carries today's palette: the Wishlist button is sky (159) and FREE DEMO the coins' amber. The logo (Bust the Brick) is kept as is.

Draft `tests/media/trailer/drafts/ch8-end.txt`. All the alternatives replace old 8.1 to 8.6 (`cash_out_l3`, `l3_chaos`, 12 beats), and end.1 replaces `tb_ecc_card`.
- **8 (pick), 16 beats, 5.9 s:** 8.1 combo x8 to x17, explosions and lightning through the pattern (kill 2.3, 4 beats); 8.2 the x23 cash-out, 63,664 flying to the counter (kill 5.65, 4); 8.3 lightning on the boss at the edge, the kill's slow motion and burst (kill 33.1, 4); 8.4 the key flying to the counter (kill 34.56, 2); 8.5 LEVEL CLEARED with +1 KEY (kill 35.9, 2).
- **8b, 17 beats, 6.2 s:** 8.1 and 8.2, then the kill from `tb2_ch8_boss` (29.2, 5 beats: its face lit, with a lightning tree), the key (31.03, 2) and the Summary (32.2, 2).
- **8c, 12 beats, 4.4 s:** no boss, the old chapter's shape: the combo climbing (kill 2.3 and 3.4, 3 beats each) and the cash-out held (5.65, 6).
- **end, 16 beats:** `tb2_end_card` from 0.
- Music: `music 8 bhdl1234`, `music end b`, as main.txt has it.

Your call, what I chose:
- The masters record level 3's first clear, so the boss's kill pays the key, as the Intent asks. A first clear has only two keys, so the build spends them on the two most visible procs. Nodes behind a dropped key node stay owned: the web couldn't reach this exact save.
- The clip fast-forwards the empty stretch between the cleared pattern and the boss (`fast`), so a master stays short and quick to record. At 6x the paddle still keeps up with the bot at the full build. On a weaker build it doesn't, and it loses the ball.
- Tried and dropped: the bot's phase 3 build (`Phases.owned(3, 3)`), hoping for a long fight with the boss on screen. Through the mouse the bot can't clear the pattern in front of the boss, and it loses the ball before the kill (4 seeds out of 4, and 1 at a 3x fast-forward).

Questions:
1. In today's game the boss barely shows. At the full build, level 3's boss dies as it peeks in at the grid's right edge: a violet sliver, a burst, and the key flying to the counter. Without the boss upgrades it holds the edge longer but never comes in. Is the edge kill enough for the climax? If you want the boss fully on screen, it needs a staged clip (for example, the round started with the boss already in view) or a different level.
2. Which climax: 8, 8b or 8c?
3. Is the build (every node maxed, the keys on Explosion and Chain Lightning) fine for the trailer, even though no real save reaches it?
4. Should the end card wait for the rename? It still draws Bust the Brick.
