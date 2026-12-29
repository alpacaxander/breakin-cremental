---
id: 304
title: The new levels against their last design mockups
status: done
kind: explore
parent: 288
blocked_by: [305, 306]
---

## Original ask
> Start up a report on the differences between the new levels and the last design mockup. Identify the key differences and present them concisely.

## Intent
A short report on how each of the ten levels, as the game now builds them, differs from the last design mockup made for its pattern. Only the key differences, presented concisely.

## Done when
- For each of the ten patterns, the report names the mockup it compares against and its key differences from the built level (layout, movement, density, sizes, boss throws, whatever differs that matters), or says it matches.
- The differences are short enough to read at a glance: a line or two each, the biggest first.
- The report is a page in the ball build gallery, linked under `## Notes`.

## Decided
- "The new levels" are the levels as committed, in 300's order. 301 is running and may still change HP, pace and density in `levels/`: compare against the last commit, not the working tree, and run any Godot export from a separate worktree (`git worktree add`) so 301's files and `tests/out/` are left alone. Remove the worktree when done.
- Only the key differences, concisely (the owner's words).

## Your call
- *(assumed)* "The last design mockup" read as each pattern's last mockup round (the picks of 203 to 208 and 223, with 209 for big arenas and 210 for density). Columns, March and Checkerboard predate those rounds: compare them with whatever their last mockup was, or with `docs/design/levels.md` if they have none, and say which.
- Whether a side-by-side picture helps for a difference, or a line of text is enough.
- What counts as key: lean toward what the owner would see playing, not internals.

## Pointers
- Built levels: `levels/*.tscn` (the ten pattern scenes and `level_1` to `level_10`), `src/sim/board.gd`, `src/sim/level_move.gd`, `docs/design/levels.md`; `tests/dump_levels.gd` exports what the game builds (221).
- Last mockups, in `plan/mockups-ball/r/`: `203-3-wide-bands-opening.html` (Stairs), `204-4-halftone-sizes.html` (Scatter), `205-4-slabs-sizes.html` (Locks), `206-4-relay-grow.html` (Teeth), `207-4-shove-sizes.html` (Big blocks), `208-2-squadrons-sizes.html` (Invaders), `223-1-jostle.html` (Jostle), `209-2-big-arenas-true-height.html`, `210-1-density-range.html`, `221-1-level-explorer.html` (the game as it was before 288).
- The gallery: `plan/mockups-ball/index.html` (its `M` list) and artifact c17cd350-d2bc-4689-8b25-a43735ea50ad. Each pattern's ticket Notes (`plan/203-*` to `plan/224-*`) say what was built where it differs.

## Feedback

> Show the movement

(Round 2, answering the planner's offer: each level's field recorded from Godot over a few beats and played back on the page, beside a link to its mockup. Same rules as round 1: the committed levels, exported from a separate worktree. Questions 1 and 2 stay open.)

> Fix all of the jumping. Bricks should slide steadily when moving.
>
> Jostle is a little special because it moves when hit as well. Show this in the mockup so I can see it.
>
> Fix big blocks
>
> Scatter should move constantly slowly without jumps or slides.

(Round 3, after 305 and 306: the movement page recorded again from the fixed levels, and Jostle recorded with a ball in play so its crates are seen moving when hit. The fixes are build tickets 305, steady slides and Scatter, and 306, Big blocks.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m304-1 (gallery round 304-1, `plan/mockups-ball/r/304-1-levels-vs-mockups.html` with its data `r/304-1-levels.js`, gallery version `1798504781-e30c`; the page, its data and the gallery's `M` line are in the working tree, not committed).

- **Built from:** `tests/dump_levels.gd` run in a throwaway worktree at cef004e (NAMES set to levels 1 to 10, own rows, rank 0; not committed), so 301's uncommitted `levels/` edits are not in it. Worktree removed.
- **The key differences, biggest first:** the place now sets size and pace (12 to 48 rows, 1 to 2.6 columns a second), where the mockups had 12 to 24 rows and 1 a second. Every pattern starts at 25%, so Stairs, Locks and Blocks (mocked at 47 to 50%) open far thinner: Locks' shut slabs no longer seal rooms, and Blocks' short blocks are slivers. The mockups' extra motion is not drawn: Locks' snap, Teeth's slide, Blocks' weight, and the Invaders and Jostle step glow. Every boss throws. Invaders' front at column 44 is off its 12-row screen. March is the only level that matches outright; Scatter and Jostle match apart from size and pace.

My calls:
- **Last mockup:** each pattern's last round (203-3, 204-4, 205-4, 206-4, 207-4, 208-2, 223-1). Columns, March and Checkerboard have no pattern round of their own, so they are compared with 210-1, the last mockup that drew them (at their old places, 12, 16 and 20 rows).
- **Pictures:** each level is drawn whole as the game builds it, from the dump. The mockups are linked, not redrawn: they are live pages already in the gallery. Numbers go in one table (rows, fill, columns a second); the lines under each picture say what is seen in play.
- **Left out:** HP and boss numbers (balance, not design), and the 1-to-4-square pieces (every level, mockups included, since 204).

Questions:
1. Should any of these go back toward the mockup? The likeliest are a higher rank 0 for Stairs, Locks and Blocks, and Invaders' front column on a 12-row level.
2. Should the mockups' undrawn motion (Locks' 0.4 s snap, Teeth's slide, Blocks' weight, the Invaders and Jostle step glow) become a ticket?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m304-2 (gallery round 304-2, `plan/mockups-ball/r/304-2-movement.html` with its ten clips in `r/304-2/l1.mp4` to `l10.mp4`, 6 MB; gallery version `1798506359-0b4a`; the page, the clips and the gallery's `M` line are in the working tree, not committed).

- **Recorded:** in a throwaway worktree at 7fee5b8 (the same `levels/` as cef004e), with a clip `tests/clips/m304.gd` (not committed) on `tests/clips/tb2_ch6_kit.gd`: a fresh save, each level's first 16 s at 1280 × 720, bloom and CRT on, re-encoded to 960 × 540. `tests/run.sh clip` deleted every AVI over a Godot leak error at exit, so the same Godot and ffmpeg commands ran without its error check. Worktree removed.
- **What the clips show:** what jumps and what slides. Every horizontal step glows for 0.4 s, then slides in 0.12 s. The moves up and down (Locks' flip, Teeth's wall trade, Invaders' ticks) jump in one frame with no glow, and Jostle's steps get no glow either. Against the mockups' motion: March, Stairs and Scatter match apart from pace. Locks, Teeth and Invaders jump where the mockups eased or slid. Jostle steps where its mockup moved at a steady rate. Blocks has the standard step, not the mockup's heavy shove.

My calls:
- **The ball stays on the paddle** (`round.held = false` with no launch), so the field moves at the level's true pace with no step waiting for a ball and no breaks to distract. As a result, Jostle's loose crates (knocked by a ball) are not shown.
- **Clips, not a redrawn replay:** the game's own picture, so the glow and slide are in it. The mockups are linked, not recorded.

Questions 1 and 2 above still stand. Question 2 now has the clips to judge by.

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m304-3 (gallery round 304-3, `plan/mockups-ball/r/304-3-movement.html` with its ten clips in `r/304-3/l1.mp4` to `l10.mp4`, 24 MB; gallery version `1798514607-96e4`; the page, the clips and the gallery's `M` line are in the working tree, not committed).

- **Recorded:** in a throwaway worktree at bea147d (305 and 306 in), with round 2's clip `tests/clips/m304.gd` written again (not committed): a fresh save, each level's first 16 s at 1280 × 720, bloom and CRT on, re-encoded to 960 × 540. As in round 2, the Godot and ffmpeg commands ran without `tests/run.sh clip`'s error check, which trips on a Godot allocator error at exit and deletes the AVI. Worktree removed.
- **What the clips show:** no move jumps any more. Locks' doors, Teeth's wall trade and the Invaders sweeps slide like the steps toward the paddle. Scatter and Jostle creep at a constant rate. Blocks opens on tall and short blocks 10 apart, with the heavy shove. On Jostle, crates the ball hits come loose, turn and drift while the field creeps around them.

My calls:
- **Jostle with a ball, the rest without:** Jostle runs 20 s with the ball launched at once and the bot at the paddle. Seed 1 was picked because the ball stays in play the whole 20 s; seeds 7 and 2 lost it at 9 s and 6 s. The other nine keep round 2's ball on the paddle, so their beats are the level's own.
- **Lines rewritten from round 2's** for the new motion. The remaining differences from the mockups are pace (the place sets it), Locks' linear half-beat slide against the mockup's 0.4 s ease, Blocks' strip capped at 0.38 s by level 10's beat, and its steady slides in place of eased ones (306's For review).

Questions 1 and 2 above: question 2 (the mockups' undrawn motion) is answered by 305 and 306, apart from those three. Question 1 (Stairs' and Locks' rank 0, Invaders' front column) still stands.
