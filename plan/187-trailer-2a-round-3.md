---
id: 187
title: "Trailer chapter 2a: no captions, a 2 x 2 explosive, a combo into the Summary, Shove bought"
status: done
kind: explore
parent: 169
---

## Original ask
> 2a. Remove the sub screen text ie 'launch', 'break', etc. I forgot the name of it, maybe sub text?
>
> 2a.2 Instead of lightning apearing in the clip I would like to see explosive brick 2x2 exploading.
>
> 2a.3 Show me a version with a relevant sized combo ending at the end of a round then the end of screen comming up and calculating. This may be a slightly longer clip which is ok.
>
> 2a.4 Have it puchase the knockback brick instead.

## Intent
Chapter 2a, the loop once on level 2, reworked:
- No captions on any of its cuts (LAUNCH, BREAK, PAY, BUY, AGAIN).
- 2a.2 shows a 2 × 2 explosive brick exploding, in place of the lightning it shows now.
- 2a.3 gets a version where a combo of a size that fits the moment ends as the round ends, then the Summary comes up and counts. It may run longer.
- 2a.4 buys the Shove brick (the knockback brick) in place of Damage %.

Like 170 to 173: its own worktree reset to main, masters in the shared `raw/`, a draft committed on its branch; 190 puts it in the cut and the artifact.

## Done when
- New masters for 2a in the shared `raw/` (as `tb2_ch2_*`), and a draft of chapter 2a committed on this ticket's branch in `tests/media/trailer/drafts/ch1-2.txt`, with 2a.3's new version as an alternative beside the current one.
- Notes say what each cut and alternative shows, its in-point and beats, which cut it replaces, and the questions it raises.

## Decided
- See 169: its standing rules (the cursor, xvfb only, recipes not videos, the archive, the recording rules). Every clip starts at 0 coins (174).
- No captions in chapter 2a. 2a.4 buys Shove.

## Your call
- The save, level and seeds; the combo's size; how the 2 × 2 explosive is made to show.

## Pointers
- Chapter 2a in `tests/media/trailer/main.txt`, `tests/clips/tb2_ch2_loop.gd`, `tests/media/trailer/drafts/ch1-2.txt`, `plan/170-trailer-hook-and-loop.md` (Notes).
- docs/design/bricks.md (explosive bricks, Shove), `data/upgrades/` (Shove, Explosion, Payload).

## Feedback

## Notes
- **Done (9dd1dd6 on branch worktree-agent-af6ad769582317275, cherry-picked to main):** new clips `tb2_ch2_blast` (level 2 phase 3 without Chain Lightning and Shove, plus Explosion, Cluster and Crit Damage; seed 15; HUD hint hidden) and `tb2_ch2_end` (the same on seed 1). Masters: `tb2_ch2_blast.mp4` 67.4 s (2 × 2 blasts at 2.82 and 3.85 s, BALL LOST at 56.2 s with 12,231, Shove bought for 900 at 61.0 s, next launch 64.35 s); `tb2_ch2_end.mp4` 37.6 s (last ball lost at 25.37 s with a 42 x4 combo running, +772, round 2,132). Recorded on 001f49b, before 192 and 194 (explosives now 5%): a re-record would play out differently.
  - Chapter 2a, no captions, 28 beats: 2a.1 the launch with two red 2 × 2s; 2a.2 both go off inside a combo x3 to x5; 2a.3 the Summary to 12,231; 2a.4 the pointer glides to Shove and buys it (0% to 2%, 900); 2a.5 PLAY and the launch, a green shove brick on the field.
  - Alternative 2a3, 39 beats: as 2a, but 2a3.3 (16 beats) has the round end on a running combo, its +772 flying to the counter, then the Summary counting; Shove and the launch from that round.
  - Seeds 1 to 40: no boss kills, nearly all BALL LOST; a combo running at a round's end pays little.
- **Questions for 190's artifact:** 2a.2: the game's own COMBO 25 / 50 pop-up lands over both blasts: keep or hide? Both Summaries read BALL LOST; a round ending on the boss's kill mid-combo needs a stronger save: try it? 2a or 2a3 (4 s longer) in chapter 2?
