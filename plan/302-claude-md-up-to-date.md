---
id: 302
title: CLAUDE.md brought up to date with the 10-level game
status: done
kind: build
parent: 288
blocked_by: [301]
---

## Original ask
> Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done.

(Builds 292 and 294 flagged that CLAUDE.md still describes the 3-level game with four key nodes and the 52-node web.)

## Intent
Bring CLAUDE.md in line with the game as 289 to 301 left it, so the next agent reads the truth: 10 levels on their patterns and order, the 97-node web and its 9 keys, the Black hole, the Cannon and its layout, Frag thrown from the ball, and where the pacing stands.

## Done when
- CLAUDE.md's "What this is", "Current state", "In progress" and "Design constraints" sections match the docs and the code after 301; nothing in it describes the old web, the old keys or 3 levels as current.
- Each claim it makes is checked against the doc or code it summarises.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- CLAUDE.md stays a summary that points to the docs; the docs hold the detail.
- Runs alongside 305 (steady slides, Scatter creeping) and 306 (Big blocks back to its mockup), in its own worktree: describe those two from their tickets as in progress, not as built. Change only CLAUDE.md and this ticket.

## Your call
- What to cut as no longer worth a line, and what "Next" says.

## Pointers
- `CLAUDE.md`; `docs/design.md`, `docs/design/*.md`, `docs/architecture.md`.
- `plan/288-ten-level-addition.md` and the Notes of 289 to 301.

## Feedback

> You can do 304 & 302 in paralell now. Handle merges as needed.

## Notes
- **Changed:** CLAUDE.md's "What this is", "Current state", "In progress" (Balance, Unseen, Open issues), the Docs lines for levels.md, physics.md, bricks.md and upgrades.md, and the Arena, Grid, Ball, Procs, Coins and Content constraints, now describe the 10 levels as places on their patterns in 300's order, the 97-node web with its 5 categories (Damage, Hits, Procs, Income, Control) and 9 key nodes, the Black hole, the Cannon with the paddle 98 units in, Frag thrown from the ball, 293's upgrades, and 301's balance. Each claim was checked against the docs, the level scenes, `data/upgrades/` (97 files, 9 in gold), `web.tscn` (97 nodes) and `Upgrade.Category`. No code changed, so no tests were run.
- **Your call, cut:** the history of 133's pacing build (148 to 162) and the 143/145/164/165 balance passes, which design.md's "Where it stands" holds; the old rates-hunt line, replaced by 303's result. **Next:** a full `bot presets` on 301's numbers, a price pass for levels 5 to 10, then the demo cut as the first 3 levels (from 301's For review and 288's Intent).
- **Found, not changed (docs only):** upgrades.md's "Mechanics by level" table marks Cannon Frag (gold), but `data/upgrades/cannon_frag.tres` is priced in coins and bricks.md's gold list leaves it out.

### For review
- **"Next" set to presets, then prices, then the demo** (others: the demo cut first, or 304's mockup questions first). 301 left levels 5 to 10 unmeasured and asked for the presets run before the demo's levels are cut; the price pass is its other open item.
- **305 and 306 described as in progress, 304 as waiting on the owner** (as the Decided asks); "Unseen" says the levels' motion is seen only in 304's clips.
- **Open issues gained** the unshortened big numbers (294, 296) and the un-re-rendered media (300), both still true in the code; the other option was leaving them to the tickets' Notes.
