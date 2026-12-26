---
id: 223
title: Jostle mockup (squares of bricks that rotate and bounce)
status: done
kind: explore
parent: 202
---

## Original ask
> Right now bricks are on a pretty strict grid. Give me some ideas where that is not true and bricks can move and rotate differently.

> Give me a mockup of a level where squares of bricks can rotate, move side to side, and bounce off each other and walls. Pick a name for this level.

## Intent
A mockup of a level off the strict grid: squares of bricks that rotate, move side to side, and bounce off each other and the walls.

## Done when
- A gallery round (`plan/mockups-ball/r/223-1-*.html`, linked from `plan/mockups-ball/index.html`) shows the level running through its movement, with a ball playing itself.

## Decided
- The level is named Jostle (the planner's pick, as the user asked).
- Its bricks come in squares that rotate, move side to side, and bounce off each other and the walls.
- Each mockup shows its movement, not a still layout (202).
- Every level takes Arena size (rows, up to 64), Density (%) and Speed (seconds from entering to the loss line); each level decides how it meets them (209, 211).
- Design C, Rack, with mixed-size squares.
- Bricks come into the arena exactly on the grid: no variance in their placement.

## Your call
- What "side to side" is in the horizontal arena (toward and away from the paddle, up and down, or free) *(assumed: free drift while the field comes on toward the paddle)*.
- The squares' sizes, how fast they spin and drift, what a ball's hit does to them, and how they come on toward the loss line.
- How it meets Arena size, Density and Speed, and whether the page offers controls for them.
- How many designs to show.

## Pointers
- `docs/design/levels.md` (the grid, the advance, the loss line, the boss) and `docs/design/physics.md` (collision today: swept, against one edge of an upright brick).
- Earlier level rounds for the gallery's look and a self-playing ball: `plan/mockups-ball/r/207-4-shove-sizes.html`, `r/208-2-squadrons-sizes.html`.
- Gallery rules: `plan/mockups-ball/index.html` (round line in `M`, STATUS map).

## Feedback
- Round 1, the user: "C Rack is what I like most with mixed sized squares. But the bricks should come into the arena on the grid exactly. Right now there seems to be a little bit of varience in the placement. Lock this in." Closed; the build is 224 (draft).

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m223-1 (gallery round 223-1, `plan/mockups-ball/r/223-1-jostle.html`, gallery version `1798317607-b9bb`; the round and its gallery line are in the working tree, not committed). Headless Chrome runs of 30 s at 16 rows/60%/large, 24 rows/35%/mixed, 40 rows/20% and 64 rows/70%/small show all three with no error; 64 rows at 70% small (about 1,100 squares a screen) costs under 2 ms a physics step.

My calls:
- Three designs of what "side to side" is. **A Drift**: free drift in both axes, each square kept to its own drift (40 units/s) and spin, fenced by the field's front and the moat. **B Lanes**: up and down only (side to side across the arena), lanes a square's diagonal apart so spinning squares only meet those above and below. **C Rack**: packed and still until the ball knocks one loose; friction settles it.
- Squares in the game's brick units: 4 bricks (4 columns × 1 brick, 64 units), 16 bricks (8 × 2) or 36 bricks (12 × 3); small, mixed (half small, a third medium, the rest large) or large. A small square spins 0.9 rad/s, a large one 0.3. Each is a rigid body: box contacts with spin, restitution 0.9 (A, B) or 0.5 (C).
- A hit breaks a brick (2 HP here) and shoves and spins its square from the point it struck; an explosive brick's blast throws the squares around it. A square losing bricks shrinks to the box of the bricks it has left. The boss's throw is a small square flung spinning from the moat toward the paddle.
- How they come on: the field moves at a steady rate (not the game's column steps) and the squares move inside it; a brick crossing the loss line breaks, so a square is eaten from its front.
- Arena size, Density and Speed are sliders (16 to 64 rows, 10 to 70%, 20 to 240 s from the back wall to the loss line, held in seconds as 221's explorer does). Density fills strips front to back, each strip as wide as its squares need to move; a design that cannot hold the density shows the fill it reached beside the ask (Lanes tops out near 45% with small squares, much lower with large ones on a short arena; Drift near 68%). Squares keep their size as the arena grows, so a bigger arena holds more of them.

Questions:
1. Which of A Drift, B Lanes, C Rack (or a mix, such as Rack's knock in Drift's field) is Jostle?
2. Should squares grow with the arena (as 208's squadrons grow taller) instead of staying 4, 8 or 12 columns?
3. Is a box that shrinks to the bricks left right for a broken square, or should a square split into pieces that fly apart?
4. The game's collision is swept against one edge of an upright brick (`docs/design/physics.md`); this needs rotated boxes and a body solver. Worth that cost for one level?
