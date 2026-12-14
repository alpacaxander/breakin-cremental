---
id: 028
title: "The timer goes; the field advances to a loss line"
status: done
kind: build
parent: 027
---

## Original ask
> I want to remove the timer entirely and replace it with a concept of winning when defeating the 'boss' at the end of a level since the level moves toward the paddle. Also a concept of the round ending if a brick gets close enough the the paddle.

> - Moves depending on the level
> - No upgrades change it, just levels define it

> 3. Every brick. A glowing line should show when bricks get close to this. The line is at 4 brick widths away from the paddle.

## Intent
The round no longer has a timer. Instead the whole field of bricks moves toward the paddle at a speed each level sets, and the round ends, as a loss, when any brick crosses the loss line, 4 brick widths (64 units) right of the paddle. A glowing line shows there as bricks get close to it. The boss and the win come in a later ticket (030); here a round ends only by a brick crossing the line or the existing ball-loss rule.

## Done when
- No timer counts down in a round, and the HUD shows no timer.
- In every level the bricks move steadily toward the paddle at a speed set per level, and no upgrade changes it.
- A brick crossing the loss line ends the round, and the round still pays what it scored.
- A glowing line at the loss line shows as bricks get close, and is hidden when none are near.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- The speed is set by the level only. The line is 4 brick widths (64 units) from the paddle, and every brick counts.

## Your call
- How the existing level movement (steps, `level_move.gd`) becomes a steady advance, and each level's starting speed and starting distance (see the "kept-clear strip" open question in redesign.md).
- How close "close" is for the glow, and how it looks (`docs/art.md` and `docs/palette.md` for style).
- What happens to the Round Time, Hourglass Brick, Hourglass Time and Hourglass Freeze upgrades until their tickets (029, 036): inert is fine.
- What a level does when its painted bricks run out before ticket 030 adds the boss.

## Pointers
- `src/sim/round.gd` — the timer, the END reasons and the round's rules
- `src/sim/level_move.gd` — how levels move now
- `src/level/hud.gd`, `src/level/arena.gd` — the HUD's timer and the arena drawing
- `levels/level.gd`, `src/content/level_data.gd` — per-level settings
- `docs/design/redesign.md` — "The advance", "Ending a round"

## Feedback

## Notes
- The timer is gone (Round.time_left, End.TIME, time_changed, the HUD's TIME, the low-timer tick and its cue); `End.LINE` ends a round when a moving level brick's face passes the loss line (`Round.LOSS_LINE` = 64 units right of the paddle's face, `loss_line()`, `line_gap()`). Every end pays as before; the Summary says LINE CROSSED.
- Advance: kept LevelMove; each level now has one group (the whole field) stepping 1 column every 1.0 / 1.2 / 0.6 s from where it was painted (~27 s for an untouched front). Steps still wait while a ball is in the way, so the march pauses at times (fresh Columns took 47 s in contracts); pushing the ball instead is a follow-up if it reads badly.
- Glow: danger-red 2 px line on the backdrop, fading in as the nearest level brick comes within 64 units; seen in `shots level` (play_line_near). Placed bricks never cross the line.
- Bricks running out: new `length` per level (96 / 80 / 160, as painted) stops the repeat, so a full clear ends CLEARED. Round Time and Hourglass Time are inert; Hourglass Freeze still works.
- Verified: `test`, `boot` and `bot check` pass. The bot caps its static self-check boards at 20 s. Decisions logged in redesign.md.
