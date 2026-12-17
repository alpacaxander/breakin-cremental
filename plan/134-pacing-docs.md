---
id: 134
title: Write the incremental pacing design into the docs
status: done
kind: build
parent: 133
---

## Original ask
> Docs change as needed

See 133 for the whole ask and every decision.

## Intent
Write 133's design into `docs/` before any code changes, so every later child builds from it: the new phases and pace, the round's new end (the paddle at 0), the one-resource rule and the keys, the upgrades by level, the new upgrades and the booster brick, the ball's speed rules, and the bot as 133 describes it. The upgrade list gets best-guess ranks and prices under 133's price rules.

## Done when
- `docs/design.md` "Progression" (and "How it is measured", "Where it stands") states 133's phases, pace and measurement; the demo's ~30-round goal is marked set aside for this experiment.
- `docs/design/upgrades.md` states the one-resource rule, the keys (1 per first clear, key nodes cost 1 key, behind phase-priced nodes), gold (Vault on level 2 phase 2; Arcs, Splitter Split, Payload, Shards in gold; Arena Size in coins), the mechanics by level, and the full list with copies, growth and prices, including Boss Damage, Boss Slow, Execute, Opener, Deep Strike, Booster and Booster Speed.
- `docs/design/overview.md`, `physics.md` and `bricks.md` state the paddle shrinking to 0 and a share taken per crossing brick, the flat boosts with no cap, Boss Slow, the three conditional damages and the booster brick.
- `docs/devtools.md` / the bot's description in the docs match 133's bot. `docs/palette.md` gives the booster brick its lemon.
- CLAUDE.md's summary and "Design constraints" match.
- No code changes; `tests/run.sh test` still passes.

## Decided
- See 133.

## Your call
- Every number: ranks, growth, first prices, X for Execute/Opener/Deep Strike, the share a crossing brick takes, the flat boosts, which upgrades are "few ranks, steep growth" and their ceilings (starting guesses from the chat: ball speed at most ×3 base, paddle size at most half the arena's height, crit chance at most 50%, the brick-kind chances at most 40% together).
- Where docs describe code that doesn't exist yet, how to mark it (as 079 did for the ball build).

## Pointers
- `plan/079-ball-build-docs.md`: how the last docs-first ticket was done.
- `docs/design.md`, `docs/design/*.md`, `docs/palette.md`, `docs/devtools.md`, `docs/architecture.md` ("Tests"), `CLAUDE.md`.
- `data/upgrades/`, `data/balance.tres`: today's numbers.

## Notes
- Rewrote `upgrades.md` (one-resource rule, 1 key a first clear for one of four 1-key key nodes behind phase-priced gates, gold buying Arcs/Splitter Split/Payload/Shards, mechanics by level, a 48-upgrade list) and design.md's "Progression" (phases, pace table, bot, where it stands); edited `overview.md`, `physics.md`, `bricks.md` (conditional damage, booster bricks), `levels.md` (keys, Boss Slow, loss line), `palette.md` (booster lemon), `devtools.md`, architecture.md's bot row and CLAUDE.md. No code; `tests/run.sh test` passes.
- Marking: a doc rewritten whole gets a "Planned (133)" banner pointing at its as-built copy (`git show c3e443b:<path>`); single lines get *(planned, 13x)*, naming the ticket that builds it and, where it differs, what the code does today.
- Numbers: prices set from guessed bands (level 1 to ~600, level 2 to ~8,000, level 3 to ~100,000, ~×10 a level). Typical upgrades ×1.35–1.45, 30–50 copies (Damage 8 ×1.4 ×50); ceiling stats ×5–×10 with few copies (Ball Speed ×6, 20 copies to ×3; Paddle Size +20% to half the arena's height; Crit 10 × 5%; kinds total 39.25%). Execute +20%, Opener +25%, Deep Strike +1% a column a copy, added into one conditional bonus; crossing brick takes 12 units (an eighth of the base paddle); Boss Rush +10 u/s a boss hit a copy, booster +25 u/s a pass (+25 a Booster Speed), 3 passes. Gold: Arcs 3–10, Splitter Split 5, Payload 12, Shards 6–14.
- Also mine: the Gold category stays as "priced in gold" and holds the four gold upgrades (a mechanic's gold upgrade is the one exception to sharing its category); Arena Size moves to Damage; key nodes are single copies, so their chance is fixed (Explosion 2.25%, Chain Lightning 6%, Splitter 4%). Not yet seen by the user: the booster brick's lemon.
