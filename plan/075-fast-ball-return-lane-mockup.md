---
id: 075
title: Mockup of a fast ball, the Return Lane and overkill
status: ready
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

## Notes
