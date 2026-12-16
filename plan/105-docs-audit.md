---
id: 105
title: Audit the docs and propose what to purge and reorganize
status: done
kind: explore
blocked_by: [095]
---

## Original ask
> I want you to audit the current documentation. This should be a low priority ticket. The goal is to purge and reorganize documentation.

## Intent
Audit the current documentation, with the goal of purging and reorganizing it. Low priority: it waits until the ball build's tickets have finished changing the docs *(assumed: blocked on 095, the last build ticket)*.

## Done when
- The user has a list of what to delete, what to merge or move, and what is stale, with a proposed layout for `docs/`, to approve before anything is changed.

## Decided
- Low priority.

## Your call
- How to present the audit (a short report under Notes, or an artifact if a before/after layout reads better).
- What counts as purgeable: suggestions are history the code and git already record (cut designs, "what the ball build cut", pointer-only files such as `docs/design/redesign.md`), repeated facts across files, and text describing code that no longer exists.
- Whether `CLAUDE.md`'s doc list and summary are in scope *(assumed yes, since it indexes the docs)*.

## Pointers
- `docs/` (2,314 lines in `docs/*.md`, `docs/design/*.md`, `docs/business/*.md`) and `docs/business/media/`.
- `CLAUDE.md`, "Docs" section: the current index of what each doc is for.

## Feedback
- On the 5 questions (after the planner explained each with its own take: 1 yes, 2 delete, 3 the root batch and the four cut-mechanic files now and the rest at item 27, 4 its own file `design/onboarding.md`, 5 yes): "Lean toward deleting for all of these. Split to separate tickets as needed."
- Follow-ups: 121 (fix the wrong facts and delete the history), 122 (one home for each fact), 123 (old media), 124 (code leftovers).

## Notes

Audit of `docs/` at `247994d` (16 files, 2,349 lines) and `CLAUDE.md`. Nothing has been changed.

**My calls.** The audit is written here rather than as an artifact, so the follow-up ticket can quote it. `CLAUDE.md` is in scope. "Purgeable" means three things: history that git already holds (cut designs, which ticket a choice came from, "what exists today" logs), a fact stated in more than one doc, and text about code that no longer exists.

### 1. Wrong today (fix whatever else is decided)

| Where | It says | The truth |
|---|---|---|
| `CLAUDE.md`, intro | 31 upgrades on a 31-node web, with Split | 36 upgrades on 36 nodes, with the Splitter (104) |
| `CLAUDE.md`, intro and Arena | A round is lost when a level brick crosses the loss line | A level brick that crosses shrinks the paddle. The round is lost when the boss crosses (levels.md, overview.md) |
| `CLAUDE.md`, intro | "The code is still the chain-reactions build" until 080 to 101 | 080 to 107 are merged; only 089 and 096 are not |
| `design.md` line 5 | "being built (tickets 080 to 097)" | Built |
| `design/redesign.md` | 34 upgrades | 36 |
| `design.md`, Onboarding | "The hints about powers and catching go with them" | The powers and catching are cut |
| `architecture.md`, Stats | `Upgrade.Category` is `ARENA`, `BRICKS`, `POWERS` | The code has `DAMAGE, SPEED, PROCS, SURVIVAL` |
| `architecture.md`, level fields table | `boss_hp` 25, 125, 150; `boss_pay` 40, 1,600, 18,000 | 125, 6,000, 80,000 and 100, 2,000, 30,000 (the scenes and levels.md) |
| `architecture.md`, Tests | `contracts.gd` checks kinds, special-brick counts, `bumper` and `refresh`; the build order cites `src/kinds/` and `Progress.layouts` | None of these exist |
| `architecture.md`, Signals | `ball_added`: "nothing in play does yet" calls `add_ball` | A splitter calls it |
| `art.md`, intro | The 073 to 077 picks are "still to be built" | Each is marked "(built, 0NN)" in the same sentence |
| `demo-release.md`, intro | "has been played by hand" | `CLAUDE.md` says nobody has played it by hand |
| `demo-release.md`, item 13 | Level 3's boss is 150 HP with an 18,000 lump sum and painted Gold Bricks | 80,000 HP and 30,000; no Gold Bricks |
| `demo-release.md`, cut line | Level 1's boss has 25 HP; 41 upgrades | 125 HP; 36 upgrades |
| `devtools.md`, item 32 | 6 keys | 4 keys |
| `business/store-kit.md`, numbers table | 41 upgrades in three categories, 92 nodes, special bricks and powers, followed by "The table above is current" | All of it is from before the ball build |
| `business/release-and-marketing.md` | "a 92-node upgrade web" | 36 |

### 2. Delete

- **`docs/design/redesign.md`**: it only points elsewhere. Its two git refs (`2bff75b`, `12615f0`) can go into one line of `architecture.md`, or nowhere.
- **`docs/combo-effects.md`** (109 lines): a build log. Every item is built, and its "What exists today" describes the game before the build (gold, CATCH IT, abilities in orange). `art.md` already describes each effect as built, except J, the combo fire: move J's description into `art.md`, Effects. About 10 code comments cite its letter ids (`hud.gd`, `level.gd`, `fx.gd`, `fire.gd`, `tests/cases/level.gd`); point them at `art.md` instead.
- **History of the cuts.** `upgrades.md`, "What is cut" (`Progress.GONE` is the record; keep one sentence). The three "X is cut" lines in `physics.md` (the Booster and the rest, Pierce, Catch). In `bricks.md`, "no gold, tough, Booster …" and "Cascade is cut". In `levels.md`, "(the ball build cut them)". In `audio.md`, the list of dropped cues. In `palette.md`, the history paragraph under "Brick colour" and the history in "Meanings" (what cyan, gold and lemon were).
- **Provenance.** Notes such as "072's model", "098's best guesses", "060's option B" and "from ticket 076's option C" appear in about 10 places. Keep one line in `design.md`, "Where it stands", and keep mockup links only where a doc tells a builder to match a mockup.
- **`art.md`, mockups.** The links to the two mockups from before the redesign, and the items under "the mockups are behind the docs" about them. Keep one line: mockups older than 072 predate the ball build, and the docs win.
- **`architecture.md`, "Build order"** (37 lines): how the first build was split into lanes, which is no longer how work runs. Keep "Class names are global" as one rule elsewhere in the file.
- **`demo-release.md`, Onboarding.** The cut items O4, O6, O7, O11 and O12, and the paragraph on Pierce and Catch. Their ids stay retired.
- **`business/store-kit.md`.** The numbers table and the drafts it marks "Needs rewriting" (short descriptions A to C, About and the email), which pitch the retired placement hook (question 2).
- **Committed media from before the redesign**, about 50 MB in `docs/business/media/`. The first 720p batch in the folder's root (five PNGs, `clip.gif` and `clip.mp4`, 18 MB), which `screenshots/` supersedes (demo-release.md already asks about it). `gif/black_hole`, `wormhole` and `splitter`, and `screenshots/03_setup`, which show cut mechanics. The rest goes stale at item 27's re-record (question 3).

### 3. Merge or move: one home for each fact

| Fact | Now in | Home |
|---|---|---|
| Where the build stands | `CLAUDE.md`, `design.md` line 5, `redesign.md`, `art.md` intro, `demo-release.md` intro | One short paragraph in `CLAUDE.md` |
| Every upgrade by category | `design.md` (Upgrade web bullets), `upgrades.md` (Categories and the list), `bricks.md` (Splitters table) | `upgrades.md`. `design.md` names the four categories |
| Mechanics in detail | `design.md`, "Key mechanics" restates each `design/*.md` with its numbers | `design/*.md`. `design.md` keeps one line each, with no numbers, and a link |
| Brick HP and boss numbers | `levels.md` table, `bricks.md` table, `architecture.md` field table (wrong) | The `levels.md` table. `bricks.md` keeps the formula, and `architecture.md` names the fields without values |
| Upgrade screen behaviour (card, buying, level dialog) | `upgrades.md`, "Upgrade screen", and `art.md`, "Upgrade screen" | `art.md`. `upgrades.md` keeps the rules: keys, undo, the web |
| Summary buttons and when each shows | `overview.md` phases table and `art.md` Summary | `overview.md` for the rules; `art.md` for the look |
| Onboarding | `design.md`, `architecture.md` Hints, `demo-release.md` Onboarding (O1 to O15 and the cut line) | The O-list and the cut line move to `design.md`, Onboarding. `architecture.md` keeps the `hints.gd` contract |
| Save and refunds | `overview.md` Save data, `architecture.md` Autoloads, `upgrades.md` Rules | `overview.md` for the rules; `architecture.md` for the file format; one link from `upgrades.md` |
| Combo numbers | `design.md` open question 2, `upgrades.md` Open questions, `balance.tres` | `design.md`, Open questions |

### 4. Proposed layout

```
docs/
  design.md              pitch, loop, progression goals, onboarding (moved in), open questions, risks
  design/
    overview.md          flow, how a round ends, coins, save rules
    levels.md            grid, how a level is built, the advance, the boss, layouts; the one HP and boss table
    physics.md           ball, paddle, Shield (with the cut lines gone)
    bricks.md            HP formula, damage, procs, splitters, chains
    upgrades.md          terms, rules, categories, mechanics by level, the list (no screen section, no "What is cut")
  art.md                 gains the combo fire and the upgrade screen's behaviour; loses the mockup history
  palette.md  audio.md   history trimmed
  architecture.md        stale facts fixed; "Build order" gone
  devtools.md            item 32 fixed
  demo-release.md        the release checklist only
  business/              release-and-marketing.md, store-kit.md (drafts trimmed), media/
deleted: design/redesign.md, combo-effects.md
```

Rough size afterwards: about 1,900 lines, down from 2,349. `CLAUDE.md`'s Docs list drops the two deleted files, and its intro becomes a short status paragraph.

Found outside `docs/`, for a separate ticket: the `rotate_ccw` and `rotate_cw` input actions left in `project.godot`, and at least 17 of the 44 `tests/clips/*.gd` (setup_*, black_hole_*, booster, cannon, catch, pierce, valve, wormhole, timer_summary, ability_pick …), which record mechanics that are cut.

### Questions

1. Delete `combo-effects.md`, move J into `art.md` and repoint the ~10 code comments that cite its letter ids (G2, B, J)?
2. The store-kit drafts that pitch the retired hook: delete them now, or keep them until they are rewritten?
3. The committed media from before the redesign: delete the root batch and the four that show cut mechanics now, and the rest at item 27's re-record? Or all of it now?
4. Onboarding: into `design.md` as proposed, or a file of its own, `design/onboarding.md`?
5. Should the follow-up ticket fix only the docs (sections 1 to 4), with the code-side leftovers above in another ticket?
