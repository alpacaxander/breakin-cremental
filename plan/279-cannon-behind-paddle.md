---
id: 279
title: "Cannon round 4: cannons behind the Shield, fired by the paddle"
status: running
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

## Notes
