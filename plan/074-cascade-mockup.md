---
id: 074
title: Mockup of a full proc cascade at full heat
status: done
kind: explore
parent: 070
blocked_by: [071, 073]
---

## Original ask
> Ways to multiply damage with explosions and chain reactions of sorts

## Intent
The ball build's hook is one hit setting off a cascade, procs rolling procs, that clears the screen. The mockup shows that on a late field at full combo heat, with the looks the user picked in ticket 073, to judge whether it feels big and whether the ball still reads through it.

## Done when
- A round in the gallery animates a cascade on a late field at full heat: a hit that rolls an Explosion, which rolls Lightning, which rolls Frag, and so on, each step 0.15 s after the one before.
- The ball can be followed through it; a toggle or slow motion helps check that.
- The play screen has no power queue.
- Notes list what the user should judge and what was left out.

## Decided
- The procs' looks are those 073's Feedback picked.
- See 070's Decided.

## Your call
- The field, the level and how long the cascade runs.
- How the combo's heat and the bloom push the effects at full heat (from `docs/art.md`, "Effects").

## Pointers
- `plan/073-proc-effects-mockup.md`: its Feedback and Notes, and its round in the gallery.
- `docs/art.md`: "Effects", the combo's heat.
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen.

## Feedback
> 1. What is the purpose of long vs short cascade? What does this question refer to? How effective cascade should be?
>
> 2. I can follow just fine
>
> 3. I don't understand this question either.
>
> 4. Combo effects should be consistant for any kind of hit so cascade / effects should count like normal.
>
> 5. Yes, share a cap

Answered 2, 4 and 5 on 2026-12-15; 1 and 3 explained back, waiting on the answer.

> 1. The cascade upgrades should look like: 
> - 1: Procs have a chance to trigger a single secondary proc. (secondary procs cannot trigger more procs)
> - 2. Procs have a chance to trigger more procs recursively.
>
> As a balance test we want proc chance to be low enough that the chaining is possible but doesn't go on forever. This should just be math checks. 
>
> 3. A, yes

Closed on 2026-12-15. The Cascade rules went to 089; heat A, the shared shake cap and "proc hits count as any hit" went to 078's Decided.

## Notes
Round 1 (`plan/mockups-ball/r/074-1-cascade.html`): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m074-1

The settled play screen (047-4) with no power queue, live and looping. Level 3, Checkerboard (20 rows, zoom 0.95), late: the front eaten into and a column from the loss line, brick HP growing with depth (11 to 32, the hole shows what's lost), the boss's front in view. The combo is at 212 (full heat, ×43). A perfect paddle plays the ball at 560 units/s. Its first hit crits (Crit A) and rolls an Explosion; that Explosion rolls Lightning, the Lightning rolls Frag, then Explosion, Burn, Lightning. After those six forced steps, only the chances roll. Each step lands 0.15 s after the hit that rolled it, and each Lightning jump is a step too.

- **Looks:** 073's picks. Explosion C, Lightning as round 3's mix (round 1, wide, pixel, centre, flicker, forked, 0.15 s, from the brick, reach 90 to 200, 4 jumps), Frag C, Burn C, Crit A.
- **Rules (my numbers):** every hit on a level brick, whatever its source, grows the combo and rolls each proc: Explosion 7%, Lightning 6%, Burn 5% a hit, Frag 35% a break. Damage: ball 6, crit ×4, Explosion 8 (its area is today's blast), Lightning 10 a jump, Frag 5 a needle, Burn 3 a tick. The loop ends 2.5 s after the cascade goes quiet, or at 11 s.
- **Cascade** scales the chances: Short ×0.55 (about 2 s, 30 bricks), Long ×1 (5 to 8 s, the whole field), Screen ×1.6 (the field gone in about 3 s).
- **Heat (my call), A and B:** A grows the procs as art.md grows every effect at full heat: twice the squares, rings 1.3×, squares 30% further, the Explosion's and the Lightning's shake doubled. B holds the procs at their base size and leaves the heat to the combo's own effects. Both keep the procs blue: the heat shows in the combo's marks, the multiplier steps, the milestone stamps and the bloom, not as a tint on the procs. The bloom follows the heat to 70% of its range, as art.md says.
- **Combo:** 212 starts at full heat. From 1 starts a fresh combo, so the heat climbs during the cascade.
- **To follow the ball:** Speed has ½×, ¼× and Pause. Under Effects, Procs only hides the combo's effects and Dim draws every effect at 35% while the ball stays full.

Judge:
1. Does a Long cascade feel big? Is Short too small to be worth a node, and is Screen too much?
2. Can you follow the ball at 1× through a Long cascade? If not, what loses it: the procs, the combo's effects (compare Procs only) or the shake?
3. Heat A or B?
4. The multiplier step's plus fires every 5 hits, so a cascade of 700 hits draws about 140 of them, and the milestone stamps (250, 350 ...) come every few seconds. Should combo effects thin out when the hits come from procs? (I left them as art.md has them.)
5. The shake pins near its top through a Long cascade, since each Explosion and jump adds to it. Should procs share a cap, as breaks do?

Left out: the advance (the field stands still), overkill, the Shield, the Return Lane, coins (a combo's coins arrive at its cash-out), proc hits on the boss, the cash-out and sound.
