---
id: 311
title: Locks fix C: Airlock, doors closing in turn
status: done
kind: explore
parent: 308
blocked_by: []
---

## Original ask
> Level 4 Locks also did not keep its intent durring implementation. The point is that doors slide closed to lock balls behind. Give me some mockups of some fixes for the design.

## Intent
*(assumed)* Concept C, Airlock: the doors close one after another, front to back, each sliding visibly over its beat, so a ball in a room sees the door ahead shut and then the door behind it, and is caught between them until they open back to front.

## Done when
- The page in 308's shared brief, for this concept.

## Decided
- 308's Decided and shared brief.

## Your call
- The order and timing of the doors (how long each slide, how far apart), and whether a sealed room holding a ball is marked in play.

## Pointers
- 308's Pointers.

## Feedback

> Show me what airlock C looks like with varying density and arena size.

(Round 2: the Airlock at every Brick Density rank (25, 33, 42, 50, 67%) and several Arena Size copies (24 up to 64 rows) side by side, all live at once, as 205-4 showed its twelve screens; round 1's single view with switches made this one setting at a time. Round 1's questions stay open.)

> cancel the new 311

(Round 2 taken out of the gallery; round 1 stands, with its questions.)

> Lock fixes, Use C, Airlock pattern.

(C picked; built as 315. Its four questions are left to 315's Your call.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m311-1 (`plan/mockups-ball/r/311-1-airlock.html`, gallery version `1798509937-75fb`; the page and the gallery's `M` line, `g:"Locks fixes"`, `gr:"C, Airlock"`, are in the working tree, not committed). One live screen of Locks at level 4's place (24 rows, 90 columns, 1.08 columns a second, the pattern from column 24 to 115, the boss at 120), a ball playing itself and the boss (36 hits; bricks of 3 or 4 squares take 2 hits). Switches: Brick Density (25, 33, 42, 50, 67%), Arena Size (24, 28, 32, 36, 48 and 64 rows, the pattern 15 columns longer for each 4 rows), Today (the built Locks beside it, same engine), Sealed room (tinted or not), ¼× to 3×, Again.

The concept: the pattern is units of A frame (6 columns, fixed), B door (6 columns) and a room (empty columns), by turns from A. A door's halves start against the walls and each slides half the lane to meet in the middle. Shut, the A frame's blocks cover the walls and the door covers the middle, so the pair is a solid wall and the space between two doors is a sealed room. The cycle stays close, move, open, move, four equal beats of 0.92 s, and the field slides its 2 columns steadily over each move beat.

My calls:
- **A shut door has to seal, so each wall's block is a quarter of the height at least.** The door covers 2 blocks in the middle and the frame 2 at the walls; under 25% each, gaps open at the walls (today's fault: 12.5% blocks). So 25% fill cannot come from thinner blocks. It comes from rooms between the doors instead. This bends 205's "density narrows the lane": at ranks 0 and 1 density only shrinks the rooms, and from rank 2 it thickens the blocks too. At 24 rows:

  | Rank | Each wall's block | Lane | Room | Doors | Fill laid |
  |---|---|---|---|---|---|
  | 25% | 12 sq (25%) | 24 sq | 12 columns | 4 | 26% |
  | 33% | 12 sq (25%) | 24 sq | 6 | 5 | 33% |
  | 42% | 14 sq (29%) | 20 sq | 5 | 5 | 38% |
  | 50% | 14 sq (29%) | 20 sq | 2 | 6 | 46% |
  | 67% | 16 sq (33%) | 16 sq | 0 (the A frame's lane is the room) | 7 | 61% |

  Arena Size keeps the shares, so blocks and lane grow with the rows; the rooms stay in columns, so a bigger arena has more doors (10 at 64 rows and 25%, 20 at 67%).
- **Timing:** each door's halves slide steadily at one speed over half a beat (0.46 s, near 205's 0.4 s). The doors start front to back, evenly spread over the beat's other half, so the last is shut as the close beat ends: 154 ms apart with 4 doors, 77 ms with 7. The pattern is about one arena wide at every Arena Size, so the wave crosses the screen at the same speed at every size, though neighbouring doors get closer as their number grows. They open back to front the same way, on the open beat.
- **The ball in a door's way:** the door holds, 2 s at most, then the ball is put in front of the door (the built rule). The field never waits; it pushes the ball ahead (305).
- **Locked in** means no empty squares lead from the ball back to the column in front of the pattern (a flood fill each frame). A locked ball gets a sky ring, the HUD's LOCKED counter lights, and the line under the screen gives the share of play locked in and how many times it was locked. **In play, the sealed room is tinted** a faint dim sky (the player's colour: a locked ball keeps hitting bricks). The switch turns the tint off, to judge it without.
- Today draws the committed layout (blocks of half the density each wall, A and B side by side) with every B slab sliding at once over a beat, as 305's working-tree docs have it; at HEAD it still jumps.

Checks: Node against the page's own engine (no canvas), 900 s a screen at 24 rows and 240 s at 36 and 64 rows. No two bricks overlap, none leaves the grid, and every door moves. A ball placed in a room with the doors shut reads as locked in Airlock at 25% and 67% and in Today at 50%, and not in Today at 25%. Share of play locked in (24 rows, 900 s; one ball and no randomness, so each screen replays the same rounds):

| Rank | Airlock | Today |
|---|---|---|
| 25% | 1.6% (8 times) | 0.4% (momentary pockets, 0.3 s at most) |
| 33% | 20.7% (112) | 0% |
| 42% | 8.6% (40) | 0% |
| 50% | 25.0% (137) | 0% (it seals now, but the ball never got in) |
| 67% | 22.2% (152) | 10.4% (104) |

At 36 and 64 rows Airlock locks 3 to 14% at 25% and 25 to 40% at higher ranks; Today locks 0 to 18%. A lock lasts at most about 1.9 s, the time a door is shut (two beats less the stagger). At 25%, 33% and 42% the Airlock lost every round in the sample (the boss crossed), where Today won every round: with the lane at most half the height and shut half the time, one ball gets to the boss far less. Brick and boss HP here are the mockup's, not the game's. I looked at headless Chrome stills mid-close (the doors visibly one after another) and on a move beat. Nobody has seen it in motion yet.

Questions:
1. Do the rooms between doors (Density shrinking them first) suit Locks, given that a shut door needs blocks of 25% at least? The other way is 50% fill at rank 0, as 205-4 had it.
2. At 25% it traps little (1.6%), because a ball seldom gets past the first door with 12-column rooms. Should the doors sit closer together at rank 0 (say 6-column rooms, 33% fill), or should the rooms nearer the front be shorter?
3. The doors are 77 to 154 ms apart at 24 rows, fast enough that the close reads as one sweep more than door after door. Should they be further apart (say 0.3 s), even if the close beat then runs longer than the other three?
4. Should a sealed room holding a ball be tinted in play, or should the shut doors be enough?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m311-2 (`plan/mockups-ball/r/311-2-airlock-sizes.html`, gallery version `1798510922-8d77`; the page and its `M` line are in the working tree, not committed). Twenty live screens of round 1's Airlock, unchanged: the five Brick Density ranks across, 24, 36, 48 and 64 rows down (Arena Size 0, 3, 6 and 10; 28 and 32 left out to keep the page to twenty screens that run together). Each screen has its ball playing itself, ringed when locked in, and under it the layout (doors, block, lane, room, fill, stagger) and the share of play locked in, the times locked and rounds won and lost. Switches: Sealed room tinted or not, ¼× to 3×, Again. Today is left out (round 1 has it). The canvases draw at half size, and only those in view draw, so all twenty play at once.

Share of play locked in, 300 s a screen in Node against the page's own engine (times locked; rounds won/lost; the longest lock is 1.75 to 1.92 s everywhere):

| Rows (doors at 25 to 67%) | 25% | 33% | 42% | 50% | 67% |
|---|---|---|---|---|---|
| 24 (4 to 7) | 1.8% (3; 0/2) | 23% (42; 0/2) | 10% (15; 0/2) | 26% (48; 2/0) | 24% (55; 2/0) |
| 36 (6 to 11) | 2.2% (4; 0/1) | 28% (66; 2/0) | 25% (55; 2/0) | 28% (60; 2/0) | 42% (81; 2/0) |
| 48 (8 to 15) | 1.2% (2; 0/1) | 14% (24; 0/1) | 27% (52; 1/0) | 25% (54; 1/0) | 29% (58; 1/0) |
| 64 (10 to 20) | 17% (30; 1/0) | 3.8% (6; 0/1) | 33% (66; 1/0) | 43% (82; 1/0) | 27% (50; 1/0) |

What it shows: at 25% the Airlock barely traps at any size (the 12-column rooms; 64 rows is the exception), and from 33% up it locks a quarter to two fifths of play. With one ball and no randomness each screen's share swings with how its few rounds play out (64 rows at 33% traps 4%, its neighbours 17% and 33%), so read the table as rough. At 20 doors (64 rows, 67%) the doors are 24 ms apart, so the close is one sweep. The mockup's brick and boss HP lose rounds at the low densities, as in round 1.

Questions: round 1's four stay open; seeing every size at once bears most on 2 (the rank-0 rooms) and 3 (the stagger at many doors). Should the stagger be a fixed time a door instead of spread over half a beat, so a big arena's close runs longer?
