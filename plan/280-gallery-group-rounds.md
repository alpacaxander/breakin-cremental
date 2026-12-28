---
id: 280
title: "Gallery: the Black hole and Cannon rounds under one mockup each"
status: done
kind: build
---

## Original ask
> The black hole and the cannon mockups do not have the history of previous mockups so I can't reference them. There should be different rounds within the same mockup.

## Intent
In the gallery (`plan/mockups-ball/index.html`), every Black hole round shows as rounds of one Black hole mockup, and every Cannon round as rounds of one Cannon mockup, the way 232's web shows Rounds 1 to 6 under one heading. Today the gallery groups by ticket, so each later ticket (256 to 259, 264, 278; 251 to 254, 265, 279) became a mockup of its own.
- Black hole: 227 round 1; 256 Disc, 257 Lens, 258 Pit, 259 Jets round 2; 264 round 3; 278 round 4.
- Cannon: 226 round 1; 251 Turret, 252 Drone, 253 Lens, 254 Coil round 2; 265 round 3; 279 round 4 (its line is being added by 279's agent, now running).

## Done when
- The gallery's list shows one Black hole heading and one Cannon heading, each with all its rounds, newest first, and each round's button saying which round (and which look, for the four looks of round 2).
- Each grouped mockup sits under the section of its newest round's ticket's status (so both show under Needs input or Running while 278 and 279 are open).
- Old links (`#m264-1`, `#m278-1` and the others) still open the same round.
- Other mockups show as before.
- The gallery artifact (slug `QtmxLtPsyJxFC4qkYWDcui`) is updated with `index.html` only, and the file is committed with this ticket.

## Decided
- The Black hole and Cannon rounds are rounds within one mockup each (Original ask).

## Your call
- How the grouping is written (for example an optional group field on `M` lines); keep it the smallest change.
- Whether later topics could use the same field (no other groups now).

## Pointers
- `plan/mockups-ball/index.html`: the `M` list, `STATUS`, and `render()`.
- The live gallery may be newer than the working-tree file (agents add lines): read the live `index.html` with `read_artifact` just before publishing, keep every line it has, and make the local file match what you publish.
- 279's agent is adding its own `M` line at the same time; if it is already there, group it; if not, leave a note in Notes saying the line it needs.

## Feedback

## Notes
- Added optional `g` (group heading) and `gr` (round label) fields to `M` lines; `render()` groups by `g || t`, sorts rounds by ticket then round, newest first, and files a group under its newest ticket's status. Keys stay `t-r`, so `#m264-1` and the rest open the same round (checked by running the gallery's script in Node with a stub DOM).
- Black hole: 227 Round 1; 256 to 259 Round 2, Disc/Lens/Pit/Jets; 264 Round 3; 278 Round 4 (under Needs input while 278 is open). Cannon: 226 Round 1; 251 to 254 Round 2, Turret/Drone/Lens/Coil; 265 Round 3.
- 279's line was not in the live gallery yet; it needs `g:"Cannon", gr:"4",` after `r:1,` to join the Cannon heading (which then moves under Needs input or Running with 279).
- Any later topic can use the same two fields; nothing else is grouped. Gallery artifact updated (index.html only) to version 1798421046-9e9a; the local file matches it.
