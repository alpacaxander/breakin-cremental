---
id: 106
title: The paddle's length is its HP: bricks crossing the loss line take it, and it regenerates
status: done
kind: build
blocked_by: [092]
---

## Original ask
> Create a ticket to change the loss line to instead reduce the size of the paddle significantly (roughly the size of the brick). Boss will end round if it gets to this line.

Asked when a level brick crosses, what happens to it and the field: "Brick breaks, field goes on" (the crossing brick is destroyed, no coins, and the paddle shrinks; the field keeps advancing, so more bricks can cross and are destroyed too). Asked whether the shrink is once or per crossing: "Each crossing shrinks it". Then: "Count this as the paddle hp and add a small paddle hp regen with 2 upgrades for this stat."

## Intent
A level brick crossing the loss line no longer loses the round. Instead the brick breaks and the paddle shrinks significantly. The field keeps advancing, so each further crossing shrinks the paddle again, down to about a brick's length. The boss reaching the line still ends the round. The paddle's length counts as its HP, and it regenerates slowly, with 2 upgrades for the regen.

## Done when
- A level brick crossing the loss line breaks, pays no coins, and shrinks the paddle; the round goes on.
- Each crossing shrinks the paddle further, never below about a brick's length.
- The paddle's length is its HP, and it grows back slowly toward its full length (Paddle Size's) during a round.
- 2 new upgrades improve the regen, each a resource file in `data/upgrades/`, with docs in `docs/design/upgrades.md` (the upgrade list and its counts) and nodes on the web.
- The boss reaching the line ends the round, lost.
- Losing the last ball still ends the round as before.
- A test covers each of the above.
- The docs say the new rule everywhere the old one appears (`docs/design.md`, `docs/design/levels.md`, `docs/design/overview.md`, `docs/design/physics.md`'s Shield section, `docs/architecture.md`, `docs/art.md`, and CLAUDE.md's summary).
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Decided
- The crossing brick is destroyed and pays no coins; the field keeps advancing.
- Every crossing shrinks the paddle; the floor is roughly a brick's length (a brick is 16 × 64 units, so about 64 units).
- The boss reaching the line ends the round.
- The paddle's length is its HP; it regenerates a small amount over time.
- 2 upgrades for the regen.

## Your call
- How much each crossing takes off (the ask says "significantly"), and whether it is a fixed amount or a share of the current length.
- How the shrink combines with Paddle Size copies (suggestion: Paddle Size sets the full length, the HP's max), and whether it lasts only the round *(assumed: only the round, since nothing about a round in progress is saved)*.
- The regen's base rate, and what the 2 upgrades are (suggestions: one for the rate, one that cuts the pause after a crossing before regen starts), their category (Survival *(assumed)*), copies, prices and where they sit on the web.
- Whether "HP" shows in the UI beyond the paddle's length (keep UI text minimal).
- Whether the boss ends the round on touching the line or on the step that would carry it past (today a brick may stand on the line and loses on the step past it).
- The look and sound of a crossing and a shrink (palette.md's danger red is for the loss line today), and whether the line still fades in for level bricks.
- What a ball gets when the paddle shrinks under it, and the play log or Admin panel entries if any exist for `LINE`.

## Pointers
- `src/sim/round.gd`: `Round.End.LINE`, `Round.loss_line()`, `line_gap()`, and `paddle.length = stats.paddle_size` (line 353).
- `src/sim/paddle.gd`: the paddle's length.
- `docs/design/levels.md`, "The loss line"; `docs/design/overview.md`, "Lose"; `docs/design/physics.md`, "The Shield" ("a brick crossing the loss line still loses the round").
- `docs/art.md`, the loss line row; `docs/palette.md`, Danger.
- `docs/design/upgrades.md`: the upgrade list (Paddle Size, line 118) and the web's Survival category; `data/upgrades/` for an upgrade's resource file.

## Feedback

## Notes
- Built: a forward step of the field breaks the level bricks past the loss line (`Round._cross`, new `crossed` signal; no coins, no break counted, nothing set off) and takes `Round.CROSS_TAKE` = 25% of Paddle Size's full length off `paddle.length` once per step however many crossed (per brick would floor a full column at once), never below `PADDLE_FLOOR` 64 units. `End.LINE` now means the boss crossed, on the step that carries it past, as bricks did; the Summary's LINE CROSSED and the play log keep their names. Lasts only the round.
- Regen: after `paddle_regen_delay` 3 s of play since the last crossing it grows back `paddle_regen` 2% of the full length a second. Upgrades (Survival, `ARENA`): Regen (+2%/s, 2 copies, 300 ×4) off PaddleSize5 at (5,-5),(7,-5); Recovery (-1 s, 2 copies, 800 ×5) off PaddleSize2 at (-4,-6),(-6,-6). Two copies each, not three, so the web stays inside its zoomed-out bounds. Icons: paddle + cell, paddle + clock.
- Look and sound: danger-red squares from each crossed brick, a danger-red ring at the paddle, a shake, and the ball-lost cue; the line still fades in for level bricks. No HP shows beyond the length. A ball under a shrinking paddle carries on unchanged. Tests: rules (crossings, floor, pause and regen, boss, ball lost), fuzz_logic's model and its LINE case (now a boss), fx, audio, the web tables. test, boot and bot check pass.
