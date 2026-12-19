---
id: 162
title: Phase 2 starts when a round deals 25% of the boss's HP
status: done
kind: build
parent: 133
---

## Original ask
> Lets change phase 2 to the point when the player can deal damage at least 25% of the bosses max health.

## Intent
Phase 2 ("the boss is reached") no longer starts at the first round that damages the boss at all. It starts at the first round that deals at least 25% of the boss's max HP. Phase 1 lasts until then.

## Done when
- The bot (`tests/balance.gd`: the sampler's tally, the paths' phase changes, the flags) starts phase 2 at a round's median damage to the boss of at least 25% of its max HP, and the report shows it.
- `docs/design.md` ("Progression") and `docs/design/overview.md` ("Level phases"), plus any other doc that defines phase 2, give the new rule.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- 25% of the boss's max HP in one round.

## Your call
- Whether the phase table's comments or the pace bands need words changed (the bands' numbers stay: no balance in this ticket).

## Pointers
- `tests/balance.gd` (phase 2 "from the first that damages the boss", `boss_damaged`), `src/debug/phases.gd` (its header).
- `docs/design.md`, `docs/design/overview.md`, `docs/devtools.md`.

## Feedback

## Notes
- The bot's rounds carry `boss`, the share of the boss's HP taken (1 on a kill), in place of `boss_damaged`: a NUMBERS quartile row in the sample, "boss reached" (rounds at `REACHED` = 0.25 or more) in its last line, and `boss` in the paths' JSON. Phase 2 starts when a level's median round (the one every other phase reads, by coins) takes `REACHED`, so it can never come after phase 3.
- The report's round tip shows "boss N%" in place of "boss hit"; its phase chart and table read the JSON's phases as before. Checked with a 30-round best value path (level 1 phase 2 at round 26, the first median round to take 71%) through `bot page` to a scratch file; the gallery's data is not re-run.
- Docs: design.md (Progression item 2 and "How it is measured") and architecture.md's bot row. overview.md's "Level phases" is the round's Play and Summary, which never defined phase 2, and devtools.md only names the phases, so neither changed.
- Your call: phases.gd's header and the pace bands' words stay; "the boss is reached" still names phase 2. `test`, `boot` and `bot check` pass.
