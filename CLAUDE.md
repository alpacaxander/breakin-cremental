# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

BreakIn cremental: a horizontal breakout incremental game in Godot 4.7 (GDScript). Before each timed round you place items on a hand-made level, then play it to earn coins; coins buy nodes in an upgrade web. The pitch, core loop, demo scope, open questions and risks are in `docs/design.md`.

**Current state: the demo is built and tuned by the bot, not yet by hand.** The repo was purged on 2026-11-12 (commit `1aa951b`); the demo in `docs/design.md` was rebuilt from the docs (`docs/architecture.md`, "Build order") and then extended to the plan in `docs/design/upgrades.md` ("Mechanics by level"). What the docs describe exists: the rules (`src/sim/`, headless, swept collision), 13 kinds (the Bumper and Refresh are in the code but no node unlocks them), 40 upgrades on a 92-node web with keys (first clears pay 1, 3 and 5), three moving levels (Columns, Pairs, Checkerboard; targets 40, 1,600 and 18,000), every screen, the effects and combo effects, the cues and the music, the onboarding hints, the Admin panel and the phase table (`src/debug/phases.gd`). The release work in `docs/demo-release.md` is built where code can do it (items 3 to 10, 14, 16, 18 to 20 and 23; 17 in part): Linux, Windows and Web exports (`export_presets.cfg`), the icon and version, fullscreen, reset save, the end screen, the feedback and wishlist links (empty, so hidden), credits, the save refund rule and the play log; what waits on a person is its "Waiting on a human". The measured figures are in design.md ("Where it stands") and upgrades.md ("What the bot measured").

- **Balance:** average bot campaigns first clear level 1 on round ~3, then take ~8 rounds on level 2 and ~12 on level 3, so the demo takes ~23 rounds against its goal of ~30.
- **Unseen:** nobody has played it by hand or seen the newer mechanics (Pierce, Catch, the Cannon, the Valve, the Black Hole) or the effects in motion; the audio has not been heard in Godot, and the music only in the browser demo. No build has run on Windows, on a Linux other than NixOS or in a real browser.
- **Open issues:** Cannons are left out of the tick-rate fuzz (shots are extra balls); a 300-seed rates hunt (`FUZZ_ONLY=rates FUZZ_ROUNDS=300`) fails on 7 seeds, traced to moving levels (a step that waits for a ball retries on step boundaries); the bot's skills barely differ on levels 2 and 3, since no level marks aim cells, so "beatable with skill" can't be told apart by skill; phase 3.3 pays ~1.9× phase 3.2 by stacking the later Wormhole, Splitter and Gold Brick copies, with no single cause.

## Commands

Godot, xvfb-run and Node are not on PATH. They come from the Nix dev shell. `tests/run.sh` enters it by itself; for anything else run `nix develop`, or prefix the command with `nix develop -c`.

```sh
tests/run.sh import           # import assets: once in a new checkout, and after adding files
tests/run.sh test             # headless self-check: "ok" or FAIL lines, exit 1 on a failure
tests/run.sh test rules       # only tests/cases/rules.gd
tests/run.sh boot             # the main scene, headless, for 5 seconds; fails on any error
tests/run.sh shots            # screenshots of the real game, bloom and CRT included, to tests/out/shots/
tests/run.sh shots hub fx     # only those shot lists
tests/run.sh shots store      # the store page's pictures from real play, mostly strips to pick a frame from
tests/run.sh render logo      # marketing renders through the real bloom, keyed to transparent PNGs at 1x/2x/4x, to docs/business/media/render/ (hidden Hyprland workspace)
tests/run.sh clip cash_out_l3 # a clip (tests/clips/<name>.gd; contract atop tests/clips.gd) to docs/business/media/raw/<name>.mp4, 1920x1080 60 fps; MEDIA=<dir> writes elsewhere, knobs as name=value (seconds=8 size=1080x1920)
tests/run.sh bot              # the balance bot's report: every level fresh and maxed, then a campaign (minutes)
tests/run.sh bot check        # the bot's own self-check, 2 seconds
tests/run.sh bot batch level=1 ranks=fresh skill=all seeds=20 layout=empty   # one table; keys are in tests/balance.gd
tests/run.sh bot campaign skill=average rounds=400
tests/run.sh bot campaign skill=average bases=20   # 20 campaigns (base 0, 100 ...) in a row and the progression table: each level's start and clear, with rounds, coins and nodes (about an hour)
tests/run.sh bot merge files=a.json,b.json         # one progression table from several such runs, each played in its own checkout with its own base
tests/run.sh bot phases level=3 skill=all seeds=20 # each phase of the phase table (src/debug/phases.gd): what a round pays and how often it clears; phase=1, 2 or 3 for one
tests/run.sh export           # release builds (linux, windows, web or all; all by default) into build/<platform>/ with the licences, then the Linux build headless for 5 s with tests/export.gd
nix develop -c godot          # open the editor
```

- `tests/run.sh` moves `user://` to `tests/out/user`, so worktrees running at once share nothing and no run touches the player's save. `tests/run.sh <godot args>` passes anything else to Godot.
- Tests are plain checks with no framework: one case file per lane in `tests/cases/` and one shot list per lane in `tests/shots/`, plus the few that belong to no lane (the fuzz and play-test cases; see "Tests" in `docs/architecture.md`). `tests/test.gd` and `tests/shots.gd` describe the format. A Godot error during a case fails it.
- Tests and shots run as scenes, because a `godot -s` script cannot see the autoloads. Screenshots need the virtual display; `--headless` renders nothing.
- There is no lint or build step.

## Docs

Every value in the docs is provisional. Where the docs give no number, pick a sensible starting value and keep it easy to tune.

- `docs/design.md`: the summary. Pitch, loop, mechanics, controls, onboarding, the demo's scope and the open questions (coin formula, combo numbers, arena size ceiling, screens with no mockup).
- `docs/design/overview.md`: screen flow (menu → play scene switching between Upgrades and Level), level phases (setup → 20 s play → summary, with Retry) and end conditions, how coins are paid, save contents.
- `docs/design/levels.md`: grid rules, per-level arena size and zoom, and the three demo layouts.
- `docs/design/physics.md`: ball and paddle behaviour (constant speed, paddle bounce angle, minimum angles, launch, collision).
- `docs/design/placeables.md`: the two kinds of placeables (free-form and placeable bricks), each item, their counts and saved layouts.
- `docs/design/upgrades.md`: the upgrade web, its four categories (Arena, Placeables, Bricks, Abilities) and the upgrade screen, with keys, previews and undo. It gives the mechanics by level and the phase table with what the bot measured, draws the demo's 92-node web and lists its 40 upgrades with effects and costs, what each special brick does and what the abilities do.
- `docs/design/redesign.md`: the 2026-12-13 redesign, decided but not built: no placeables, Setup or timer; an advancing field with a boss, special-brick counts and a power queue. Where it disagrees with the other docs, it wins.
- `docs/art.md`: every size, position, effect, font and UI rule, in pixels at a 1280 × 720 frame. It links the mockup artifacts; if they disagree, fix whichever is wrong so they match. It lists where the mockups are currently behind the docs.
- `docs/combo-effects.md`: the combo's effects, as built. `docs/devtools.md`: the Admin panel and the dev tools still to build. `docs/demo-release.md`: what is left before the demo is released.
- `docs/business/`: the business side. `release-and-marketing.md` (storefronts, pricing, marketing, the timeline to launch), `store-kit.md` (store copy, privacy policy, creator outreach, festivals, name candidates: drafts) and `media/` (store screenshots and clips; see demo-release.md item 27).
- `docs/palette.md`: the only place colours are defined, each hue tied to one meaning.
- `docs/audio.md`: how sound is synthesised by a script (reused from the purged build), the cue list, playback rules, and how the music is made and played.
- `docs/architecture.md`: how the code is organised. Rules (`src/sim/`, no nodes) are kept apart from screens and data; it gives the scene tree, autoloads, the round's signals, the file layout, the tests and the build order. Follow it when writing code.

## Design constraints that shape the code

These are spread across several docs:

- **Arena:** the paddle is on the left edge and moves up and down; the back wall is on the right and the paddle side is open. Losing the last ball ends the round, unless a charge is held, a ball is caught or held in a Black Hole, a drop is still falling or the opening volley has a ball to come; the bricks broken so far are still paid.
- **Grid:** each level sets its row count, and columns = rows × 4. The base is 64 × 16 with 16 × 32 px cells; other sizes zoom everything inside the arena by 16 ÷ rows, while the arena frame and the UI stay fixed. A brick is 1 column × 2 rows (a 16 × 64 cell, drawn at 14 × 62) with HP (default 1) shown by its colour.
- **Ball:** constant speed. Bounces change its direction only; speed changes only through boosts (Booster, Shockwave, Rear Paddle, Black Hole), which last the round, except the Rear Paddle's, which lasts until the ball next touches the paddle (or is caught). Collision is swept, and a brick hit resolves against one edge. The paddle chases the mouse at paddle speed.
- **Placeables:** free-form items go anywhere clear of bricks and the paddle lane (some rotate), and placeable bricks snap to empty grid cells. Each copy of an unlock upgrade owned (its rank) allows one more; special bricks follow the same rule and are picked again every attempt.
- **Coins:** calculated from the round's tally of hits, bricks broken (by type) and combos, not handed out per brick. Every hit on a level brick scores 1 point, broken or not (a break scores the kind's worth), and every one grows the combo as a break does; a running combo multiplies every point. Placed bricks pay nothing, don't count toward a clear and grow the combo only when they break (Refresh blocks never do).
- **Hand-made content:** each level is its own scene, painted in the editor (for example a TileMapLayer) with per-brick HP. The upgrade web is a scene that holds layout and connections; each upgrade's cost, growth, max rank and effect are in its own resource file. There is no procedural generation.
- **Structure:** rules, screens and data are separate layers (see `docs/architecture.md`). Adding a level, an upgrade, a placeable or a brick kind should mean adding a file.
- **Save:** one slot holding the coin balance, each upgrade's rank, the web nodes bought, the highest level unlocked, each level's placed layout and how many times each hint has shown; keys are not stored but counted from the levels cleared less the key nodes owned. Nothing else about a level in progress is saved. Settings are stored separately.
- **Rendering:** stretch mode `canvas_items`, aspect `keep`, at 1280 × 720. Shapes are flat and drawn in the engine (`ColorRect`, `Polygon2D`, `draw_rect`), with no textures. Use squares, never circles. Glow comes only from WorldEnvironment bloom with HDR 2D on: the threshold sits above the slate neutrals and lit colours are pushed over it. White is reserved for the ball and its trail.

## History

The purged implementation at `1aa951b^` was a different design (a "Peglin, but breakout" roguelike run), with `src/`, a headless `tests/test.gd` self-check and generated art and audio. Use `git show 1aa951b^:<path>` to reuse a piece, such as ball and paddle physics, but don't restore it wholesale.

## Conventions

- Ponytail style: make the smallest change that works, and mark deliberate shortcuts with a `# ponytail:` comment that names the ceiling and the upgrade path.
