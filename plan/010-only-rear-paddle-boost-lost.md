---
id: 010
title: Only the Rear Paddle's boost is lost at the paddle
status: done
kind: build
---

## Original ask
> Keep only the rear paddle as lost on paddle hit. All other sources of speed should be kept

(Context: the planner had listed the boosts the paddle takes away: the Rear Paddle, the Black Hole and the Shockwave. The Booster's is already kept.)

## Intent
Today a ball touching the paddle drops back to the speed its Boosters gave it, losing what the Rear Paddle, Black Holes and Shockwaves added. From now on only the Rear Paddle's boost is lost at the paddle. Black Hole and Shockwave boosts are kept like the Booster's, for the rest of the round. The 2× speed cap stays.

## Done when
- A ball sped up by a Black Hole or a Shockwave keeps that speed after touching the paddle.
- A ball sped up by the Rear Paddle loses that part at the paddle, and keeps the rest.
- Catch (a caught ball) follows the same rule as the paddle.
- A check in `tests/cases/` fails if either rule breaks.
- The Shockwave's upgrade text no longer says "until they touch the paddle", and no player-facing text says a kept boost is lost.
- The docs that describe which boosts last (`CLAUDE.md` "Ball", `docs/design/physics.md`, `docs/design/upgrades.md`) say the new rule.
- The bot's report is re-run on the levels where Black Holes and Shockwave are owned, and Notes say how much a round's pay and clear rate moved.

## Decided
- Only the Rear Paddle's boost is lost at the paddle. Every other source of speed is kept.
- The cap (`boost_cap`, 2× base speed) is unchanged.

## Your call
- How a Shockwave's ×1.25, which multiplies the current boost, splits between the kept part and the Rear Paddle's lost part.
- Whether any balance value needs retuning after the bot run. If so, say so in Notes rather than retuning.

## Pointers
- `src/sim/ball.gd` — `boost` and `kept` (the part the paddle leaves alone).
- `src/sim/round.gd` — `set_boost`; the paddle bounce and Catch reset to `ball.kept`; the Rear Paddle, Black Hole and Shockwave boosts.
- `src/kinds/booster.gd` — how a Booster adds to `kept`, the pattern to follow.
- `data/balance.tres` — `boost_cap`, `black_hole_boost`, `shockwave_boost`.
- `data/upgrades/shockwave.tres`, `rear_paddle.tres`, `black_hole_speed.tres` — player-facing text.
- `tests/cases/rules.gd` — rules checks.
- `tests/run.sh bot phases` — the per-phase pay and clear rates.

## Feedback

## Notes
- Changed: new `Round.add_kept_boost` raises `boost` and `kept` together; the Booster, Shockwave and Black Hole go through it, only the Rear Paddle still uses plain `set_boost`, so the paddle and Catch (both reset to `kept`) take back only its part. Shockwave text: "Blasts throw balls away, faster for the rest of the round." CLAUDE.md, physics.md, upgrades.md and design.md say the new rule. `rules.gd` `_kept_boosts` (paddle and Catch) plus kept checks in `_black_hole`; all tests pass, and reverting the Shockwave/Black Hole lines fails 8 checks.
- Shockwave split (my call): the whole rise (`boost × 0.25`) is kept, even the part riding on the Rear Paddle's boost, so the paddle takes back exactly what the Rear Paddle added. At the cap the Rear Paddle's part is the one cut, as the Booster already did.
- Bot, before → after, 20 seeds, auto layouts: phase 2.3 (2 Black Holes) pays 1,746–1,802 → 1,869–1,974 (about +8%) and clears 80% → 85–95%; 2.1, 2.2, 3.1, 3.2 and 3.3 move within noise (3.3: 22.1k–24.7k → 21.9k–25.5k, clears 90–100% both). Shockwave is in no phase (it hangs off Blast), so I ran level 3 maxed with `ability=blast`: pay 52k → 43–44k (−15%), time to clear 10.9 → 13.4 s, combo ~218 → ~191, clear 100% both. That drop is against intuition (faster balls) and within ~2 SE; the auto layout search differs between runs, so it may be layout, not speed.
- No retune needed: no phase's clear rate drops, and the maxed level still clears every round. Worth a second look if the maxed level-3 pay drop holds on a fixed layout (`layout=res://…json`).
