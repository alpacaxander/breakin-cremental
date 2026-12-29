---
id: 319
title: The briefs for levels 4 to 10's music and backdrops
status: done
kind: build
parent: 318
blocked_by: []
---

## Original ask
> Have a ticket to decide the input requirements so the results are presented and designed like the original levels were. Then have 3 sub agents music for each level, 3 sub agents for backdrops for each level, An agent that organizes the work into a mockup.
>
> You should be able to paralellize a lot.

(Asked how to split the agents, the owner chose "3 per level (42 agents)": 3 music and 3 backdrop agents for each of the 7 levels, each making one level's version.)

## Intent
Decide the input requirements for 320 to 362, so each version is designed like the demo's three levels' music and backdrops were and comes back in a form 362 can present the way they were presented.

## Done when
- `plan/briefs/318-music.md` and `plan/briefs/318-backdrops.md` exist. Each holds:
  - the shared context a version agent needs: the game, the level's pattern and how it moves, how the demo's pieces or backdrops were designed and what they must keep in common with them, and the owner's past feedback on them, quoted;
  - for each of the seven levels, three distinct concepts, one per version (version 1, 2, 3), so ticket "<medium> for <pattern>, version <k>" finds its own;
  - the file contract: what a version makes, in which folder (one folder a version, under `plan/mockups-ball/r/`), and in which form, so 362 can play or draw every version the same way;
  - a check a version agent runs on its own output, and the return format (what goes in its ticket's Notes).
- What 362 needs to present them as the originals were presented is written down (in either brief or both).
- Any helper the versions share (a check script, a player or drawing harness) is under `plan/briefs/`.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- 318's Decided.
- Write only under `plan/briefs/` and this ticket.

## Your call
- What "presented and designed like the original levels were" requires, found from how they were made.
- The concepts, the contract and the checks; whether a music version is a full piece with the heat layers or the base stems only; whether a backdrop version proposes a new tint (palette.md is the only place colours are defined), a motif, or both.

## Pointers
- Music: `docs/audio.md`, `assets/audio/music/gen.js`, `assets/audio/music/kit/` (`engine.js`, `pieces/columns.js`, `pairs.js`, `checkerboard.js`, `heats/`, `payoffs/`); the "BreakIn Layered Music" artifact (dc55d3d3-2abe-42c7-9841-af620831e4af), where the demo's pieces were heard and picked; the sessions of 2026-12-01 and 12-02 in `~/.claude/projects/-home-paulsell-projects-breakin-cremental/*.jsonl` (search, don't read whole), where they were made.
- Backdrops: `docs/art.md` (the Backdrop row), `docs/palette.md` (Level tints), `src/level/arena.gd` (motif, `MOTIF_SHARE`), `levels/*.tscn` (`tint`, `motif`); the "Backdrop Mixer" (d46c13db-7d92-4b05-973c-623f833d5150) and "Level backdrop textures" (36cde819-4a8e-41a9-9f3e-55ace5333579) artifacts, where they were picked.
- The patterns: `docs/design/levels.md` ("Level n: ..."); their motion, `plan/mockups-ball/r/304-3-movement.html` and its clips in `plan/mockups-ball/r/304-3/`.
- The gallery's new form: `plan/317-gallery-better-pattern.md`, `plan/mockups-ball/index.html`.

## Feedback

## Notes
- Wrote `plan/briefs/318-music.md` and `318-backdrops.md`: the shared context (how the demo's three were made and judged, the owner's words quoted from the sessions of 2026-12-01 and 12-02), three concepts a level named by ticket, the contract (one folder a version, `plan/mockups-ball/r/<ticket>/`), the check, the return format and what 362 presents.
- Helpers: `318-music-check.js` (renders a `piece.js` with the game's kit and Firestorm, gen.js's numbers and limits); `318-backdrop.js` (arena.gd's backdrop in JS, for Node and the page) with `318-backdrop-check.js` (rules, `still.png`, `backdrop.png`, `strip.png`); `318-field.gd` records each level's first 12 s from the rules into `318-field/<level>.json` (15 MB). Each check was run on the demo's pieces and a test backdrop; the harness draws the same in Chrome.
- The field was recorded on the working tree with 316's level order (4 Scatter to 10 Jostle, uncommitted at the time). If 316 or 315 change the levels again, run `318-field.gd` again.

### For review
- **Music: base stems and a chart only, not a heat of its own.** The heat (Kindling's arps, Firestorm) is made from each piece's chart and tempo, as the game does, and Jackpot is shared. Other: each version writes its own heat. Why: the owner picked one heat and payoff for every level, and the desk heard every piece through it.
- **Music: any key, not white keys only.** The demo used C major, D dorian and E phrygian. 21 more pieces on white keys alone would leave four modes. Each concept has its own key, and the check rejects the demo's three. Other: white keys only, reusing modes.
- **Backdrops: a new tint and a motif, both.** Other: a motif only, keeping today's tints. Why: the owner wanted "the background different per level" for screenshots, and five of the seven share sea or rust today. Each concept names a hue family, spread so the picks can differ from each other and from the demo's three. The check keeps each tint dark (under the slate `424c6e`) and at least 20° of hue from the demo's.
- **The motif moves only with the field** (`off`, at half its columns), with no motion of its own. Why: the owner said "Have the motif move half the distance as the main content". Other: a motif with its own slow drift, which the owner dropped from the mixer.
- **362 plays the field recorded from the game's rules,** not a JS imitation of each pattern as the mixer had. Bricks are drawn flat, with the back wall at the grid's edge. Other: still frames, or the 304-3 clips beside the backdrops (the Locks clip is out of date).
- **The concepts are mine:** each tied to its pattern's motion, as the demo's three were (march, duet, gated). The keys and tempos run 100 to 176 bpm. Other: let each version pick its own concept, which would risk three near-copies a level.
