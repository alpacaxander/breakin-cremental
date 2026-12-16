---
id: 124
title: Delete the code left over from cut mechanics
status: done
kind: build
blocked_by: []
---

## Original ask
> Lean toward deleting for all of these. Split to separate tickets as needed.

(The answer to 105's question 5, on the leftovers it found outside `docs/`.)

## Intent
Code that only serves mechanics the game no longer has is deleted: the brick-rotation input actions and the clip scripts that record cut mechanics.

## Done when
- `project.godot` has no `rotate_ccw` or `rotate_cw` action, and nothing uses them.
- No script in `tests/clips/` records a cut mechanic (105 named setup_*, black_hole_*, booster, cannon, catch, pierce, valve, wormhole, timer_summary, ability_pick and others, at least 17 of 44); Notes list what went.
- Anything else found on the way that serves only a cut mechanic is gone, or listed in Notes if it is not clearly dead.
- `tests/run.sh test` and `tests/run.sh boot` pass; the clips left still run (`tests/run.sh clip <name>` for a sample).

## Decided
- Delete (105's answer: "Lean toward deleting for all of these").

## Your call
- How far to look past the two items 105 named.

## Pointers
- `plan/105-docs-audit.md`, Notes, "Found outside `docs/`".
- `project.godot` (lines 54 and 60), `tests/clips/`, `tests/clips.gd`.

## Feedback

## Notes
- `rotate_ccw`/`rotate_cw` gone from `project.godot` and from `contracts.gd`'s input checks; `Hand.key` (only the cut E-turns used it) gone from `tests/clips/hand.gd`.
- 36 of 44 clip scripts deleted: _kit, mechanic and every clip on them, ability_pick, black_hole_hold/_release, booster, cannon, catch, combo_peak, first_clear, fresh_l2, gold_break, l3_chaos, launch, level_checkerboard/_columns/_pairs, maxed_l2, pierce, rear_paddle, retry, setup_brick/_drag, shockwave, splitter, tb_b1b_tens, tb_b1d_l1/l2/l3, tb_b2b_one_take, tb_b5b_climb, tb_b6b_hole/_volley, tb_b7b_pairs, timer_summary, valve, wormhole, web_buy, web_key (the last two press the cut detail panel's Buy). Each placed items, used Setup, the timer or a cut item; all but the web pair failed to parse. Left and run: cash_out_l3 (its placed layout line dropped), paddle_return, web_fill, tb_b3c_spree. The deletions were swept into other agents' commits (cbbd851, 729eea3), which committed the shared index.
- Your call: looked at what the deleted clips leave behind, nothing further into `src/`. Media README's raw table and re-record loop and demo-release item 27 follow. Not deleted, not clearly dead: `tests/media/beats/b2b.sh`, `b4c.sh`, `trailer/main.txt`, `trailers.sh` and `shorts.sh` still name the deleted masters (tb_*, fresh_l2, maxed_l2, l3_chaos ...); they are the old trailer's recipes, to redo at the re-record. `play_level.gd` still checks Q and E do nothing during Play (harmless).
- test and boot pass; cash_out_l3, paddle_return, web_fill and tb_b3c_spree record without a script error.
