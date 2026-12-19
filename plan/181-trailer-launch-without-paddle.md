---
id: 181
title: "Trailer clips: balls launch from the centre with no paddle there"
status: done
kind: build
parent: 169
---

## Original ask
> It looks like 7 (and maybe other parts) have a bug where at the start of the level the balls fly off of the center but the paddle is not there.

## Intent
In chapter 7's clips, and maybe others, the round's first balls fly off from the centre while the paddle is somewhere else. Find why, fix it where it starts (the clips' kit, the clip contract or the game), and re-record every trailer master that shows it.

## Done when
- The cause is found and fixed; Notes say where it was and whether the game itself does it.
- Every `tb2_*` master's opening is checked; those that showed it are re-recorded, with the balls leaving from the paddle.
- If the game had the bug, a test fails without the fix. `tests/run.sh test` passes.

## Decided
- See 169 (xvfb only, recipes committed, never videos). Every clip starts at 0 coins (174).

## Your call
- The fix, and how the masters are checked.

## Pointers
- Chapter 7 in `tests/media/trailer/main.txt` (7.1 to 7.3, in-point 0.10); `tests/clips/tb2_ch7_*.gd`, their base `tests/clips/tb2_ch6_kit.gd`, `tests/clips.gd` (the contract).
- The other `tests/clips/tb2_*.gd`; `docs/design/physics.md` (launch, the opening volley).
- The trailer artifact: https://claude.ai/artifact/9VZPoDTCCouWtLp6yUsFVe.

## Feedback
> yes

## Notes
- Cause: the clips' bot (`Bot.Player.target`, through `tb2_ch6_kit.gd` play() and `tests/shots/store.gd` play()) chased the first ball's return the tick it launched, so the paddle left within 0.1 s while Multiball's volley kept leaving from the launch point (physics.md: every volley ball starts where the first did). The game does the same only if a player moves away during the volley, as designed; no game change, so no test. Fix: `Player.steady()`, used by both clip paths, holds the paddle until the volley is out; the balance bot keeps `target()`.
- Checked every `tb2_*` master by its volley at launch (`int(stats.multiball)`) and contact sheets of its first 1.2 s. Re-recorded the 16 with a volley (ch7 x3; ch6 blasts, booster, burn, explosion, frag, lightning, respawn; ch1_l1, ch1_l3, ch2_loop, ch4_maxed, ch5_climb, ch8_kill, ch8_boss) and rebuilt tb2_ch4_wipe. Unchanged, no volley: ch1_rung, ch4_fresh, ch6_splitter; ch6_boss and boss_march open 49 to 71 s in, after the volley, so not re-recorded. Trailer recut: 55.6 s.
- The Store-driven masters came out frame-identical past the opening. The kit masters predated 165/176 and diverged on today's game whatever the fix did, so main.txt is retimed (6a.3 7.30, 6a.4 1.15, 6a.5 1.70, 8a.3-5 20.3/21.8/23.0), and burn (seed 172, 10 s) and explosion (seed 268) are on new seeds; at their old ones today's game had no fire or blast in 8 s. The drafts' in-points (6b, 6c, 8b...) are not retimed.
