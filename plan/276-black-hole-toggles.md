---
id: 276
title: "Black hole mockup: Teleport and Damage toggles"
status: done
kind: build
parent: 255
---

## Original ask
> Give me a toggle for the black hole teleport and the black hole damage

(Of 264's Black hole mockup, `plan/mockups-ball/r/264-1-black-hole-looks.html`.)

## Intent
Two toggles in 264's mockup: Teleport, turning on and off a hole sending a held ball out of another hole, and Damage, turning on and off the holes hurting bricks. *(assumed: Damage off is today's revived behaviour, where holes hit no bricks.)*

## Done when
- A Teleport toggle and a Damage toggle are in the panel, and each changes the play while it runs.
- With Damage on, the holes hurt bricks in a way that shows on the field, in every look (the eight now in the Look switch).
- The looks that lost their brick effects when the old design was revived (264 Notes: debris, swallowing, the blast) may show them again with Damage on.
- Checked in headless Chrome with each look, both toggles on and off, with no error.
- The page is committed with the ticket and published to the gallery alone (re-read the live version just before). Look files are not touched.

## Decided
- A toggle for teleport and one for damage (Original ask).

## Your call
- How Teleport sits beside the existing Wormhole control (0 to 3): for example Teleport off forcing no teleport, on using the Wormhole count, or replacing the control.
- What Damage does and its numbers: a starting point is round 1's proc (227 Notes: pulses every 0.25 s in reach, feeding on what it swallows, the collapse's blast).
- UI text minimal: the toggles' names only.

## Pointers
- `plan/264-black-hole-one-mockup.md` Notes: the revived behaviour and what each look changed.
- `plan/272-black-hole-look-files.md` Notes: the look files and what the page lends them.
- `plan/227-black-hole-proc-mockup.md` Notes and `plan/mockups-ball/r/227-1-black-hole.html`: round 1's damage.

## Feedback
- Approved: asked for directly.

## Notes
Page updated in the gallery (`plan/mockups-ball/r/264-1-black-hole-looks.html`, version `1798419197-270d`); look files untouched. Headless Chrome stills of all eight looks with Teleport and Damage each on and off, at t=3 and t=6.4 (`?hit=1&bh=3&worm=2&tele=1&dmg=1&seed=7&look=<id>`), and 9 s live runs of each look with both on, show no console error.
- **Teleport:** On/Off beside Wormhole, which is now 1 to 3: Off sends the ball out of its own hole (the old Wormhole 0), On uses the Wormhole count. Off by default; old links with `worm=0..3` still map (0 is Teleport off).
- **Damage:** On/Off, off by default (today's behaviour). 227's numbers: every 0.25 s each plain brick within 64 units (square distance, centre to centre) takes a quarter hit, pieces spiralling in; a brick it breaks is swallowed (turns, shrinks and falls in under the core) and feeds the hole +0.25 s and +4 units of reach (to 96), setting the hole's feed/flash/beat so each look's built-in reaction plays (disc beat, pit light, jets knot). At the end, 0.12 s after the look's collapse starts, a full hit on everything within twice its reach, blasting pieces outward. Done in the page, so it shows the same in every look; Reach Show adds the damage reach in magenta.
- One line in the aside gives the Damage numbers.
