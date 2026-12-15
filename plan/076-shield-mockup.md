---
id: 076
title: Mockup of the Shield on the loss line
status: done
kind: explore
parent: 070
blocked_by: [071]
---

## Original ask
> I want to theory craft a dramatic shift in how the upgrades generally work so that they are more like more casual incremental roguelites.

(The Shield was Claude's proposal in the chat: a wall on the loss line that recharges, in place of the Valve power. The user didn't object.)

## Intent
In the ball build, the Valve stops being a power you catch and fire, and becomes a Shield on the loss line that stands, breaks and recharges on its own. The mockup shows its three states and how each reads, so the user can judge it.

## Done when
- A round in the gallery animates the Shield standing, a ball bouncing off it, breaking (on what condition is the mockup's call) and recharging, in a few variants.
- The recharge reads without numbers or text.
- It doesn't hide the loss line or a brick about to cross it.
- Notes say what breaks it and how it recharges in each variant, and the questions for the user.

## Decided
- See 070's Decided.

## Your call
- What breaks it (time, a number of bounces, a brick touching it) and how recharging shows.
- Its colour, within 060's decisions so far.

## Pointers
- `docs/design/bricks.md`: "Powers", the Valve.
- `docs/art.md`: the loss line, the Valve's wall.
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen.

## Feedback
> 76: Lets use option C but put it just behind the bumber as a sort of failsafe. Move the paddle and the loss line up if needed.

## Notes
Round 1 (`plan/mockups-ball/r/076-1-shield.html`, [#m076-1](https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m076-1)): three live rounds, each a ball, a paddle that tracks it and a field one column from the loss line (so the line glows), with the Shield in front of the line.

- **Where it sits:** 12 units wide like today's Valve, its face 4 units *left* of the loss line, so the 2 px red line and any brick about to cross it stay clear on its right. The line is drawn over it. Balls going right pass; balls going left bounce off its face.
- **Colour:** blue `0098dc` (060: "a positive effect for the player"), dim `00396d`. Standing: a 4-unit lit face on an 8-unit dim body (the Valve's build, no chevrons). Broken: gone, with blue squares. Recharging: a dim body growing from the middle out with a lit cap at each growing end; when it reaches full length it flashes and the lit face returns. Lit means solid, dim means charging; no numbers or text.
- **A, One save:** one wall the board's height. Any bounce breaks the whole wall; it recharges in 5 s.
- **B, Segments:** eight segments, one per brick row pair (64 units). A bounce breaks only the segment it hit; each recharges on its own in 4 s, so balls slip through the gaps to the paddle.
- **C, Layers:** three lit strips (3 units each), face strip on the right. A bounce takes one; each comes back in 2.5 s, the next one growing dim from the middle. The field advances every 3 s here, and a brick reaching the line shatters on the Shield and takes every layer left. Mockup shortcut: with the Shield down, a step that would reach the line waits, so the loop never loses (in the game it would lose, as now).
- **Loop shortcuts:** in A and B broken bricks regrow after 8 s and the boss's HP refills, so it runs forever; C's field is endless and has no boss.

Questions:
1. A, B or C, or a mix (such as B's segments with C's brick rule)?
2. As drawn (and as the Valve did), a standing Shield takes every ball before the paddle can, so the paddle idles while it is up. Is that wanted, or should it catch only balls the paddle misses (which means it sits behind the paddle, not on the loss line)?
3. Should a brick reaching the line break the Shield and save the round (C), or does the Shield guard against lost balls only?
4. Recharge in seconds (as drawn), or by play (bricks broken, hits)? Upgrades would then raise the recharge rate, the segment or layer count, or the hits a piece takes.
5. Blue reads as the player's; does the lit-face/dim-body build read as "solid" vs "charging" in motion, or does the charging fill need to be brighter?
