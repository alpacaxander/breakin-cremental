---
id: 115
title: Mockup of the magenta brick that breaks into smaller bricks
status: done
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
- Round 1: "For the breaking brick mockup. Expand the 'kinds' section to show different healths for each stage and more description on transitioning different stages."
- Round 2: "Add another version of these options where the damage hole is the size of the brick. So for a single entity that can take damge, there should be one hole. Does that make sense?"
- Round 3: "Now another version where you only see the gaps / breaks of the following break. So a whole brick will only have a single break then the half bricks will have a single break each."
- Round 4 answers (numbered as the planner's list of open questions: 1 look and name, 2 next or every break, 3 drop B and which look draws the line, 4 hole a piece or a square, 5 does a whole brick still read, 6 B's break, 7 when it breaks, 8 first-hit pay, 9 one or two breaks, 10 pieces' pay, 11 combine with other kinds, 12 Splitter Split, 13 its upgrades and category):
  > 1. C
  > 2. Only its next break
  > 3. Not sure what this means.
  > 4. One hole for each piece
  > 5. yes, looks fine
  > 6. Not using B
  >
  > 7. Once its hp is gone. The sub bricks have proportional hp. So half brick has half, quarter brick has a quarter.
  > 8. Each brick and sub brick pay according to its hp
  > 9. Upgrade (fault lines)
  > 10. See answer to 8.
  >
  > 11. Only normal bricks. Other brick types may have similar features in the future but this change only refers to regular bricks.
  > 12. Splitter split should be reworked to use this same mechanism / reuse code but it should be its own upgrades.
  > 13. You decide.
  >
  > Explain question #3
- (Planner) Question 3 was explained as answered by 1 and 6: B is dropped and C draws the one line. The name is still open.
- Name: "Fracture is good. Mark this as ready."

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m115-1 (`plan/mockups-ball/r/115-1-breaking-brick.html`). Four live play screens (076's frame and field, Pairs' columns), about a third of the bricks being the new kind, plus a few explosive, splitter and shove bricks (they act as plain bricks here, only their looks matter). The buttons set the rule for all four: breaks when HP is gone or on the first hit, 1 or 2 breaks, and ¼× speed. Below, a sheet per look: a plain brick, the new one whole, hurt, broken once and twice, then each other kind plain beside the same kind drawn in the look; the blue group ends with Splitter Split's two small splitters.
- Every look draws the brick as the pieces it will become, in the plain magenta, with the background showing through the seams. A piece's HP is its share of the brick's: under "HP gone" each piece starts full, so each tier pays the brick's HP again; under "First hit" the hit breaks it, lands on the half it struck and the halves share what HP is left. Once broken, every piece is a real brick drawn as any brick (1 unit inset, its own hole); a new piece opens its seam over 0.12 s and throws a few chips.
  - **A Cluster:** open 2-unit seams for the next break only: whole, it is two half-bricks; each half shows its two squares. Reads clearly. In blue it looks exactly like Splitter Split's two small splitters.
  - **B Mosaic:** open 2-unit seams for every break left: whole, four squares. The loudest; with 1 break it is A. A half and two squares look the same.
  - **C Fracture:** B with 1-unit hairline seams: reads as one brick with cracks. Quieter; about 1 px in the game, so it may vanish at small zooms (level 3).
  - **D Crumble:** no seams; 3 × 2-unit bites out of both edges at each break line, like perforation. The most "whole brick"; reads as dotted lines from afar.
- Each look combines with every kind as its colour plus its seams (sheet), so colour stays the kind and the seams the shape.
- Questions:
  1. Which look (A to D), and which name (Cluster, Mosaic, Fracture, Crumble, Brittle)? The names follow the looks but are free to swap.
  2. Does it break apart once its HP is gone, or on its first hit?
  3. One break (halves) or two (halves then squares)? If two, is the second break an upgrade (Fault Lines) or there from the start?
  4. Each piece takes its share of the brick's HP, so each tier pays the brick's HP again (two tiers: the brick pays 3 times)? Or should pieces pay less?
  5. Can it also be explosive, a splitter or a shove brick? If explosive, does each piece blast, or only the whole brick? If shove, does every piece push?
  6. Splitter Split already leaves 2 small splitters, which is look A in blue: fold Splitter Split into this (a splitter that rolls this kind breaks into small splitters), or keep both?
  7. Its upgrades: one to unlock it with a spawn chance (say 2% a copy, 3 copies, rolled as the plain ones are), plus Fault Lines (one more break)? Which category: Damage (more to hit) or Procs?
- Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m115-2 (`plan/mockups-ball/r/115-2-breaking-brick.html`). Round 1's play screens and buttons as they were; the Kinds section rebuilt, per look:
  - **Stages and healths:** a table of every kind (plain, explosive, splitter, shove) as it is now, then the look whole at 12, 8, 4 and 1 of 12 HP, as halves of 6 (full, one hurt, both hurt, one gone) and as squares of 3 (full, mixed, some gone, the last one), HP under each. With 1 break the squares go; under First hit a hurt whole is greyed "never", since its first hit breaks it.
  - **The transition:** one 12 HP brick under a ball of 2 damage, frame by frame with a caption each, following the buttons: the hit, the flash, the break line opening over 0.12 s, the chips, the next break, the last piece gone and what the brick paid (HP gone: 12 a stage, 36 with 2 breaks; First hit: 12 in all, since the pieces share its HP).
  - My call, changed from round 1: a break no longer shuts the seam and reopens it. The new pieces' break line starts as wide as the look drew it and opens to the 2-unit gap between bricks, so each look breaks its own way: A keeps the line and opens new seams to the squares inside each half; B moves no seam, only the flash, chips and per-piece holes show it; C widens its hairline from 1 unit to 2; D tears its notched line open. The play screens use it too.
- Round 2 questions: round 1's seven stand. Also: B's break barely shows (nothing moves): enough, or should B take another look's opening? And under First hit, is a 12 HP brick that pays only 12 worth having, given the ask was more to break and more pay?
- Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m115-3 (`plan/mockups-ball/r/115-3-breaking-brick.html`). Round 2 as it was, with one more choice in the bar, for the play screens and the Kinds sheet alike: **One hole a piece** (new, on by default) or **A hole a square** (round 2's). With one hole a piece, each thing that takes damage (the whole brick, then each half, then each square) has one hole, sized to that whole piece across its seams by the share of its HP lost, as a plain brick's hole is; the seams run through it. So a hurt whole brick looks like a hurt plain brick with seams, and its break reads as the one big hole giving way to fresh, unholed pieces, which also gives B (Mosaic) a visible break.
- Round 3 questions: round 1's seven and round 2's two stand. Also: one hole a piece or a hole a square? With one hole, does a whole brick still read as its pieces once its tall hole has eaten the middle of its seams?
- Round 4: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m115-4 (`plan/mockups-ball/r/115-4-breaking-brick.html`). Round 3 as it was, with one more choice in the bar for every look, play screens and Kinds sheet alike: **Next break only** (new, on by default) or **Every break left** (round 3's). With next break only, a piece shows just the break it takes next: a whole brick shows one break line, and once it breaks each half shows one of its own, which opens from nothing over the 0.12 s (C's hairline 0 to 1 unit, D's notches bite in halfway). A was already this; B (Mosaic) becomes A, so the real choice is A, C or D: an open gap, a hairline or notches.
- Round 4 questions: the earlier ones stand. Also: next break only or every break left? If next only, is B dropped (it is A), and which of A, C, D draws the one line?
