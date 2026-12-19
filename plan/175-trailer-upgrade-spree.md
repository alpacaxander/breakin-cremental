---
id: 175
title: "Trailer chapter 3: the upgrade spree on the new web"
status: done
kind: explore
parent: 169
blocked_by: [181]
---

## Original ask
See 169: "The upgrade tree section of the trailer can wait until the above mockup is implemented".

> The new upgrade tree is in so regenerate or work on whatever that unlocks.

## Intent
Chapter 3, the upgrade spree, remade once 168's web layout is picked and built, in place of the old section or the gap 174 left.

## Done when
- New masters of the upgrade screen on the built layout, starting at 0 coins, and a draft of chapter 3 with alternatives, filling the 16-beat gap in main.txt (or saying why it needs another length).
- Notes say what each cut shows, how long it runs, and the questions it raises.

## Decided
- The web layout is built (176, layout B Quarters, 3ebdc0b).
- Like 170 to 173: its own worktree, masters `tb2_ch3_*` in the shared `raw/`, a draft `tests/media/trailer/drafts/ch3.txt` committed on its branch; 180 puts it in the cut.
- Every clip starts at 0 coins (174).

## Your call
- See 169.

## Pointers
- See 169 and 174's Notes.

## Feedback
> yes

## Notes
Made: two masters in the shared `raw/` and the draft `tests/media/trailer/drafts/ch3.txt`. Each alternative fills the 16-beat gap (5.85 s). The draft cuts alone (`tests/media/trailers.sh trailer tests/media/trailer/drafts/ch3.txt`: 48 beats, -16.9 LUFS, true peak -6.1 dBTP). No artifact: 180 puts it in the cut and in 174's artifact.

Masters (one real-time take each, after the old b3c spree, `tests/clips/tb2_ch3_spree.gd` and `tb2_ch3_rich.gd`):
- `tb2_ch3_spree`: the hub on a fresh save at 0 coins, every level cleared (3 keys), zoomed on the seed. At 0.50 s a round's pay of 111,825 coins (chapter 1's last cash-out) lands through `Progress.finish_round`. The hand buys Damage, Paddle Speed and Damage two beats apart (the node's card shows on the hover). Then it glides out of the frame and the buys come faster and faster, up to 2 a frame, while the view pulls back to the whole web. It ends on 99 copies on 30 of 51 nodes at 5.27 s, with 3,838 coins left.
- `tb2_ch3_rich`: the same take with 1,000,000 coins and 30 gold. It ends on 178 copies on 45 of 51 nodes, the gold nodes included, with 3,340 coins left.

Cuts (all from 0.134 s, so the pay lands on beat 1, the buys by hand on beats 3, 5 and 7, within 2 to 4 frames, and the last buy on beat 14; the whole web holds for the last 2 beats):
- **3a** (in main.txt's slot as `chapter 3`): `tb2_ch3_spree`, one take, 16 beats, no caption.
- **3b**: `tb2_ch3_rich`, one take, 16 beats: deeper, and the web nearly full at the end.
- **3c**: 3a with the old b3c's words. 3 beats with no caption, then BUY (2 beats), BUY (2), and BUY BUY BUY (9) on the fast part, with the take running on unbroken.
- Music as main.txt holds the gap: bhdl, then bhdl1 from beat 12.

My calls:
- The order buys the cheapest copy on offer each time, nearest the seed on a tie (a key node's first copy is free), so the web spreads before it deepens, rather than in the phase table's order, which opens on a run of Damage copies.
- The pay lands in the hub in one frame rather than through a round and its Summary. Chapter 2b already shows the loop.
- The pointer leaves before the fast part, as in b3c, because at that pace it could only jump.

Questions:
1. 3a, 3b or 3c?
2. The coins jump from 0 to the pay in one frame on the hub. Is that fine, or should the take open on the Summary's count-up and the UPGRADES click (about 2 s more, so the hand part would need trimming)?
3. The save has every level cleared, so 3 keys show from the first frame on a web that is otherwise fresh, and one of the four key nodes stays unbought (3 keys for 4). Is that fine?
4. 3b's million: is it believable as one pay? Chapter 5's best combo pays 182,160. Or does it read as overclaiming?
5. The fast part plays the BUY sound up to 2 (3b: 4) times a frame. Does it sit well under the bed?
- Closed by the planner: its questions move to 180's update of the trailer artifact, beside its cuts (as 174's Feedback set up).
