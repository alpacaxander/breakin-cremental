---
id: 278
title: "Black hole round 4: the crit-streak design, entry and exit holes"
status: running
kind: explore
parent: 255
---

## Original ask
> Ok here is how I think the blackhole should work. It uses the old look with damage. It is triggered when a ball triggers 3 critals in a row with a later upgrade that makes it only require 2. The black hole spawns where the the last hit took place. The balls that colide with the black hole, including the one that spawned it, are taken into the black hole and stay there. This also increses the size of the black hole and reset its durration. An upgrade can increase the size of this increase. Once the black hole is done it will create a second, different, black hole which shoots out all of the black holes consumed. This second black hole can only spawn in the back 25% of the arena or the 25% of the arena in front of the boss if the boss is there. This second black hole is different as it does not do damage and only stays in play for a little bit to shoot out the balls one at a time then collapse. Does this make sense? How many upgrades did I describe?

> Only the normal crit chance hit is counted, no other procs.
>
> Add an upgrade to allow destroyed bricks to grow the hole a little bit as well with a few ranks to increase this amount. And another that will turn bricks into more balls as it consumes them.
>
> Exit direction how they entered the hole.
>
> Yes, make a mockup.

## Intent
A mockup that plays this Black Hole design, with each of its five upgrades switchable so they can be seen working:
- **Black Hole:** a ball whose own hits crit 3 times in a row opens a hole where the last of those hits landed. Only the ball's normal crit counts; procs neither count nor break the streak *(assumed: a proc hit is ignored, a non-crit ball hit resets it)*.
- **The entry hole:** the old look, dealing damage. Every ball that touches it, the one that opened it included, is taken in and held. Each ball taken grows the hole and restarts its timer.
- **The exit hole:** when the entry hole's time runs out, a second, different hole opens in the back 25% of the arena (the 25% in front of the boss if the boss is in the arena). It does no damage, fires the held balls out one at a time, each the way it entered, then collapses.
- **Upgrades:** (2) 2 crits in a row instead of 3; (3) more growth for each ball taken; (4) bricks the hole destroys grow it a little, a few ranks raising the amount; (5) bricks the hole consumes become more balls *(assumed: held with the rest and fired out by the exit hole)*.

## Done when
- One gallery round plays the design from a crit streak through the entry hole to the exit hole emptying and collapsing, with controls for the five upgrades (the ranked one by rank).
- The exit hole is placed in the back 25%, or in front of the boss when the boss is there, with a way to show both cases.
- Every ball leaves the exit hole in the direction it entered the entry hole.
- Notes give the numbers chosen and answer the open questions below with what the mockup does.
- In the gallery: a new round file and its line in `plan/mockups-ball/index.html`'s `M` list (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- The entry hole uses the old look, with damage (Original ask).
- Trigger: 3 crits in a row from the ball's normal crit chance; no proc counts. An upgrade lowers it to 2 (Original ask).
- It opens where the last hit took place (Original ask).
- Balls that touch it are taken in and stay there, the spawning ball included; each grows it and resets its duration. An upgrade raises the growth (Original ask).
- Destroyed bricks grow the hole a little, through an upgrade with a few ranks that raise the amount (Original ask).
- An upgrade turns bricks into more balls as the hole consumes them (Original ask).
- When the entry hole is done, a second hole opens in the back 25% of the arena, or the 25% in front of the boss if the boss is there. It does no damage, stays a short time, fires the balls out one at a time in the direction they entered, then collapses (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Whether to build a new page from 264's or add a mode to it.
- All the numbers: crit chance in the mockup (high enough that streaks happen), base size and duration, growth per ball and per brick, the exit hole's stay and firing interval, and whether a pull draws balls in.
- The exit hole's look (different from the entry hole's), and how a held ball shows inside the entry hole.
- Whether the entry hole still blasts at its end as 276's Damage did.
- Open, for Notes: while every ball is held, the round is not lost *(assumed)*; whether a second entry hole can open while one is open; whether a ball just fired out can start a new streak at once; whether balls made from bricks last the round or vanish when lost.

## Pointers
- `plan/mockups-ball/r/264-1-black-hole-looks.html`: the Old look and the Damage toggle (276's Notes in `plan/276-black-hole-toggles.md` give its numbers).
- `plan/264-black-hole-one-mockup.md` Notes: the old design's rules and the old look as drawn.
- `docs/design/bricks.md`: crit; `docs/design/levels.md`: the boss and the moat, for "in front of the boss".

## Feedback

## Notes
