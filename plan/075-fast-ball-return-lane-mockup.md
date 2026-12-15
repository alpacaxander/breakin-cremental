---
id: 075
title: Mockup of a fast ball, the Return Lane and overkill
status: done
kind: explore
parent: 070
blocked_by: [071]
---

## Original ask
> Upgrades that revolve around speeding balls up

## Intent
Ball speed is the ball build's attack speed, but a fast ball is hard to return. The proposed Return Lane, a band by the paddle where the ball slows, would keep it playable. The mockup shows a ball at a few speed upgrades, the lane in a few looks, and overkill carrying through bricks, so the user can judge whether the lane works and how it should look. It should be playable with the mouse.

## Done when
- A round in the gallery has a playable arena slice: the paddle follows the mouse, and the ball's speed can be set to a few steps (base and upgraded).
- The Return Lane can be turned on and off, with its width, its slowdown and a few looks (visible band, edge marks only, nothing).
- The ball's trail shows its speed.
- Overkill is shown: a hit with damage to spare carries on into the next brick.
- Notes list the questions for the user, among them whether the lane is wanted at all.

## Decided
- See 070's Decided: the round ends when the balls are lost; there is no respawn.

## Your call
- Speed steps, lane width and slowdown. Keep them tunable on the page.
- How the ball enters and leaves the lane (a step or eased).
- How overkill looks.

## Pointers
- `docs/design/physics.md`: the ball's speed, boosts, the paddle.
- `docs/art.md`: the ball and its trail, the paddle.
- `src/sim/round.gd`: `speed_of`, the ball's speed and boost.
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen.

## Feedback
> 75: I don't like the concept of the overkill. Scrap it. The Slow should be a cap which goes 1 -> .75 -> .5 based on number of upgrades of this type. Step edge. inbound only. B, edge.

## Notes
Round 1 is in the gallery: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m075-1 (file `plan/mockups-ball/r/075-1-fast-ball.html`). It is a playable 16-row slice: the paddle chases the mouse at paddle speed, a click launches, and the round ends at BALL LOST (a click starts a new one). Pairs of brick columns run back from the loss line with HP growing with depth (1 + column ÷ 4, so 2 at the front to 12 at the back); broken bricks come back after 3 s so it never runs dry, and coins count the HP broken. No advance, boss or combo.

What I chose (Your call):
- **Speed steps:** ×1, ×1.5, ×2, ×3, ×4 of today's 500 units/s (×4 is 2000). Paddle speed is a slider from today's 600 to 1800, since it is the other answer to a fast ball. Damage is a slider, 1 to 12, default 4.
- **Lane width:** measured from the arena's left edge, default 80 units (the paddle's face is at 30, the loss line at 94), slider 32 to 240.
- **Slowdown, two ways (on screen as X and Y):** X caps the ball at a multiple of base speed in the lane (default ×1: a ball at any speed returns at today's speed, so upgrades never make returning harder; at ×1 speed it does nothing). Y cuts the speed by a share (default 50%: a faster ball still returns faster).
- **Entering and leaving:** Step (the speed changes at the edge) or Eased (a smoothstep over the lane's outer 32 units). Band A's fill fades over the same 32 units when eased. Way: Both (slow in and out) or Inbound (only while moving toward the paddle, so the ball leaves the paddle at full speed).
- **Looks:** A a band of dim player cyan `134c4c` at 55%, B edge marks only (a dashed 2-unit line of `134c4c` at the lane's edge), C nothing.
- **Trail:** today's look (squares 13 units apart along the path, 11 to 5 units, 44% to 8%), with its count at 7 × the ball's current speed ÷ base, so ×4 has 28 squares, and it visibly shortens as the ball enters the lane.
- **Overkill:** the hit deals the ball's damage; damage beyond the brick's HP is carried and the ball passes through without turning, dealing only the carry to the next brick it touches, until a brick holds or the carry is spent exactly, where it bounces. Any bounce (brick, wall, paddle) drops the carry. A punches through (the break's squares thrown on along the ball's way, out of the far face, as Pierce's are); B adds each hit's damage as a pop-up number (24 px Jersey 10, primary text) and a short lit streak through each brick punched.

Questions:
1. Is the Return Lane wanted at all, or is Paddle Speed (or a higher cap on the paddle) enough answer to a fast ball?
2. If wanted: X (cap at a speed, returns never get harder) or Y (cut by a share, faster balls stay harder)?
3. Step or Eased at the lane's edge, and slow both ways or inbound only?
4. Which look: A band, B edge marks, or C nothing? And the width: should it end at the loss line (94) so the lane and the line are one place?
5. Overkill: A (squares only) or B (with damage numbers and the streak)? Should damage numbers show on every hit in the ball build, not only on overkill?
6. Should the carry survive a bounce off a wall, or only carry straight on into the next brick as here?
7. The speed steps: is ×4 the right ceiling to design to, or should speed go higher?
