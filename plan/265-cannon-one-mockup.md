---
id: 265
title: "Cannon round 3: the old design revived, every look in one mockup"
status: done
kind: explore
parent: 250
---

## Original ask
> For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look.
>
> Do the same for cannon. Also include some new variations of 'cannon drone'.

## Intent
One Cannon mockup for choosing its look. It plays the Cannon as the game last had it (tickets 038 and 055, before 081 cut it): a Cannon brick that, broken, drops a small cannon that falls to just right of the loss line, sets up there and fires a piercing shot right along its row each time a ball hits it, until its hits run out. *(assumed: "revive that design" means its behaviour; the look is what the mockup decides.)* A switch picks the look: the old one, as `docs/art.md` had it then, round 2's four (251 Turret, 252 Drone, 253 Lens, 254 Coil), and the new Drone variations 266 to 268 add.

## Done when
- One gallery round plays the revived Cannon, with a control that switches between the looks on the same play.
- The old look is drawn as art.md had it at ec2db74, and round 2's four as their rounds draw them, fitted to the revived behaviour.
- 266, 267 and 268 can each add one Drone variation to the switch at the same time without touching the page or each other's file (for example a file each the page loads, a missing one adding nothing). Notes say the file each writes and the format.
- Notes say what was revived (numbers included) and anything a look had to change to fit.
- In the gallery: a new round file and its line in `plan/mockups-ball/index.html`'s `M` list (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- Revive the last Cannon design; all the Cannon mockups in one, for deciding the visual look; new variations of the Drone (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- The shot: the old 6 × 6 blue shots, round 1's Rail beam (250's Decided), or a toggle between them.
- Whether round 2's other trigger (the paddle being hit) stays as a toggle beside the revived one.
- How each look fits a cannon that falls and sets up by the loss line (round 2's looks sat in different places).

## Pointers
- `git show bdb6141:plan/038-cannon-brick.md`, `git show 03243b8:plan/055-cannon-on-a-ball.md`, `git show ec2db74:docs/design/redesign.md` (its "Cannon" row): the last design.
- `git show ec2db74:docs/art.md`: its Cannon, Cannon shot, Cannon firing and Cannon shot ending rows (lines 60, 61, 158, 159), the old look.
- `plan/mockups-ball/r/251-1-cannon-turret.html`, `252-1-cannon-drone.html`, `253-1-cannon-lens.html`, `254-1-cannon-coil.html` and their tickets' Notes: round 2's looks. `plan/250-cannon-on-the-board.md`: round 2's brief.

## Feedback
- Approved: asked for directly.

- "The breach design with the shot as a rail and the movement of bobbing as described." (the full design went to 279)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m265-1 (gallery round 265-1, `plan/mockups-ball/r/265-1-cannon-one.html`, gallery version `1798416103-f6b7`; the round and its gallery line are in the working tree, not committed). Checked in headless Chrome: stills of every look in play, Rail with Both, and the close-up strip.

**Revived** (038, 055; numbers from `data/balance.tres` and `data/kinds/` at 03243b8): a Cannon brick of 1 HP that pays as a level brick; whatever breaks it (ball, shot, proc) lets out a cannon drawn at half size that moves left at 250 units/s through everything, stops with its paddle-side end 4 units right of the loss line (`CANNON_GAP`) on its row and is set up there, unturned, firing right, solid from then on, with 5 hits. It stays put while the field advances under it. One that would set up on a ball waits until the ball has left (055); one landing on a row that has a cannon adds its 5 hits to it. Each ball touch fires a shot and spends a hit; it is gone as its last goes. A brick crossing the loss line breaks and lets nothing out. The old shot: 6 × 6 at the ball's base speed (500), pierce 4 HP (`shot_pierce`; Cannon Pierce +2 a copy), a brick with more HP than is left takes what is left and stops it, the back wall ends it; firing and ending effects as art.md had them at ec2db74. Mockup numbers: bricks 2 HP, 6% Cannon bricks (18% in the first columns so drops come early), a column every 2.2 s.

**My calls:**
- Shot: a toggle, Shots (the old 6 × 6, the default) or Rail (round 1's beam: 200% a brick, Pierce 6, 0.4 s fade). The firing flash follows the shot: the old ring and 3 squares for Shots, round 1's muzzle for Rail.
- Trigger: a toggle, Hit (the old one, the default), Paddle (each catch fires every standing cannon, 0.04 s apart) or Both.
- Every look sits at the old spot (box centre 4 units plus half its width right of the loss line, on its row's centre, kept inside the field), drawn at half size while falling and growing to full in 0.15 s with a ring as it sets up. The ball bounces off every look. Wind-ups and charges are gone: the revived Cannon fires as it is hit.
- The Cannon brick: dim sky (`0069aa`, unlit) with a small lit barrel pointing right, its bore open at the end; the same for every look.

**What each look had to change:**
- Old: drawn as art.md had it (64 × 12 lit bar, 4-unit bore down the 24 units at the firing end, 3-unit kick easing home over 0.12 s). It shows no hits left, as then.
- Turret (251): plates A Quarters only. No reload: its charge light shows the hits left, emptying a fifth a shot. It no longer rides the field or powers down at the loss line.
- Drone (252): no drift after the ball; it flies itself to its spot and hovers with the 3-unit bob, leaning toward the ball and levelling as it fires. Solid now (in 252 the ball passed through). Its 3 cooldown pips are 5 hit pips.
- Lens (253): always faces right (the old Cannon fires only right); the struck face still flashes. 5 hit pips; the Paddle 3-catch counter is gone. The sight dashes show where the shot would stop, Shots or Rail.
- Coil (254): 5 segments, not 4, lit bottom up for the hits left; each shot drains the top lit one into the port. Its port is on its row's centre (off the column's middle on the top and bottom rows, where it is kept in the field). At 128 tall, coils on neighbouring rows overlap.

**For 266, 267 and 268** (each writes one file, touching nothing else; the page already loads all three and a missing one adds nothing):
- 266 Swarm: `plan/mockups-ball/r/265-1-drone-swarm.js`
- 267 Tether: `plan/mockups-ball/r/265-1-drone-tether.js`
- 268 Gunship: `plan/mockups-ball/r/265-1-drone-gunship.js`

Format: the file pushes one look, `(window.CANNON_LOOKS ??= []).push({id, name, ticket, w, h, about, draw(s, c, p), update?(s, c, dt), fire?(s, c, x, y), muzzle?(c)})`.
- `id` unique (`swarm`, `tether`, `gunship`); `name` is the button's text; `about` the line shown beside the play.
- `w`, `h`: the solid box in units (the ball bounces off it), centred on the cannon's spot; it also sets the spot (4 units plus `w / 2` right of the loss line).
- `draw(s, c, p)`: draws in the look's own units, the origin at its box's centre; the page scales it (half while falling). `c`: `{x, y` (its row's centre), `by` (its box's centre), `state` (`'fall'`, `'wait'` or `'set'`), `hits`, `fireT`, `hitT`, `hitFace` (angle of the face the ball hit), `my` (an object for the look's own state)`}`. `p`: `{t` (clock), `since` (s since it fired), `hitAgo`, `dy` (its row's centre less its box's centre, in its units), `falling}`. Shots leave from `[w / 2, dy]` unless `muzzle(c)` returns another offset from the box's centre.
- `s` is the stage: `s.rect(x, y, w, h, colour, alpha = 1, lit = true)`, `s.box`, `s.line`, `s.turn(cx, cy, ang, f)`, `s.ring`, `s.spark`, `s.burst`, `s.pool`, `s.exhaust`, `s.drone(x, y, p)` (252's drone: `rot`, `charge`, `ready`, `pips`, `pipsN`, `lift: [a, b]`, `rear`, `t`), `s.C` (the colours: `sky`, `skyDim`, `hot`, `base`, `slate`, `inset`, `wall` and others), `s.HITS` (5), `s.rng()`, `s.clock`, `s.reach(c)` (x where its shot would stop). `s.ball` is `{x, y, vx, vy}` in play and `null` in the close-up strip.
- `update(s, c, dt)` runs every step for every cannon (falling too); `fire(s, c, x, y)` adds effects at the muzzle as it fires (the page's flash plays anyway).
- Check it with `?look=<id>&t=20` (a still at 20 s). The page reads the files when it loads, so each file goes to the gallery with publish_files under `r/` beside the round.

**Questions:**
1. Which look?
2. Shots or Rail?
3. Hit only (as before), or Paddle too?
4. Should a look show its hits left (the Old one doesn't)?
