---
id: 279
title: "Cannon round 4: cannons behind the Shield, fired by the paddle"
status: done
kind: explore
parent: 250
---

## Original ask
> Now for how the cannon should work:
>
> An upgrade which extra ranks increase the number of cannons arround. They are always float behind the paddle. This means you need to move the paddle and the end line, return lane, shields etc up. The cannons fire if the paddle is hit while the paddle is near the cannon.
>
> The bob should be slower and generally follow the paddle with some randomness and some bounce when colliding into each other. Use bob + breech + rail design. The gap at the front of the cannon should be transparent (right now it looks just black)
>
> An upgrade to allow the cannon to trigger frag as well.
>
> Cannon scales its damage with the base damage like anything else and has no upgrades to increase its damage. It does have an upgrade to increase its piercing.
>
> Does this make sense? How many upgrades is that?

> Behind the shield
> Near is based on the size of the paddle. If the cannon is behind the paddle.
> A fraction of th balls damage.
> The breach design with the shot as a rail and the movement of bobbing as described.
> Mock it up.

## Intent
A mockup that plays this Cannon design, with its three upgrades switchable:
- **Cannon:** each rank adds a cannon. The cannons float behind the Shield, which is behind the paddle, so the paddle, the loss line, the Return Lane and the Shield all move further into the arena to make room.
- **Firing:** when a ball hits the paddle, every cannon behind the paddle's length at that moment fires its shot along its row.
- **Movement:** a slow bob that roughly follows the paddle, with some randomness; cannons bounce off each other when they collide.
- **Look:** 270's Breech, the gap at the front of the barrel see-through rather than black, firing round 1's Rail beam.
- **Damage:** a fraction of the ball's damage, so it grows with everything that raises the ball's; nothing raises it directly.
- **Upgrades:** (1) Cannon, by rank; (2) its shots can set off Frag; (3) more piercing.

## Done when
- One gallery round plays the design: a paddle hit fires the cannons behind the paddle and not the others, with controls for the cannon count (by rank), Frag and piercing.
- The paddle end is laid out with the cannons behind the Shield, and the paddle, loss line, Return Lane and Shield moved in to make room.
- The cannons follow the paddle slowly with some randomness and bounce off each other.
- Notes give the numbers chosen and what the layout move costs the field.
- In the gallery: a new round file and its line in `plan/mockups-ball/index.html`'s `M` list (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- An upgrade whose ranks add cannons; they always float behind the paddle, behind the Shield (Original ask).
- The paddle, the loss line, the Return Lane and the Shield move in to make room (Original ask).
- A cannon fires when the paddle is hit while the cannon is behind the paddle's length (Original ask).
- The bob is slower, follows the paddle with some randomness, and cannons bounce when they collide (Original ask).
- The Breech look (270, `265-1-old-parts.js`), its front gap transparent, with the Rail shot (Original ask; 250's Decided gives the Rail).
- Damage is a fraction of the ball's damage, with no upgrade to raise it; an upgrade raises piercing; an upgrade lets the shot set off Frag (Original ask).
- Squares never circles, flat shapes, glow from bloom only, white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Whether to build a new page from 265's or add a mode to it.
- All the numbers: the fraction of the ball's damage, base piercing and its step a rank, the max cannon count, how far everything moves in, the bob's speed, follow lag and randomness, the bounce.
- How a cannon shot sets off Frag (Frag is a charge the paddle loads into a ball and spends on its next brick hits), and whether a shot crits, builds the combo or sets off anything without the upgrade.
- How a cannon shows it is behind the paddle and will fire.

## Pointers
- `plan/mockups-ball/r/265-1-cannon-one.html`: the Cannon mockup, its Shot toggle (Rail) and 277's Bob toggle; `plan/277-cannon-bob-toggle.md` Notes for the bob.
- `plan/mockups-ball/r/265-1-old-parts.js`: the Breech look; `plan/270-*.md` Notes.
- `plan/265-cannon-one-mockup.md` Notes: the page's look format and stage helpers.
- `docs/design/physics.md`: the paddle, the Return Lane and the Shield; `docs/design/levels.md`: the loss line; `docs/design/bricks.md`: Frag.

## Feedback
- "The cannons should be much looser, much slower, much more vertical / angle bob, more random, and generally more bouncy with each other." (round 2: a new gallery round, `r/279-2-...`, its M line with `g:"Cannon", gr:"5"`; round 1 stays)

- "Can you add some sliders to tune some of the movement variables. Also, it looks like the cannons shoot straight always. It should shoot the way they are aiming." (round 3, of round 2: a new gallery round, `r/279-3-...`, its M line with `g:"Cannon", gr:"6"`; rounds 1 and 2 stay. Which variables get sliders, and what an angled Rail does at the top and bottom walls, are the agent's call.)

- "For the cannon there is a 'round 2' preset. Add another preset for my current favarite values: 1.3 / 1 / 200 / 60 / 1 / 40 / 0 / 1.5 / 0.015 / 0.1 / 0.3. Also add something to make the furthest cannon from the paddle lag behind. This is meant to spread out the cannons more. What kind of variables do you think would help this?" (round 4, of round 3: a new gallery round, `r/279-4-...`, its M line with `g:"Cannon", gr:"7"`; earlier rounds stay. The values are round 3's sliders in order: Follow 1.3, Damping 1, Max speed 200, Spread 60, Wander 1, Float 40, Nudge 0, Bounce 1.5, Lean 0.015, Rock 0.1, Max tilt 0.3, as a preset beside Round 2, and the page starts on it. The planner suggested, for the lag, sliders for: Lag (each cannon further from the paddle follows more weakly than the one before), Delay (each one further follows where the paddle was a moment earlier, so they trail it), and Speed falloff (each further one has a lower top speed); build these or better ones, as sliders, at 0 for no effect. Whether "furthest" ranks the cannons by their distance to the paddle at each moment or by their place in the stack is the agent's call.)

- "The cannon I like lag at 0.6 and delay at 0.5. Add it to favorite" (round 4 updated in place, no new round: the Favourite preset gains Lag 0.6 and Delay 0.5, Speed falloff left as it is.)

- "Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete. Make a ticket to add the relevant upgrades to 232 and keep the existing layout as a preset just for posterity. Also mark 232 as needs input, not complete." (round 4, the Favourite preset, picked)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m279-1 (gallery round 279-1 in the Cannon group, gr 4; `plan/mockups-ball/r/279-1-cannon-behind.html` and its `M` line, gallery version `1798421212-ae26`; both in the working tree, not committed). A new page rather than a mode on 265's: it has no Cannon brick, no hits and no look switch, so little of 265 carried over. Controls: Cannon 0 to 5, Pierce 0 to 3, Frag, speed; `?rank=5&pierce=3&frag=true&t=20` for a still. Checked in headless Chrome: stills at every rank, mid-fire frames, and a scripted 65 s run at rank 5 with Frag (no errors; every cannon in reach at a paddle hit fired, none out of reach; shards thrown once a shot).

**Numbers chosen:**
- Cannon: 5 ranks, a cannon each. 270's Breech at full size (64 × 12), its 24-unit bore cut open (two 4-unit sides, nothing between), so the backdrop grid and bloom show through it.
- Firing: on a paddle hit, every cannon whose centre is within the paddle's current length (half of it either side of the paddle's middle, shrunk or not) fires, 0.04 s apart, nearest the hit first. Who fires is set at the hit.
- Shot: round 1's Rail along the cannon's height, instant, 50% of the ball's damage on each brick in its line. Pierce: 2 bricks, +1 a rank, 3 ranks (to 5).
- Movement: each cannon springs toward its own mark (stiffness 5.8, damping 2.2, about 2.6 s a swing, capped at 220 units/s; the paddle moves at 1,100). The mark is its place in a stack 16 units a cannon about the paddle's middle, plus two slow sines of 34 and 18 units with its own phases, so they wander up to 52 units each their own way; 2 units of sideways drift. Neighbours keep a 4-unit gap and bounce with 60% of their closing speed (slate chips on a hard knock); the walls bounce them the same.
- Mockup-only: bricks 3 HP, ball 2 damage (so a shot takes a third), a column every 4 s, Shield recharge 4 s (the game's 10 s), the paddle shrinks to 48 at least (the game's goes to 0), and it misses now and then so the Shield shows.

**My calls:**
- Frag: the paddle loads each shot as it loads a ball, 1 charge plus 1 per Magazine copy, spent on the first bricks the beam meets; each throws bricks.md's 3 shards 0.15 s later, fanned about the beam's way (right), for 50% of the shot's hit.
- A shot is a proc's hit: it never crits, never rolls Chain Lightning, sets no burn; it pays, grows the combo and sets off explosive bricks as any hit that breaks one (the mockup has none). Without the Frag upgrade it sets off nothing else.
- Showing reach: a cannon in reach is lit sky (glows), one out of reach the dim `0069aa` body, unlit. Nothing else.
- The layout moves only while a Cannon copy is owned (rank 0 in the mockup is today's layout, and switching eases it over 0.4 s).

**What the layout move costs:** everything moves 80 units (5 columns) right: Shield strips at 83 to 95, paddle 98 to 110 (face 110), Return Lane edge 160, loss line 176. The paddle lane grows from 58 to 138 units. On a 16-row level (60 columns) that is 8% of the grid; on 32 rows 4%. Two ways to pay it: (a) the grid gives up 5 columns, so the boss reaches the loss line 5 steps sooner (a shorter round, about 7 to 8% at level 1's pace), or (b) the arena zooms out to keep every column: at 16 rows the zoom goes from 1.1875 to about 1.10 (a brick 17.6 px wide, not 19), about 7% smaller.

**Questions:**
1. Is the full-size Breech right, or should the cannons be smaller (say 48 × 9, moving everything in 64 units, 4 columns)?
2. Pay for the move with (a) 5 fewer columns or (b) a smaller zoom?
3. Should the layout move only while Cannon is owned (as built), or always, so the arena never changes between rounds?
4. Is 50% of the ball's damage a brick, pierce 2 to 5, and 5 cannons the right start?

**Round 2** (the feedback: looser, slower, more vertical and angle bob, more random, bouncier): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m279-2 (gallery round 279-2, Cannon group gr 5; `plan/mockups-ball/r/279-2-cannon-loose.html` and its `M` line, gallery version `1798421777-0d6c`; in the working tree, not committed). A copy of round 1 with only the movement changed; firing, damage, Pierce, Frag and the layout are as round 1.
- Follow: spring stiffness 0.8, damping 0.45 (round 1: 5.8 and 2.2), about 7 s a swing and barely damped, so it lags, overshoots and swings back; capped at 90 units/s (round 1: 220).
- Mark: stack 26 units a cannon about the paddle's middle (round 1: 16), plus three slow waves of 50, 30 and 14 units, each cannon at its own pace (0.7 to 1.3×), up to 94 units off (round 1: 52).
- Bob: a vertical float force on each cannon (about ±12 units), and a tilt: a wobbly spring (stiffness 7, damping 1.1) toward a lean with its climb (nose up rising, up to 0.35 rad) plus a rock of 0.16 rad, hard-stopped at 0.6 rad.
- Random: a nudge every 1 to 4 s, up to 45 units/s up or down and 1.4 rad/s of tilt. It slides 8 units either way in the strip (round 1: 2).
- Bounce: 95% of the closing speed plus a 4 to 10 units/s pop (round 1: 60%), with a spin into each other's tilt; a tilted pair needs more room (32 units a radian of their tilt difference), so they knock more. Walls bounce at 90% with a tilt kick.
- Firing: a cannon levels (its tilt to a quarter) and kicks back as it fires; the Rail leaves from its muzzle, along the muzzle's height.
- Checked in node (stub canvas, 69 s at ranks 1, 3, 5) and headless Chrome stills: every cannon in reach at a paddle hit fired and no other; about 3 hard knocks a second at rank 5, 1 at rank 3.

**What it costs:** looser and slower means a cannon is behind the paddle less often. At rank 1 a paddle hit fired the cannon 21% of the time (round 1: 49%), the cannon on average 103 units from the paddle's middle (round 1: 77).

**Questions (round 2):**
5. Is this loose enough, or too loose? Two knobs move it most: the follow's stiffness (0.8) and the speed cap (90).
6. With the cannon in reach about a fifth of the time at rank 1, should reach grow (say, a cannon fires if any part of it is behind the paddle), or is a rare shot fine?

**Round 3** (the feedback: sliders for the movement, and shots the way the cannon aims): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m279-3 (gallery round 279-3, Cannon group gr 6; `plan/mockups-ball/r/279-3-cannon-tune.html` and its `M` line, gallery version `1798422258-9350`; in the working tree, not committed). A copy of round 2 with only these changes; the movement starts at round 2's numbers.
- Sliders (each starts at round 2's value; the Round 2 button puts them all back): Follow (spring stiffness, 0.1 to 6), Damping (0 to 3), Max speed (20 to 300 units/s), Spread (the stack's gap, 0 to 60), Wander (a scale on the three waves, 0 to 2), Float (the bob's force, 0 to 40), Nudge (the random kick, 0 to 120; its tilt kick scales with it), Bounce (0 to 1.5 of the closing speed; the pop scales with it), Lean (tilt a unit/s of climb, 0 to 0.015), Rock (0 to 0.5 rad), Max tilt (0 to 1 rad). Any of them also takes a URL key (`k`, `damp`, `vmax`, `space`, `wander`, `float`, `kick`, `bounce`, `lean`, `rock`, `amax`). Under them, a running count of the share of cannons in reach at a paddle hit, to see what a setting costs in shots.
- Aim: a cannon no longer levels as it fires; it fires along its barrel from the muzzle and kicks back along it (40 units/s). At round 2's tilt (up to 0.6 rad) a shot leaves up to 34° off level.
- Walls (my call, with a toggle): Bounce, the default, reflects the beam off the top and bottom walls, up to 4 times, until it has met its pierce of bricks or reaches the back wall, so a steep shot still lands; Stop ends it at the first wall it meets. Bricks are found by a ray test along each leg, in the order the beam meets them; Frag's shards fan about the beam's way at the brick it hits.
- Checked in node (stub canvas, 69 s at ranks 1, 3 and 5, both wall modes, and a tuned set) and in headless Chrome stills: every cannon in reach at a paddle hit fired and no other; nearly every shot left at an angle, and some bounced off a wall.

**Questions (round 3):**
7. Should the beam bounce off the top and bottom walls, or stop at them?
8. Once you have movement you like, the slider values (or the URL) are what I need for the next round or the build.

**Round 4** (the feedback: a preset for the owner's favourite values, and something to make the furthest cannons lag so they spread out): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m279-4 (gallery round 279-4, Cannon group gr 7; `plan/mockups-ball/r/279-4-cannon-lag.html` and its `M` line, gallery version `1798423169-1203`; in the working tree, not committed). A copy of round 3 with only these changes.
- Presets: Favourite (Follow 1.3, Damping 1, Max speed 200, Spread 60, Wander 1, Float 40, Nudge 0, Bounce 1.5, Lean 0.015, Rock 0.1, Max tilt 0.3) beside Round 2; the page starts on Favourite, and the preset in use is lit until a slider moves. Four of those values sat at the top of their sliders, so those ranges are wider: Spread to 120, Float to 80, Bounce to 2, Lean to 0.03.
- Lag sliders, all 0 for no effect (URL keys `lag`, `delay`, `fall`). Each acts once per rank further from the paddle:
  - Lag (0 to 0.6): the follow's pull times (1 − Lag) a rank, so at 0.3 the furthest of 5 pulls at a quarter of the nearest.
  - Delay (0 to 1.5 s): follows where the paddle was that many seconds earlier a rank, so the far ones trail it like a tail.
  - Speed falloff (0 to 0.5): top speed times (1 − falloff) a rank.
- "Furthest" (my call): ranked by distance to the paddle at each moment, nearest 0, not by place in the stack: the stack's centre drifts off the paddle with Wander, so its place says little about who is far. A rank eases over about half a second, so two cannons swapping places don't jerk. It also feeds itself: a cannon that falls behind follows more weakly and stays behind, which is the spread asked for.
- The reach line now also gives the average spread (top cannon to bottom) and both counts start over when a slider or preset changes, so a setting can be read on its own.
- Checked in node (stub canvas, 69 s at rank 5) and headless Chrome stills. At rank 5 on Favourite the spread averages 236 units with the lag sliders at 0; Lag 0.3 gives 256, Delay 0.5 gives 273, all three (0.3, 0.5, 0.25) 289; share in reach at a paddle hit goes from 25% to 21%. Speed falloff alone barely moves the average (237): with Max speed 200 the cap rarely bites, so it shows only in fast sweeps.

**Questions (round 4):**
9. Which of Lag, Delay and Speed falloff spreads them the way you mean? Delay reads most like a trailing tail; Lag most like stragglers.
10. Spread costs shots (fewer cannons behind the paddle at a hit). Is that trade fine, or should reach grow as they spread?

**Round 4, updated in place** (the feedback: Lag 0.6 and Delay 0.5 into Favourite): the Favourite preset, which the page starts on, now also sets Lag 0.6 and Delay 0.5; Speed falloff stays 0, and Round 2 is unchanged. Same link, https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m279-4 (gallery version `1798423391-52de`; the round's file and its `M` note in the working tree, not committed). Lag 0.6 is the top of its slider, so at rank 5 the furthest cannon pulls at 0.4⁴, about 3% of the nearest, and with Delay 0.5 it follows where the paddle was 2 s earlier.

**Question (round 4, update):**
11. Lag sits at the top of its slider (0.6). Should its range go higher, or is 0.6 where you want it?
