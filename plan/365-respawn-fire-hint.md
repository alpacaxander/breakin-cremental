---
id: 365
title: A hint to fire a respawned ball
status: running
kind: build
blocked_by: []
---

## Original ask
> There should be a hint when a multiball respawns on the paddle to click to fire the ball. This hint should show up immediately on the first time a user has a ball respawn and future times it should show up 5 seconds after the ball has respawned without them shooting. There used to be a hint system for stuff like this. I am not sure if it is still in game but I liked the look / design of that.

(The hint system is still in the game: `src/autoload/hints.gd`'s `rows`, shown in the HUD's top bar in the Lead style; design.md "Onboarding", O1 to O15.)

## Intent
When Multiball respawns a ball on the paddle, a hint says to click to fire it: at once the first time a player ever has a ball respawn, and on every later respawn only once the ball has waited 5 s unfired. It goes when the ball is fired.

## Done when
- The first respawn of a save shows the hint as the ball appears; it goes when the ball is fired.
- Every later respawn shows it once the ball has waited 5 s without being fired, and not if it is fired sooner.
- It looks like the other onboarding hints: a row in `Hints.rows`, at the HUD's hint line in its Lead style.
- `tests/run.sh test` and `boot` pass, with checks for the first and the later showings; `tests/run.sh shots hints` shows it.
- `docs/design.md` ("Onboarding": the new hint, and that this one repeats) and `docs/architecture.md` ("Hints", if a moment is added) say so.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- The existing hint system and its look (the owner liked it).
- First respawn: at once. Later respawns: after 5 s unfired, every time (the owner). This bends design.md's cut line against a hint that repeats after it has been acted on; say so there.

## Your call
- The words (UI text minimal; launching is a click or Space), and how the hint shares the top bar with a running combo, since other balls are in play when one respawns.

## Pointers
- `src/autoload/hints.gd` (`rows`, the moments), `src/level/hud.gd` (the hint line), `src/sim/round.gd` (RESPAWN, `ball_added`, `waiting`); `tests/cases/hints.gd`, `tests/shots/hints.gd`.
- `docs/design.md` ("Onboarding"), `docs/architecture.md` ("Hints"), `docs/art.md` ("Waiting to launch", "A hint in the bar").

## Feedback

## Notes
