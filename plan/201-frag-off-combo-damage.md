---
id: 201
title: Frag's key node moved off Combo Damage
status: running
kind: build
blocked_by: [200]
---

## Original ask
> Use suggested, mark as ready

The suggestion, from 196's finding: frag first clears fastest (round 68) because of its path, not Frag. Its key node hangs off Combo Damage (and Combo Damage off Combo), so chasing its gate buys strong non-Frag upgrades, and it buys nothing for Frag until its key at round 46; six Frag number changes didn't move it. The planner suggested a ticket for "Frag's key node moved off Combo Damage".

## Intent
On the upgrade web, Frag hangs off a different gate, so that reaching Frag no longer means buying Combo and Combo Damage, and frag first's pace measures Frag rather than its gate.

## Done when
- In `src/hub/web.tscn`, Frag links to a new gate node, not Combo Damage; its extensions (Magazine, Frag Damage, Shards) still hang off it; the web stays valid (`tests/cases/contracts.gd`).
- `docs/design/upgrades.md` (Rules: the key nodes' gates; the mechanics-by-level table) names Frag's new gate.
- `tests/run.sh bot procs` is rerun: the Notes give frag first's clears before and after, against the other three and 196's band. `tests/run.sh bot presets` is rerun at the end and `src/debug/phases.json` regenerated.
- `tests/run.sh test` passes and `tests/run.sh shots hub` shows the web laid out cleanly.

## Decided
- Frag's key node moves off Combo Damage.

## Your call
- Which node becomes Frag's gate, and where Frag and its extensions sit on the web. The docs place Explosion's and Frag's gates at prices for early phase 3 of level 3 (about 30,000 to 50,000 coins); keep to that or say why not.

## Pointers
- `src/hub/web.tscn` (the `Frag` node, `links`, `cell`), `src/hub/web.gd`.
- `docs/design/upgrades.md` ("Rules": No hard lockouts, the web's layout; "Mechanics by level").
- `plan/196-procs-roughly-equal.md` (Notes), `plan/195-proc-personalities-run.md`.

## Feedback

## Notes
