---
id: 155
title: Mockups of blue booster bricks
status: done
kind: explore
parent: 133
---

## Original ask
> Give me some mockups for booster brick designs that are blue.

## Intent
Several designs for the booster brick, all blue.

## Done when
- A round in the gallery (`plan/mockups-ball/r/155-1-*.html`, linked from `plan/mockups-ball/index.html` and in its STATUS map) shows several blue booster designs on the field next to the other bricks.

## Decided
- Blue.

## Your call
- The designs, how a ball passing through one shows, and how each tells apart from the splitter brick, which is blue today (palette.md).

## Pointers
- `docs/palette.md` (brick colours, blue), `docs/art.md` (level screen, bricks), `docs/design/bricks.md` ("Booster bricks").
- `src/level/arena.gd` (how bricks are drawn), `plan/mockups-ball/index.html`.

## Feedback
- Round 1: "Give me some more variations like the chevrons for 155". Round 2: more designs in the vein of C (an unlit face with lit marks, its HP shown by marks going dark a pass), as a new round `r/155-2-*.html`; questions 2 and 3 of round 1 left unanswered.
- Round 2: "Look up the old one way gate and give a few versions of that for 155". Round 3 (`r/155-3-*.html`): a few booster designs drawn from the old Valve, the one-way wall: a 4 px lit face down one side, the rest dim blue `00396d` with lit chevrons pointing the way through, the face dimming on a bounce and filling back from its middle over the cooldown. Its look: `git show 339479a:docs/art.md` (the Valve rows, under "Level screen" and the effects table), its drawing: `git show b818214:src/level/arena.gd`, and its mockup: the Arena items artifact, https://claude.ai/artifact/Tc24YrZLWS5PihCK51WXMb. The gate Booster before it (two lit caps on a dim span with a dashed centre line) is `git show 6665449`. Round 2's three questions left unanswered.
- Round 3: "155 Fix the simulating so it is not just bouncing up and down." Fix the ball in the field in rounds 1 to 3 (`r/155-1`, `r/155-2`, `r/155-3`) so it plays the field at varied angles, as the game's ball does (minimum angles in `docs/design/physics.md`), and meets the boosters from both sides; no new designs. Round 3's four questions left unanswered.
- Round 4 (the ball fix), the user's answer, verbatim:
  > 155:
  > P Valve -
  > 3 upgrades:
  >   - Very small Spawn chance upgrade
  >   - 3 ranks, each adding a chevron / charge
  >   - 1 way pass cd. First rank is what enables the bounce on the way back (this requires a new mockup where there is no bar for the bounce back). It will be pass through on both sides with out this upgrade.
  Closed into 156 (the mockup of P with no bounce bar) and 157 (the build). Pass look and Sky or Blue left unanswered.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m155-1 (`plan/mockups-ball/r/155-1-blue-booster.html`, gallery version `1797622037-89f6`; `plan/mockups-ball/index.html` lists it, with `"155":"needs-input"` in STATUS). Both files are left in the tree, not committed. Checked with headless Chrome screenshots (the field, the Kinds sheet, and 25 s of simulated play at +100 a pass); nobody has watched it move in a browser.

- **The field:** level 1's Columns (12 rows, violet), walls 2 columns wide every 8, the whole field stepping 2 columns every 2 s (the lanes' 0.05 s stagger left out), the ball playing itself. Boosters roll at 14% and splitters at 10% so the two often sit side by side; explosive, shove and Fracture bricks are there for colour only (no blasts, splits, pushes or breaks into halves). A booster takes 3 passes, the ball goes through without bouncing, and the ball gets +25 units/s a pass (or +100, to see it), its trail spreading out as it speeds up; its speed shows beside "Play". A lost ball is served again at 500.
- **The six designs** (how each tells apart from the splitter, which stays solid lit `0098dc`):
  - A Sky dash: today's booster (dashed line in the background's colour) in sky `00cdf9`, a paler, greener blue than the splitter's. Holed as any brick.
  - B Frame: a 2-unit sky rim round a dim `00396d` face; the hole opens in the face. Reads hollow, a gate.
  - C Chevrons: dim `00396d`, unlit, with three lit sky chevrons pointing away from the paddle. Its HP is its chevrons, not a hole: one goes dark a pass, from the top.
  - D Stripes: the splitter's own blue cut by horizontal lines in the background's colour every 6 units (speed lines); told apart by texture only.
  - E Lit lane: dim `00396d`, unlit, with a 2-unit lit sky dash down its middle; the inverse of today's. Holed as any brick.
  - F Indigo: `3003d9` (Endesga's blue-violet) with today's dash. It may sit too near the boss's violet `7a09fa`.
- **How a pass shows** (all three flash the brick and throw 5 chips in its colour along the ball's way): 1 Flash, as today's spec; 2 Wake, two dotted speed lines in the booster's blue either side of the ball's trail, fading over 0.45 s; 3 Gate ring, a square ring growing off the brick's edges over 0.35 s.
- **Palette:** A, B, C and E bring in sky `00cdf9`, which palette.md does not use yet. It sits between the player's blue and the logo's cyan `0cf1ff`, which is kept out of play so the two never share a screen; A pick there means a new row in palette.md.

Questions:
1. Which design (or which mix, for example C's chevrons on A's sky)?
2. Which pass look: 1, 2 or 3?
3. Is sky `00cdf9` fine in play so near the logo's cyan, or should the booster stay on `0098dc`/`00396d`, which leaves D, or B and E redone in those blues?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m155-2 (`plan/mockups-ball/r/155-2-blue-booster-marks.html`, gallery version `1797623702-8830`; `plan/mockups-ball/index.html` lists it). Both files left in the tree, not committed. Round 1's field, ball, pass looks and +25/+100 are kept; only the booster's drawing changed. Checked with headless Chrome screenshots (the Kinds sheet, and 20 s of simulated play with Blue marks); nobody has watched it move in a browser.

- **Nine designs, all in C's vein:** the dim `00396d` face, unlit (it lights only in a pass's flash); three lit marks, one per quarter of the brick, the top one going dark at the first pass, as C. A spent mark is `0c2e44`. No hole: the marks are its HP.
  - C Chevrons (round 1's, for reference); G Arrowheads (solid stepped triangles); H Arrows (a chevron on a shaft); I Pips (4-unit squares); J Rungs (8 × 3 bars across); K Slashes (stepped forward diagonals); L Lane (round 1's E lane cut into three dashes); M Cells (three wide charge cells, like a battery); N Doubles (two small chevrons a mark, `>>`).
  - Tried and dropped: three tall chevrons nested across the brick's width; at 14 units wide they read as vertical noise.
- **Marks colour:** a new Marks control, Sky `00cdf9` or Blue `0098dc` (the splitter's), so question 3 can be judged by eye. Blue marks on the dim face still read apart from the splitter, which is solid lit blue.

Questions:
1. Which design (or which mix)?
2. Which pass look: 1 Flash, 2 Wake or 3 Gate ring? (round 1's question 2)
3. Sky or Blue marks? (round 1's question 3; Sky means a new row in palette.md)

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m155-3 (`plan/mockups-ball/r/155-3-blue-booster-valve.html`, gallery version `1797624345-d0d9`; `plan/mockups-ball/index.html` lists it). Both files left in the tree, not committed. Round 2's field, ball, Marks (Sky/Blue) and +25/+100 are kept. Checked with headless Chrome screenshots (the Kinds sheet, and 14 s of simulated play with P, caught 0.9 s after a bounce); nobody has watched it move in a browser.

- **The Valve at brick size** (the old one's 12 units across becomes the brick's 14): a 4-unit lit face down the back side (away from the paddle), the rest dim `00396d`, unlit, with three lit chevrons 2 units thick, 6 deep and 10 tall, one per quarter, pointing away from the paddle. Its HP stays 3 passes.
  - P Valve: one-way, as the Valve was. A ball moving toward the paddle meets the face and bounces (no HP, no pay, no boost, as a wall), with the Valve's bounce look (its outline growing 18 units over 0.25 s, 4 squares off the face). It then cools 2 s, open both ways (a pass then boosts as any pass): the face and chevrons dim and the face fills back lit from its middle; as it closes the face swells 6 units and fades over 0.15 s. HP: a chevron goes dark a pass, from the top.
  - Q Open valve: P's look, two-way as today's booster (no bounce). Its face goes dim at each pass and fills back from its middle over 0.5 s.
  - R Gate: the old gate Booster (`6665449`) at brick size: a lit cap across each end, the dim span, a 2-unit lit centre line in dashes; two-way. HP: the dashes go dark in thirds, from the top.
  - S Face valve: one-way as P; the face, cut into three, is its HP (top segment dark at the first pass), the chevrons stay lit. A bounce dims it and the live segments fill back from the face's middle.
  - C Chevrons: round 2's, for reference.
- **Cooling marks:** in the old Valve the chevrons went the body's colour while it cooled, so they vanished; here a live chevron cools to 30% toward lit, so the HP still shows.
- **Pass look 4 Valve** (new, the default): the Valve's pass, the marks twice as wide and brighter for 0.15 s, with no flash of the face and no squares. Looks 1 to 3 as before.
- **In play** a bounce is rare (about one in 14 s here), since a ball mostly reaches a booster's back after a bounce off the back wall or a brick behind it.

Questions:
1. Which design: P, Q, R or S (or C)?
2. One-way (P, S) or two-way (Q, R, C)? One-way is a rule change: today's booster lets a ball through both ways and the docs give it no bounce or cooldown.
3. Which pass look: 1 Flash, 2 Wake, 3 Gate ring or 4 Valve?
4. Sky or Blue marks? (Sky means a new row in palette.md)

Round 4 (fix, no new designs): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m155-1, `#m155-2`, `#m155-3` (gallery version `1797639426-2829`; the three `r/155-*.html` left in the tree, not committed). The ball went flat: the paddle met every return dead centre, so it came back level, and nothing kept it off level. Now, in all three rounds:
- The paddle picks a random point along its face for each return (up to 90% of the way to an end), so returns leave at varied angles.
- The paddle bounce tops out at 45° (physics.md), not 60°.
- The minimum angles from `data/balance.tres` apply after every bounce: at least 8° from level and 20° from upright.
- Checked in Node over 120 s of play in each round: the ball spends about 20% of its time in each 9° band from 0° to 36°, about 10% from 36° to 45°, and almost none steeper. It makes 42 to 49 booster passes moving away from the paddle and 14 to 23 moving toward it (before: 99% of the time within 9° of level, and 10 passes against 2). Nobody has watched it in a browser.

Round 3's four questions still stand.
