---
id: 179
title: "Trailer chapter 8: more bricks, and the boss filling the screen"
status: done
kind: explore
parent: 169
blocked_by: [181]
---

## Original ask
> Chapter 8 doesn't really show the boss much at all. Try to get more bricks at the start of the clip and the boss taking up much more of the screen before ending.

## Intent
Chapter 8, the climax, shows the boss for real. Its clip opens with more bricks on screen, and before it ends the boss takes up much more of the screen.

## Done when
- New chapter 8 masters in the shared `raw/` (as `tb2_ch8_*`), starting at 0 coins, and a draft of chapter 8 with alternatives committed on this ticket's branch in `tests/media/trailer/drafts/ch8-end.txt`.
- Notes say what each cut shows, its in-point and beats, and the questions it raises.

## Decided
- See 169. Every clip starts at 0 coins (174).

## Your call
- How the boss comes to fill the screen (staging, level, build, the moat or the boss's reach) and how the opening gets more bricks.

## Pointers
- `plan/173-trailer-climax-and-end.md` (Notes: why the boss barely shows at the full build), `tests/clips/tb2_ch8_kill.gd`, `tests/clips/tb2_ch8_boss.gd`, `tests/media/trailer/drafts/ch8-end.txt`, chapter 8a in `tests/media/trailer/main.txt`.
- `docs/design/levels.md` (the boss, the moat).

## Feedback
> yes

## Notes
Master, in the shared `raw/`: `tb2_ch8_giant` (66.4 s, `tests/clips/tb2_ch8_giant.gd`, recorded on e3f8297's game, so the maxed build includes Brick Density). It is level 3's first clear from 0 coins, with tb2_ch8_kill's build (every node maxed, the keys on Explosion and Chain Lightning) less Boss Slow, played by the bot at the mouse, seed 7. Timeline: 0 to 9.2 s real time (the packed checkerboard whole at 0.3 s, procs tearing it from 2 s, combo x42, the 450+ cash-out at 6.2 s with 211,638 flying to the counter at about 7 s); 9.2 to 55.6 s at 4x, the boss walking in (not to cut from); 55.6 s on, real time: the boss is in (front at column 47 of 120), a violet square filling the arena top to bottom and half its width, under fire with a hole that grows; killed at 62.35 s (its outline and burst to 63 s), the key flies 63.3 to 64.5 s, LEVEL CLEARED with +1 KEY from 64.8 s. 173's `tb2_ch8_kill` and `tb2_ch8_boss` predate Brick Density; the draft no longer uses them.

Draft `tests/media/trailer/drafts/ch8-end.txt` (cut and checked with `tests/media/trailers.sh trailer`: 84 beats, 30.7 s, -16.7 LUFS):
- **8 (pick), 24 beats, 8.8 s:** 8.1 the full board and first volley (0.3, 3 beats); 8.2 procs tearing it (2.3, 3); 8.3 the x42 cash-out (5.9, 4); 8.4 the boss filling the arena under fire (59.4, 8); 8.5 its kill (62.3, 2); 8.6 the key (63.3, 2); 8.7 LEVEL CLEARED (64.8, 2).
- **8b, 16 beats (the old length):** no full-board shot or key: 2.3|3, 5.9|3, the boss 60.2|6, kill 62.3|2, Summary 64.8|2.
- **8c, 28 beats:** the boss held longest: board 0.3|4, cash-out 5.9|4, the boss from the moment it is in 56.4|16, kill 62.3|2, key 63.3|2.
- end unchanged (`tb2_end_card`); music `8 bhdl1234`, `end b`.

Your call, what I chose:
- More bricks at the start: Brick Density (177), now in the maxed build, packs Checkerboard into a solid checkerboard; the cuts open on it whole (0.3 s) rather than half-broken (173's 2.3 s). No staging needed.
- The boss on screen: staged. At the full build one ball hit deals about 20 million, so the real boss (100,000 HP) dies at its first hit as it peeks in. The clip scales the boss's HP up a million times (the hole, HP lost over max HP, looks the same) and floors it at 40% until its front is 40% of the way across the grid; then, in real time, the floor sinks to 0 over 6 s, so the hole grows as hits land, and the next hit kills it. Boss Slow is dropped so it walks in sooner; at 6x and 8x fast-forward the bot loses the ball, so it runs at 4x.
- How far in: front at 40% (column 47 of 120). The boss is always half the grid wide (2 x rows), so walking it further in only narrows the gap to the paddle; it cannot fill more of the arena than this.
- Recording: every run under `timeout` with a `seconds` cap, after dry runs at 640x360; the earlier run that filled the disk was this clip's first version.

Questions:
1. Does the boss now read as the climax (8.4: half the arena, violet, under fire)? Or should it come nearer the paddle before it dies?
2. Which: 8 (24 beats), 8b (16) or 8c (28)? 8 and 8c make the trailer 8 to 12 beats longer than main.txt's 8a.
3. Is the staging fine for a trailer (the boss can't die until it is in), given the real full build kills it at the edge?
4. The boss's hole grows only a little in its 6 s (hits land on it a few times a second at most). Want a longer `linger` so it visibly wears down, at the cost of a longer master?
- Closed by the planner: its questions move to 180's update of the trailer artifact, beside its cuts (as 174's Feedback set up).
