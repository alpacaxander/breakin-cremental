---
id: 278
title: "Black hole round 4: the crit-streak design, entry and exit holes"
status: done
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

- "Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete. Make a ticket to add the relevant upgrades to 232 and keep the existing layout as a preset just for posterity. Also mark 232 as needs input, not complete." (281's Spaghetti picked)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m278-1 (gallery round 278-1, `plan/mockups-ball/r/278-1-black-hole-crit.html`, gallery version `1798420512-574a`; the page and its gallery line are in the working tree, not committed). A new page built from 264's: only the Old look, its rules replaced. Headless Chrome stills through a full cycle (`?go=1&seed=7&guide=1&t=8..11`; boss case `?go=1&seed=3&boss=1&feed=3&make=1&mass=1&need=2&crit=.75&guide=1&t=4..9`) and 15 to 20 s live runs show no console error.

Numbers chosen:
- **Streak:** crit 50% in the mockup (25/50/75 switch), so a streak of 3 comes every 15 or so hits. A ball's hit on a brick or the boss rolls its crit; a crit counts, a non-crit resets to 0; the hole's damage never rolls and never touches the streak. Each ball shows its streak as small squares over it (dark empty, sky lit). A crit does double damage and swells the ball to 22 units for 0.14 s (art.md's crit).
- **Entry hole:** the old look (264) at size s from 1 to 2.5: a square of 24 × s, damage reach 64 × s (276's quarter hit every 0.25 s; broken bricks are swallowed), pull 160 + 64 × (s − 1) units at 264's strength. Opens at the ball's position on the hit and takes that ball at once. Each ball taken: +25% size (Mass: +50%) and its time set back to 4 s. Held balls go round a square path inside it as 5-unit white squares; the frame glows wide while it holds any; the centre blinks in its last second.
- **End:** kept 276's blast: 0.12 s after it collapses, a full hit on every brick within twice its damage reach.
- **Exit hole:** opens 0.35 s after, at a random spot in the zone, clear of bricks if 20 tries find one: the back 25% of the arena (x from 714 to the back wall), or with the boss the 25% in front of its face. The entry inside out: a dark-blue square with a lit sky edge and a dark centre, dim rings rising out of it (the pull rings run backwards), 32 units, fixed size. First ball at 0.4 s, then one every 0.3 s in the order taken; the next ball's way grows as a dashed line before it goes; collapses 0.3 s after the last. No damage, no pull.
- **Direction:** each ball leaves along its velocity at the moment it was taken (turned to the minimum angles). For the opener that is its way after bouncing off the brick that made the streak; a brick ball leaves along the line from the brick to the hole's centre.
- **Accretion:** +3%, +6% or +9% size a brick the hole breaks (ranks 1 to 3); no time added.
- **Rebirth:** every 3rd brick the hole breaks becomes a ball, held with the rest (16 balls at most). It neither grows the hole nor sets its time back, or with Accretion the hole would never end.
- Upgrade names (Hair Trigger, Mass, Accretion, Rebirth) are placeholders.
- Controls: Hair Trigger, Mass, Accretion 0 to 3, Rebirth, Boss Out/In, Crit, Reach (pull reach, damage reach and the exit zone, dashed), View Field/Close (follows the hole), 1×/¼×, Crit streak (the next free ball's next hits crit until its streak is done).

The open questions, as the mockup does them:
- **All balls held:** nothing is lost; the round waits for the exit (the mockup has no loss).
- **A second entry hole:** no. While the entry, the wait or the exit stands, a streak that completes is spent and opens nothing.
- **A ball just fired out:** starts at streak 0 and can build a new one at once; it can open a hole only once the exit has collapsed.
- **Brick balls:** vanish when lost (the two first balls come back on the paddle, mockup only).

Questions:
1. Does the cycle read right: streak, entry eating balls and bricks, exit giving them back one by one?
2. The sizes and timings: 4 s, +25% (+50%) a ball to 2.5×, Accretion 3/6/9% a brick, Rebirth every 3rd brick, the exit's 0.3 s between balls?
3. Should brick balls also grow the hole and set its time back, as balls taken do? (The mockup says no, to keep the hole from living forever.)
4. Keep the blast at the entry's end, or drop it now that the hole deals damage all along?
5. The exit's look: is the inside-out square different enough from the entry?
