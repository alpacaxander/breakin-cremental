---
id: 158
title: Mockup of every blue in the game as sky
status: done
kind: explore
parent: 133
---

## Original ask
> 3. The look is sky P (valve).
>
> Give me another mockup to change all the blue in game to this sky color.

## Intent
The booster takes sky `00cdf9`. Show the game with every blue it uses today in that sky instead, so the user can judge the change.

## Done when
- A round in the gallery (`plan/mockups-ball/r/158-1-*.html`, linked from `plan/mockups-ball/index.html` and in its STATUS map) shows the level screen and the upgrade screen with every use of the player's blue (`0098dc`, dim `00396d`; the list is palette.md's "Player and good for the player" row) in sky, beside today's blue to compare.
- It includes the Valve booster (155's P, in sky) beside the splitter brick, and the ball's white.
- Notes say what a sky dim would be, and anything sky makes hard to tell apart (the ball's white, the logo's cyan `0cf1ff`, the booster from the splitter).

## Decided
- The colour is sky `00cdf9` (155).

## Your call
- The dim, and which screens and moments to show.

## Pointers
- `docs/palette.md` (Meanings, the blue row, the logo's cyan), `docs/art.md`.
- `plan/mockups-ball/r/155-3-blue-booster-valve.html` (P in sky), `plan/mockups-ball/index.html`.
- `tests/run.sh shots` for real screenshots of the game today, if useful.

## Feedback
- Round 1: "Do the Sky blue with dim 0069aa. Mark implementation as ready." Question 3 (the logo's cyan) left unanswered. Closed into 159.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m158-1 (`plan/mockups-ball/r/158-1-sky-blue.html`, its pictures in `plan/mockups-ball/r/158-1/`, gallery version `1797640929-bc84`; `plan/mockups-ball/index.html` lists it, with `"158":"needs-input"` in STATUS). All left in the tree, not committed.

- **The pictures are the game's own**, not a drawing: `tests/run.sh shots hub level fx menu` at b7abfcf, taken three times in a scratch worktree with only `Palette.PLAYER` / `PLAYER_DIM` changed: `0098dc`/`00396d` (today), `00cdf9`/`0069aa` and `00cdf9`/`00396d`. Every use of the player's blue goes through those two constants, so the sky set is the whole change. Sixteen shots: the level screen (fresh, level 3 maxed, the Shield, the Return Lane, a splitter's new ball, Explosion, Chain Lightning, Frag, paused, the clear's Summary), the upgrade screen (fresh, mid, maxed, a card, the level dialog) and the menu. Side by side, or one at a time with Flip (F). The booster in them is today's lemon one; 157 has not built the Valve.
- **The Kinds sheet** (drawn, 3×): plain, explosive, shove, the splitter, 155's P Valve whole, after a pass and cooling, the splitter and Valve touching, the ball, the paddle, the dim and the logo's "BUST THE", in three rows: blue today (with 156's sky Valve on the blue dim), sky with dim `0069aa`, sky with dim `00396d`. Lit colours are drawn as the game shows them on screen, measured off the shots.
- **Sky's dim, my call: `0069aa`**, the Endesga step below sky, as `00396d` is two below blue. Keeping `00396d` is the other choice, shown too.
- **What sky makes hard to tell apart:**
  - **The logo's cyan.** On screen lit blue shows `00b1ff`, lit sky `00d2ff` and the logo `0cf1ff`: sky closes most of the gap. On the menu the sky PLAY button sits under "BUST THE" in nearly its colour; palette.md's rule that the logo's cyan never shares a screen with the player's blue no longer holds a real difference there.
  - **The ball's white:** still apart. Lit sky's red channel stays at 0 (the contract needs under 70% of the ball's), and it reads blue-green beside the white ball and its trail.
  - **The booster from the splitter:** with everything sky the splitter is solid lit sky and the Valve is sky marks on the dim. They stay apart by shape (solid against dim body with chevrons), but no longer by hue, which 156's pick (sky marks beside a blue splitter) also gave. On `0069aa` the Valve's chevrons and face have less contrast than on `00396d`, and its cooling look (chevrons at 30% toward lit) almost vanishes.
  - Blue and sky are close in most play shots anyway: the change shows most on large fills (PLAY, NEXT, the Shield, the Procs nodes).

Questions:
1. Sky for every blue, or keep the player's blue and sky for the booster only (156)?
2. If sky: dim `0069aa` or keep `00396d`?
3. If sky: should the logo's cyan move (or the menu's buttons stay apart some other way), since sky sits next to it?
