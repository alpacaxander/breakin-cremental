# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

BreakIn cremental: a horizontal breakout incremental game in Godot 4.7 (GDScript). Each round the field, with a boss at its far end, advances on the paddle; you play until the boss dies, the boss crosses the loss line or the last ball is lost (a level brick crossing it breaks and shrinks the paddle, whose length is its HP and grows back; with no paddle left the ball is lost), and every round pays coins for the bricks it broke, which buy nodes in an upgrade web that builds the ball: its damage, its speed and the procs its hits set off. The pitch, core loop, demo scope, open questions and risks are in `docs/design.md`.

**Current state: the demo is built, with the ball build.** Brick HP grows with depth and level against the ball's damage; Ball Speed, the Return Lane, and flat, uncapped boosts from Boss Rush and booster bricks; four procs (Explosion, Chain Lightning, Frag, Burn), each with its own trigger and damage upgrade, that chain on their own; Crit, Boss Damage, Boss Slow and the conditional damages (Execute, Opener, Deep Strike); bricks of 1 to 4 squares; splitter, shove and booster bricks (the booster is 155's Valve in sky, with Booster Charges and One-Way); Bounty, +1 coin a brick broken, in the place of Fracture, which is gone; Vaults, whose core pays gold, a third resource; Arena Size; Brick Density, which packs each level's pattern tighter its own way; the Shield; Multiball, whose lost balls respawn on the paddle; the Guide and Guide Bounces; a boss that throws bricks; 52 upgrades on a 52-node web (141's layout C, Damage its seed) in five categories (Damage, Speed, Procs, Survival, and Gold, each key node's multiplier, priced in gold), each priced in one resource, with 1 key a first clear for one of four key nodes (Chain Lightning, Splitter, Explosion, Frag) behind coin gates. Also built: three levels (Columns, March, Checkerboard), every screen, the effects, the music, the onboarding hints, the Admin panel and the phase table (`src/debug/phases.gd`), and the release work in `docs/business/demo-release.md` that code can do (items 3 to 10, 14, 16, 18 to 20 and 23; 17 in part); what waits on a person is its "Waiting on a human". Where the code and the docs disagree, find out which is wrong.

**In progress: the incremental pacing (133).** Built: three phases a level (bricks too tough; boss reached, from the first round that takes 25% of its HP; boss farmed) paced from 10 to 20 rounds on level 1 down to 1 or 2 by level 10 (design.md, "Progression"); the paddle shrinking to 0; the balance bot (one player sampling single rounds in parallel, chained into paths by strategy, with an HTML report); the new upgrades and web; balance passes 143 and 145; then 148 to 162 (flat pay a brick, Damage as the seed, 3-wide groups, the boss's throws, the respawn and the Guide, brick shapes, Bounty, the Valve booster, sky blue, Multiball in level 1, phase 2 at 25%). Next: a short and a long balance pass over those changes (164, 165).

- **Balance:** 143 tuned the pacing in a quick pass with the bot's paths and 145 in depth (the levels reshaped to the level-design guidelines in `docs/design/levels.md`); after 148 changed the pay, 164 retuned it in a quick pass and 165 refined it from full runs of all strategies (design.md, "Where it stands", and its report in the ball build gallery); the owner rebalances after playing.
- **Unseen:** nobody has played it by hand or seen the redesign or the effects in motion; the audio has not been heard in Godot, and the music only in the browser demo. No build has run on Windows, on a Linux other than NixOS or in a real browser.
- **Open issues:** the logic fuzz models no boss; a 300-seed rates hunt (`FUZZ_ONLY=rates FUZZ_ROUNDS=300`) failed on 7 seeds before the redesign, traced to the advance (a step that waits for a ball retries on step boundaries), and has not been run since; the store copy is still to be written from the new hook. Open looks: the web's category colours and the coins' amber, not yet seen by the owner; lit sky sits close to the logo's cyan (palette.md).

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
tests/run.sh bot              # a sample of every level on a fresh save: what a round pays, how far it gets, damage by source
tests/run.sh bot check        # the bot's own self-check, 5 seconds
tests/run.sh bot sample level=1 ranks=max seeds=200 workers=8   # one sample over 8 processes; keys are in tests/balance.gd
tests/run.sh bot sample level=3 phase=2            # the copies the phase table (src/debug/phases.gd) owns at a phase; ranks= adds on top
tests/run.sh bot sweep level=stairs rows=32 density=40 speed=60   # end-of-round coins at 11 upgrade sets along one fixed buying order, every pattern at level 2's HP (steps=, seeds=, hp=)
tests/run.sh bot paths        # an upgrade path for each strategy from a fresh save: phases, the web at each change, flags (strategy=, rounds=, seeds=)
tests/run.sh bot procs        # a path for each proc's personality (Explosion, Chain Lightning, Frag, Burn first), compared on coins a round, rounds to each phase and clear, and each proc's share of the damage; bot page from=procs to=<page> draws it
tests/run.sh bot page         # bot paths' JSON into the gallery's report page, plan/mockups-ball/r/138-1-bot-report.html (from=, to=)
tests/run.sh export           # release builds (linux, windows, web or all; all by default) into build/<platform>/ with the licences, then the Linux build headless for 5 s with tests/export.gd
nix develop -c godot          # open the editor
```

- `tests/run.sh` moves `user://` to `tests/out/user`, so worktrees running at once share nothing and no run touches the player's save. `tests/run.sh <godot args>` passes anything else to Godot.
- Tests are plain checks with no framework: one case file per lane in `tests/cases/` and one shot list per lane in `tests/shots/`, plus the few that belong to no lane (the fuzz and play-test cases; see "Tests" in `docs/architecture.md`). `tests/test.gd` and `tests/shots.gd` describe the format. A Godot error during a case fails it.
- Tests and shots run as scenes, because a `godot -s` script cannot see the autoloads. Screenshots need the virtual display; `--headless` renders nothing.
- There is no lint or build step.

## Docs

Every value in the docs is provisional. Where the docs give no number, pick a sensible starting value and keep it easy to tune.

- `docs/design.md`: the summary. Pitch, loop, a line on each mechanic with a link to its doc, progression, controls, the onboarding hints (O1 to O15 and the cut line), the demo's scope, the open questions (coin formula, combo numbers, arena size ceiling, balance, screens with no mockup) and the risks.
- `docs/design/overview.md`: screen flow (menu → play scene switching between Upgrades and Level), the round (play → summary, with Retry) and its end conditions, how coins and keys are paid, the save and its refund rules.
- `docs/design/levels.md`: grid rules, per-level arena size and zoom, how a level is built, the advance, the loss line, the boss (with the one table of each level's brick HP and boss numbers), and the three demo layouts.
- `docs/design/physics.md`: ball and paddle behaviour (constant speed, Ball Speed, the Return Lane, paddle bounce angle, minimum angles, launch, collision, a split ball, the Shield).
- `docs/design/bricks.md`: the brick HP formula, damage and crit, the procs (Explosion, Chain Lightning, Frag, Burn), splitter, shove and booster bricks, Vaults, and how they chain.
- `docs/design/upgrades.md`: the upgrade web and its rules (keys, previews, undo) and its five categories (Damage, Speed, Procs, Survival, Gold). It gives the mechanics by level and lists the 52 upgrades with effects and costs.
- `docs/art.md`: every size, position, effect, font and UI rule, in pixels at a 1280 × 720 frame, and how the upgrade screen behaves. It links the mockup artifacts; if they disagree, fix whichever is wrong so they match. It lists where the mockups are behind the docs.
- `docs/devtools.md`: the Admin panel and the dev tools still to build. `docs/business/demo-release.md`: what is left before the demo is released; `docs/business/release-timeline.md`: the phases and Steam's waits from now to the full release.
- `docs/business/media/`: store screenshots and clips; see `docs/business/demo-release.md` item 27.
- `docs/palette.md`: the only place colours are defined, each hue tied to one meaning.
- `docs/audio.md`: how sound is synthesised by a script (reused from the purged build), the cue list, playback rules, and how the music is made and played.
- `docs/architecture.md`: how the code is organised. Rules (`src/sim/`, no nodes) are kept apart from screens and data; it gives the scene tree, autoloads (with the save file's format), the round's signals, the hints' contract, the file layout and the tests. Follow it when writing code.

## Design constraints that shape the code

These are spread across several docs:

- **Arena:** the paddle is on the left edge and moves up and down; the back wall is on the right (riding on the boss once it is nearer) and the paddle side is open, with the Shield's layers behind the paddle. The field advances toward the paddle one column per step on a beat set per level; a step waits for a ball in its way, at most 2 s. A level brick crossing the loss line (4 brick widths right of the paddle) breaks, paying nothing, and takes 12 units of the paddle's length for each, down to 0, where the paddle catches nothing; the paddle's length is its HP and grows back after a pause. The round is won when the boss dies and lost when the boss crosses the loss line or the last ball is lost, unless a chain is still to land or the opening volley has a ball to come. With Multiball a lost ball respawns on the paddle 5 s later, fired alone, while a ball is still in play. The boss throws the pattern's next bricks in front of the moat when a ball hits it (at most every 5 s) and on its own every 20 s (10 s below a third of its HP). Every round pays.
- **Grid:** each level sets its row count, a multiple of 4, and columns = rows × 3.75. The base is 60 × 16 with 16 × 32 unit cells; everything inside the arena zooms by 1.1875 × 16 ÷ rows (`Board.SCALE`), while the arena frame and the UI stay fixed. A painted brick is 1 column × 2 rows (a 16 × 64 cell) with HP that grows from the pattern's front to its back and with each level; as the round is built its squares are refilled with bricks of 1 to 4 squares, each with its share of the HP, shown only by a hole sized by the share lost. Every brick is plain magenta, and Explosion, Splitter, Shove and Booster make some painted bricks explosive (red), splitter (sky blue), shove (green) or booster (sky chevrons on a dim body, 155's Valve: a ball passes through, spending a charge, and with One-Way one moving toward the paddle bounces off it) as they are made. Sky (`00cdf9`) is the player's colour, every blue in the game.
- **Ball:** base 500 units/s plus 10% per Ball Speed copy, plus its boosts. Bounces change its direction only; Boss Rush (each hit on the boss) and a pass through a booster each add a flat amount for the rest of the round, with no cap, and the Return Lane caps a ball moving toward the paddle near it. Each hit deals the ball's damage, which may crit, raised by Execute, Opener and Deep Strike when their conditions hold and by Boss Damage on the boss. Collision is swept, and a brick hit resolves against one edge. The paddle chases the mouse at paddle speed. With the Guide, a ball waiting on the paddle shows a dashed line of its way, bouncing on with Guide Bounces.
- **Procs:** each has its own trigger: an explosive brick (10% a brick, divided by its area, with Explosion's one key copy, rolled as it is made) blasts when it breaks; a ball's hit rolls Chain Lightning at its chance plus the ball's static charge, which grows while the ball is away from the paddle; the paddle loads a ball with Frag charges, each spent on its next brick hits for shards 0.15 s later; and above a combo multiplier a ball's hit sets the brick burning. Each deals its own share of the hit's damage. A proc's hit sets off only explosive bricks and burning bricks' spread, and each step it sets off lands 0.15 s after the last. Each upgrade's resource file says which stat it adds to.
- **Coins:** a level brick pays when it breaks: its size (its squares, at most 4) plus the level's number, plus 1 a Bounty copy, times the running combo's multiplier, whatever its HP; damage on a brick left standing, the boss (which pays no lump sum, only its first kill's key) and a thrown brick pay nothing. Every hit, a proc's included, grows the combo, but a Vault core's, which pays 1 gold instead.
- **Content:** each level's pattern is its own scene, painted in the editor with per-brick HP (a multiplier on its column's HP); the round repeats it to the level's end distance, then a moat and the boss. The upgrade web is a scene that holds layout and connections, one node per upgrade; each upgrade's cost, growth, max rank and effect are in its own resource file.
- **Structure:** rules, screens and data are separate layers (see `docs/architecture.md`). Adding a level, an upgrade or a proc should mean adding a file.
- **Save:** one slot holding the coin and gold balances, each upgrade's rank, the highest level unlocked and how many times each hint has shown; keys are not stored but counted from the levels won less the key copies owned. Nothing else about a level in progress is saved. Settings are stored separately.
- **Rendering:** stretch mode `canvas_items`, aspect `keep`, at 1280 × 720. Shapes are flat and drawn in the engine (`ColorRect`, `Polygon2D`, `draw_rect`), with no textures. Use squares, never circles. Glow comes only from WorldEnvironment bloom with HDR 2D on: the threshold sits above the slate neutrals and lit colours are pushed over it. White is reserved for the ball and its trail.

## History

The purged implementation at `1aa951b^` was a different design (a "Peglin, but breakout" roguelike run), with `src/`, a headless `tests/test.gd` self-check and generated art and audio. Use `git show 1aa951b^:<path>` to reuse a piece, such as ball and paddle physics, but don't restore it wholesale. The chain-reactions design that came between, with its implementers' decisions, is `git show 2bff75b:docs/design/redesign.md`; the docs as it left them are at `12615f0`.

## Conventions

- Ponytail style: make the smallest change that works, and mark deliberate shortcuts with a `# ponytail:` comment that names the ceiling and the upgrade path.
