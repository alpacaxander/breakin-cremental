---
id: 115
title: Mockup of the magenta brick that breaks into smaller bricks
status: running
kind: explore
parent: 113
---

## Original ask
> New enemy type that is unlocked with upgrades and increased spawn chance with upgrades. I am not sure what it would be called or what it would look like. It should have the same color as the normal brick but be visualy identifyable. But it would break apart when hit into smaller bricks and sub bricks would also pay when broken. Thus increasing the density of bricks.

## Intent
Show the user what this brick could look like and how it breaks apart, so they can pick its look, its name and its rules before 116 builds it. See 113.

## Done when
- A round in the gallery (`plan/mockups-ball/r/115-1-*.html`, linked from `plan/mockups-ball/index.html`) animates the brick among plain bricks in a few looks: it reads as its own kind at a glance while staying the plain brick's magenta, and its break into smaller bricks, and theirs, plays out under a ball.
- It shows the brick next to the other kinds (explosive, splitter, shove) and, if the look allows, combined with one of them.
- Each variant carries a candidate name.
- Notes describe each variant and ask the questions below, plus any the mockup raises.

## Decided
- Same colour as the plain brick (magenta), but visually identifiable.
- It breaks apart when hit into smaller bricks; the smaller bricks pay when broken too.
- Unlocked by an upgrade, with upgrades that raise its spawn chance.

## Your call
- The looks, within `docs/art.md` (flat rectangles, squares, no outlines, textures or bevels) and `docs/palette.md`. The chat suggested drawing it as the pieces it will become, with background gaps for seams: a brick is 1 × 4 grid squares, so halves (1 × 2) and then squares (1 × 1).
- Names to offer. The chat's candidates: Cluster, Crumble, Fracture (close to Frag), Mosaic, Brittle; avoid "split", which the Splitter has.
- Questions for the user, at least: does "breaks apart when hit" mean on its first hit or once its HP is gone; how many times it breaks (one tier or two); what each piece's HP and pay is (the chat suggested each piece takes its share of the brick's HP, so each tier pays the brick's HP again); can it also be explosive, a splitter or a shove brick (the chat suggested colour for the kind, seams for the shape, so they combine); should Splitter Split, which already leaves 2 small splitters, fold into it; what its extra upgrades are (the chat floated Fault Lines, one more tier).

## Pointers
- `plan/mockups-ball/index.html` and `plan/mockups-ball/r/076-1-shield.html`: the gallery and a round's format; `plan/096-measure-ball-build.md` Notes link the published gallery.
- `docs/design/bricks.md` ("Splitters": small splitters), `docs/palette.md` ("Brick colour"), `docs/art.md` (level screen, the brick's hole).
- `src/sim/round.gd` (small splitters, `Brick.halves`), `src/ui/palette.gd`.

## Feedback

## Notes
