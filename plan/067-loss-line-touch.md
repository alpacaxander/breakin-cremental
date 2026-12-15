---
id: 067
title: A brick reaches the loss line before the round ends
status: done
kind: build
---

## Original ask
> Write a ticket to fix the end line. Right now the round ends just before the bricks actually move to the line. It should hit the line then if it were to move past it then end. Mark as ready

## Intent
Today a round is lost before the advancing bricks have visibly reached the loss line. Instead, the field should move until a level brick touches the line, and the round should end only on the move that would take a brick past it.

## Done when
- After a step, a level brick (the boss included) can stand with its paddle-side face on the loss line, and the round goes on.
- The round ends as LINE CROSSED on the next step that would move a level brick past the line.
- A rules test covers both cases: a brick touching the line, and a step that would carry one past it.
- `docs/design/levels.md` ("The loss line") and the THE LOSS LINE comment in `src/sim/round.gd` describe the new rule.
- `tests/run.sh test` passes.

## Decided

## Your call
- Why the round ends early today. The planner saw that `line_gap()` ends the round when a brick's face is left of the line after a step, but the line (`paddle_face() + LOSS_LINE`) need not fall on a column boundary. So one step may carry a brick from short of the line to past it, and the rules move a brick at once while the picture is still sliding. Confirm this and fix the real cause.
- How a brick comes to touch the line: put the line on a column boundary, stop the step at the line, or something else. The line stays about 4 brick widths right of the paddle *(assumed)*.
- Whether a step that waits for a ball, or a Knockback push, needs anything here.

## Pointers
- `src/sim/round.gd` — THE LOSS LINE comment, `LOSS_LINE`, `paddle_face()`, `loss_line()`, `line_gap()`, and the step that calls `_end(End.LINE)`.
- `src/sim/board.gd` — `cell_rect()`, the brick grid in units.
- `src/level/arena.gd` — draws the line and slides the moving field after the rules have moved it.
- `docs/design/levels.md` — the loss line and the advance.
- `tests/cases/rules.gd` — the rules lane's tests.

## Feedback

## Notes
- Cause confirmed: the line sat at `paddle_face() + 64`, off the column grid (x 36, 50.5, 21.5 on levels 1 to 3), so one whole-column step took the nearest brick from short of the line to past it, and the round ended as the picture began sliding.
- Fix: `Round.loss_line()` now rounds up to the next column boundary (64 to 80 units from the face). A brick steps onto the line (gap 0), the round goes on, and the next step that carries it past ends LINE CROSSED. Rounding up keeps every level's loss on the same step as before, so the balance is unchanged; only the drawn line (and the Cannon, Valve and Black Hole spots keyed to it) moves right by up to 16 units.
- Waiting steps and Knockback pushes move whole columns too, so they need nothing. The `_ends` rules test now checks a brick touching the line and the step past it; levels.md, the THE LOSS LINE comment, and the matching lines in art.md and architecture.md describe the rule. `tests/run.sh test` passes.
