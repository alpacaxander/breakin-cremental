---
id: 152
title: A lost ball respawns to be fired again; the Guide and Guide Bounces come back, before Multiball
status: done
kind: build
parent: 133
cleanup: simplify
---

## Original ask
> Overhaul multiball. Multliball should include a way to get the multiball back at some point. After dropping a ball (assuming there is another ball in play keeping the round alive) after time has passed the ball should respawn and the player should be able to fire it.
> Revive the guideline upgrade and make it so you get the guideline upgrade before multiball.
> Guide & guide bounces.

## Intent
Multiball gets a way to get a lost ball back. When a ball is lost while another ball keeps the round alive, it respawns after a while, and the player fires it as they fire a ball at launch. The Guide upgrade, cut in 082, comes back, and the web places it before Multiball.

## Done when
- With Multiball owned, a ball lost while another is in play respawns after a set time, ready for the player to fire.
- The Guide and Guide Bounces are upgrades again, and the Guide's node comes before Multiball in the web.
- Rules tests cover the respawn. The bot plays it, and `bot check` passes.
- `docs/design/physics.md` and `docs/design/upgrades.md` give the new Multiball and the Guide.
- `tests/run.sh test` and `boot` pass.

## Decided
- The respawn happens only while another ball keeps the round alive. Losing the last ball still ends the round.

## Your call
- The respawn time, and whether an upgrade shortens it.
- The Guide's and Guide Bounces' prices, ranks and places.

## Pointers
- The cut Guide: `git show 378db8e` ("082: Cut Catch, the Guide, ..."), and `git show 378db8e^:data/upgrades/guide.tres` and `guide_bounces.tres` for the old resources.
- `src/sim/round.gd`, `src/sim/ball.gd`, `src/sim/paddle.gd`, `src/level/level.gd`, `src/level/arena.gd` (launch and the aim).
- `data/upgrades/multiball.tres`, `src/hub/web.tscn`, `tests/balance.gd` (the bot's player).
- `docs/design/physics.md` (launch, a split ball), `docs/design/upgrades.md`.

## Feedback

## Notes
- Built: `Round` RESPAWN. A round counts while three things hold: a ball is in play, none waits on the paddle, and the balls in play plus those still to come in the volley are at most `multiball`, one short of the volley's 1 + `multiball`. At `respawn_time` a new ball waits on the paddle (`waiting`, `ball_added`) while play goes on, and a click, Space or the bot's `launch()` fires it alone, with no volley. `held` is now its own flag, for the first ball only. Splitter balls count toward the total, so with no Multiball no ball ever comes back. Losing the last ball ends the round even with one due back. A ball waiting counts as one in play.
- Your call, respawn: 5 s (`respawn_time` in `data/balance.tres`), one ball at a time. No upgrade shortens it; one can add to `respawn_time` later.
- Your call, the Guide: restored from 082, with the steeper sway, flat launches allowed, the dashed line and Guide Bounces. The line now also passes through boosters. Guide: Speed, 4 copies of +250 at 400 ×3 (400 to 10,800), cell (-4, -2), hangs off Ball Speed. Guide Bounces: Speed, 1 copy at 1,500, cell (-6, -2), hangs off the Guide. Multiball now hangs off the Guide. Both are out of `Progress.GONE`, and the phase table buys a Guide before its first Multiball.
- Checked: `test` (the rules cover the respawn and the Guide, and both fuzzes now see respawns), `boot` and `bot check`. A level 2 sample with 3 Multiball lost 140 balls in 16 rounds, and the bot fired each one that came back. Not checked: shots, and the line on screen by hand.
