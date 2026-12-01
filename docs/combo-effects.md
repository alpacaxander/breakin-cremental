# Combo effects

What the combo's effects become next. Each item has a letter id from the mockup ([combo mockups](https://claude.ai/artifact/2jSntwog9Xa9YYq1TU5XVV)); refer to it by that letter and don't reletter when one is done or dropped. Tick the box when an item is built. Built: I, Big ×N, B, C, F, G2 and fixes 1, 2, 3 and 5, each with a note where the build differs. E (arena ignites) was built and then removed. Ideas D (points fly home), G (cash-out, the first version) and H (comet ball) were mocked up and are not part of the plan.

Every number is a first value taken from the mockup, which has only been seen as still frames and short loops. None has been felt in play. The mockup draws at half scale; the values here are doubled to the game's 1280 × 720. Sizes inside the arena are in units on a 16-row level and zoom with the level, as every effect does ([art.md](art.md#effects)); HUD sizes are screen pixels. Every timing and size becomes a named constant at the top of `src/level/fx/fx.gd` or `src/level/hud.gd`, as the effects' numbers are now.

`heat` is the existing one: ((count − 1) ÷ 159)^0.5, 0 at a combo of 1, 0.26 at 12, 0.41 at 28, 0.75 at 90 and 1 from 160 (`COMBO_TOP`). "×N" is the multiplier, 1 + ⌊count ÷ 5⌋. "Fire" is the colour every combo effect takes: gold `ffc825` today, the heat ramp of item I once that is built.

## What exists today

- A ball's break in a combo (count 2 and up) rings and throws gold squares: a ring of 40 to 120 with a line of 2 to 5 (`HOT_RING`, `HOT_WIDTH`), up to 10 squares (`HOT_SPARKS`) thrown 1.6 times as far (`HOT_THROW`). A hit the brick survives has none of it (`_on_brick_hit`, fx.gd:384).
- A multiplier step draws the 72 px special ring at the brick (`SPECIAL_RING`, fx.gd:341), the ring a gold or hourglass brick, a new ball, a lost ball and time running out also draw, and a small flash (`STEP_FLASH`).
- Every break adds `BREAK_SHAKE` (0.07) to the shake, and `_shake` multiplies everything by 1 + `MORE_SHAKE` × heat, so at full heat a stream of breaks shakes twice as hard and soon pins the shake at its top.
- The HUD's big number is the count (84 px, 93 rendered); the "×3" is 36 px to its right, shown above ×1 and pulsing by `STEP_PULSE` (1.5) on a step. At no combo the count is a dim 0. The window bar under it is 160 × 6 px, gold over `8a4836`.
- Coins are paid as the hits come: `Round.coins` already includes the running combo's bonus (`Coins.bonus`: its points × (multiplier − 1)), and `coins_per_brick` is 1.0, so the round's score and coins are the same number.

## A+: fixes to today's effects

- [x] **Fix 1. Gold on hits that hold.** The combo's mark (ring and gold squares) also shows when a ball hits a brick that survives, at 0.6 times the size, line and squares of a break's. With it a combo on tough bricks or Growth-fed HP looks like a combo, not a run of grey chips. In `_on_brick_hit`, for `Cause.BALL` with heat above 0; the squares fly off the face that was hit, as the chips do. The mark lasts 0.35 s (it uses `SPECIAL_TIME`, 0.3, today). *Built:* `Fx._mark`, shared with breaks, lasting `HOT_TIME`. Unlike this item it is not drawn on a placed brick, whose hits don't grow the combo (a Refresh block holds every hit). The mark is in the fire (I), not gold.
- [x] **Fix 2. Doublings.** From a combo of 40, every mark draws one extra ring per doubling: 1 at 40, 2 at 80, 3 at 160, 4 at 320, 5 at 640 (⌊log₂(count ÷ 40)⌋ + 1). Ring i sits 24 out from the mark's ring, has a 2 line and lasts 0.35 + 0.06 × i s. This keeps the combo growing visibly past `COMBO_TOP`, where heat stops, and level 3's best rounds pass 300. The rings share the 48 shapes of `SHAPES`; a level 3 burst at ×640 asks for six a hit, so the list fills, and the oldest marks must be the ones dropped. *Built:* `Fx.doublings(count)`; `_shape` already drops the oldest when a list is full, and the fx case checks it at ×640.
- [x] **Fix 3. Step flare.** A multiplier step no longer draws the special ring. It draws a plus sign of fire from the brick: arms from 16 to 300 long (the vertical arm 0.6 of that), the line from 6 thinning to 2, and a square at the centre from 24 down to nothing, over 0.35 s. The special ring then means only special things. It replaces the `_ring` at fx.gd:341; the flash stays. *Built:* `Fx._flare`, three filled shapes from the shapes list, so it eases and fades as every shape does (a square ease out, brightness then alpha) rather than the mockup's cubic ease and straight fade. It stays lit under reduce flashing, as shockwaves do; the flash still drops.
- [x] **Fix 5. Calm shake.** A break's shake no longer grows with heat, and breaks alone can't push the shake past 0.3: a break adds `BREAK_SHAKE` only while the strength is under 0.3, and no more than up to 0.3. Blasts, Zaps, a lost ball and the milestone (F) still add as now, heat included. In code, `_on_brick_broken` stops going through `_shake` and adds to `_strength` itself, with a new `BREAK_SHAKE_TOP := 0.3`. art.md's "the shake is twice as strong" becomes "a blast's or a Zap's shake". *Built* as written.
- [x] **Big ×N.** The HUD swaps its two numbers: the multiplier is the big number (84 px) and the count the small one (36 px) to its right. ×N is what the player is chasing, and it changes every fifth hit, so it reads where the count was a blur. At no combo the big number is a dim "×1" and the count is hidden. art.md's Combo line and its HUD sizes change with it. *Built* as written: `LevelHud._times` (the ×N, `ComboNumber`) and `_count` (`Number`), 10 px apart (`COUNT_GAP`); the count stays visible at ×1 from a combo of 1. The layout is in one place: `_process` sets both numbers' text, position and scale in one block, so G2 can take them over there.

## B: counter punch

- [x] The HUD's numbers react to every hit, and the label names how hot it is. HUD only. *Built* with the "with Big ×N" values (`LevelHud.KICK` 1.3, `SLAM` 1.7), every number a constant at the top of hud.gd. Where it differs: the kick does not grow with heat (the Big ×N line fixes it at 1.3); the slam eases out as a cube, as the mockup does, so it holds big and drops at the end; the count is pushed right as the ×N slams, so it stays 10 px clear, but for that 0.25 s the ×N covers the label and the bar (1.7 of an 84 px number is taller than the room between them); the tremble is on the count, as written here, where the mockup trembles the big number; the blink is timed by the window's own time left, so a paused round holds it; under reduce flashing the tremble is halved, as the shake is, and the bar does not blink. Under a combo of 5 the label reads COMBO alone.
  - **Kick.** On every hit the count swells to 1 + 0.25 × (0.6 + heat) of its size and settles at 7 a second. With Big ×N the small count kicks only to 1.3 and the big ×N takes the step's slam.
  - **Tremble.** Above heat 0.45 the count shakes by up to (heat − 0.45) × 8 px, 4.4 at full heat.
  - **Slam.** A multiplier step swells the ×N to 2.3 times its size (1.7 for the big ×N), settling at 4 a second. It replaces `STEP_PULSE`'s 1.5.
  - **Tier.** The label reads "COMBO · HOT", the tier word lit in fire: WARM from 5, HOT from 25, BLAZING from 60, MELTDOWN from 120. The four words are new copy.
  - **Running out.** The window bar blinks (off for half of every 0.16 s) once less than 30% of the window is left.

## C: chain line

- [x] A line of fire joins the combo's hits in order, so the path that built it shows. Every hit adds a point at the brick; each link fades out over 1.2 s after its hit. The line is 2 + 4 × heat wide, square-capped with mitred joins, at up to 85% alpha (as built: its full unlit colour, see below), with an 8 unit square on each joint. It is drawn over the bricks and under the squares, and ends with the combo. A Booster or a Wall Segment that feeds the combo shows as a tight knot. *Built:* `Fx._link` keeps the points (the newest 64, `CHAIN_POINTS`) and `_draw_chain` draws them on a layer of its own at z 12, between the bricks (10) and the squares (15). The points are a ball's hits only: a blast's or a Zap's bricks add none (they are a burst round the ball's hit that set them off, which is on the line), and a hit a placed brick holds adds none, as it grows no combo. The line is `draw_line` segments, which have no caps or joins; the 8 unit joint squares, wider than the line at every heat, stand in for the square caps and mitres. A link takes the fade of its newer end, as in the mockup, and is unlit and see-through (a strength under 1, see art.md "Fading"). Where it differs from the numbers above: a new link shows its full unlit colour, not 85%, and on screen it fades in a straight line to nothing at 1.2 s (0.83 at 0.2 s, 0.5 at 0.6 s, 0.17 at 1.0 s), as the mockup's does. The game blends in linear light, so an alpha a shows about √a of the way to the colour; a link is drawn at alpha (1 − age ÷ 1.2)², `Fx.chain_alpha` with `Fx.SCREEN_GAMMA` 2. The first build drew 85% fading straight in alpha, which hung on screen (still 0.41 at 1 s). Everything is in units, so the line and its squares zoom.

## E: arena ignites

- [ ] The arena warmed as the combo climbed: the walls mixed from slate toward the combo's dim `8a4836` and throbbed with a lit copy in its fire on every hit, and the backdrop square under each ball hit in a combo filled with `8a4836` at 70% and faded over 0.5 s. *Removed:* it was built, then taken out on 2026-11-30 by the owner's decision. The walls are always the arena's own slate and no backdrop square lights up.

## F: milestone stamp

- [x] At a combo of 10, 25, 50, 100, 150 and every 100 after 150, the arena marks the moment. A handful a round at most. *Built:* `Fx._mark_milestone`, in the `_process` after `combo_changed` brings a milestone (`Fx.milestone`). It goes off only when the count rises by one, as play always does, so a test or a shot that sets the count by hand stamps nothing. The stamp is a `Pop` drawn first on the light pools' layer (z 5, under the bricks and the pools), centred on the field (the grid and the paddle lane), in screen pixels like every text, so it does not zoom; it is unlit (a strength under 1, see art.md "Fading"), and the digits' baseline sits 140 px under the middle and "COMBO"'s 116 px over it, which centres the pair. The flash is a filled `Shape` the size of the field at a strength of 0.12 on the squares' layer (z 15), over the bricks; the shockwave is a `Shape` too, so both go through `SHAPES`. No new layer. Where the stamp differs from the numbers below: it lands at full strength, not 30%, and recedes as the mockup's does. On screen it shows its unlit colour in full through the 0.08 s freeze, then √(1 − u) ÷ (1 + 2.25u) of it, u the share of the rest of its 1 s gone: 0.91 at 0.12 s, 0.56 at 0.32 s, 0.36 at 0.52 s, 0.21 at 0.72 s, 0.07 at 0.92 s (`Fx.stamp_alpha`, `STAMP_EASE`). It is drawn at the square of that, since an alpha a shows about √a in the game's linear-light blending; the first build's 30% fading straight in alpha showed 0.6 on landing and hung at 0.39 half a second on. The mockup froze the stamp's age with the game; the game's freeze doesn't, so the hold through the freeze is part of the curve, and the shrink keeps its own 0.12 s from the hit.
  - A freeze of 0.08 s (through `_freeze`, so `FREEZE_GAP` still applies), the bloom kicked to the top, and the shake raised to at least 0.7.
  - The count stamped behind the bricks in the middle of the arena: 360 px digits with "COMBO" over them (32 px Silkscreen, 8 px spacing), in the text colour of fire, at 30% alpha fading out over 1 s, shrinking from 1.5 times to its size over the first 0.12 s.
  - The inside of the arena flashes fire at 12% alpha for 0.25 s. Reduce flashing drops this and the bloom kick, as it does every flash.
  - A square shockwave of fire from the ball, 2 wide, from 16 to 2200 over 0.75 s, so it crosses the whole arena.

## G2: cash-out, multiplied

- [x] A combo's coins are shown arriving when it ends, not as it runs. Display only: the rules, the tally, `Round.coins`, the Summary and the score are unchanged, and the footer's score counts each hit as it does now.
  - **While a combo runs.** The coin counter leaves out the running combo: the HUD shows `Round.coins` less the running combo's pay (its points × its multiplier × `coins_per_brick`) and less any combo still flying in. The coin pop-ups over bricks hit in a combo go, and since nearly every hit is in one, they all but go. The hourglass's "+15s" stays.
  - **Grow, 0 to 0.3 s.** When the combo ends, the count and the ×N swell (the big number to 1.3 times, the small one to 2.6, so they end up much the same size) and tremble by up to 3 px.
  - **Smash, 0.3 to 0.45 s.** They rush together, easing in (cube of the time), to the point midway between them. As they meet: the bloom to at least 0.7, the shake to at least 0.3, a ring of fire 220 px with a 4 px line growing from 40 over 0.3 s, and 20 squares bursting out, in the HUD.
  - **The number, 0.45 to 0.85 s.** One number takes their place, the combo's coins: its points × its multiplier, which is count × ×N for plain bricks but counts a gold brick at 20 and a placed brick at 0, so it is the real sum. It is drawn at the HUD number size (68 px, 75 rendered) slammed in at 2.2 times and settling to 1.5, trembling by up to 6 px and steadying.
  - **Fly, 0.85 to 1.45 s.** It flies to the coin number in an arc 36 px high, shrinking to 1 times and cooling to gold as it goes. On landing the coin number takes it, swells, and 14 gold squares burst there.
  - **No sum shown.** No "+", no "=", no preview of the total beside the counter: the smash is where the number appears.
  - **The next combo.** A combo that starts while the number is on screen is drawn at 12% alpha, counter and bar, and comes back to full as the number flies to the coins. (As built it shows 21% of its unlit colour; see "The faint combo" below.)
  - **The HUD needs effects of its own.** The ring and squares of the smash and the landing are outside the arena, and fx.gd clips everything to the inside of the walls. They need a layer over the HUD, unclipped and not shaken.
  - *Built* in `LevelHud` (hud.gd), with its timings and sizes as the constants `CASH_*`, `GROW_*`, `SMASH_*`, `NUMBER_*`, `FLY_ARC`, `LAND_SQUARES` and `FAINT`. The counter shows `Round.coins − LevelHud.held()`: the running combo's pay (`LevelHud.pay`, its worth × its multiplier through `Coins.pay`, floored as `Round.coins` is) plus the coins of the one cashing out. The rules gained nothing. First choices where this item left a question:
    - **Where the effects draw.** The smash's ring and squares and the landing's squares are on the HUD's own layer (`_effects`, over everything in it, unclipped and not shaken). Only the bloom and the shake go to Fx: the HUD emits `smashed(bloom, shake)`, which level.gd connects to `Fx.kick`.
    - **The round's end.** The Summary doesn't wait. A cash-out under way is dropped and the counter shows `Round.coins` whole (see "The round's end" below).
    - **A combo that ends mid-cash-out.** The earlier one lands at once and the new one's cash-out starts. The counter never shows more than `Round.coins`, and shows it exactly when no combo runs or flies.
    - **A small combo.** One that never reached ×2 (`CASH_FROM`) lands at once, with no cash-out.
    - **No Combo upgrade.** Nothing changes: the counter shows `Round.coins` and the pop-ups show as before.
    - **Reduce flashing.** It drops the bloom kick and halves the shake and the trembles (`TREMBLE_CALM`). The motion stays.
    - **Pop-ups.** Coin pop-ups show only while no combo runs (`Fx._on_brick_broken`). The "+15s" shows as before. No hint mentions pop-ups or the counter.
  - Where the build differs:
    - **The flight dips.** It sags 36 px toward the arena rather than rising, because arced up at 1.5 times the number's top leaves the frame.
    - **The ring is square,** as every shape is.
    - **The faint combo.** Only the ×N, the count and the window bar go faint; the label and the tier word stay. The faint parts also drop to their unlit colour, so the ×N doesn't glow through the number, and show 21% of the way to it on screen (`FAINT`, the mockup's ghost), not 12% alpha: the game blends in linear light, where 12% alpha showed 0.38. They are drawn at an alpha of 0.21² (`Fx.SCREEN_GAMMA`), and as the number flies the shown share rises with the flight's ease from 0.21 to 1 while the colour climbs back from unlit to lit, with no jump where it crosses (about 0.63 of full brightness 0.1 s into the flight; the mockup's 0.65).
    - **The landing swell.** On landing the counter swells by the usual `UiTheme.pulse` (1.15), not the mockup's 1.35.
    - **Under pause.** The cash-out plays on, and Fx's kick waits until the round resumes (a `ponytail:` in `_cash_out`).
    - **Shots.** The `hud` shot list shows each phase at a low heat and at the top, and the number with the CRT.

## I: red hot

- [x] Everything the combo draws slides from gold to red as heat climbs. The ramp runs through four Endesga 64 colours, blended between them:

  | Heat | Combo | Colour |
  |---|---|---|
  | 0 | 1 | `ffc825` gold |
  | ⅓ | about 19 | `ffa214` amber |
  | ⅔ | about 72 | `ed7614` orange |
  | 1 | 160 and up | `ea323c` red |

  - **What takes it (fire):** the combo's mark and its doublings (fix 1, 2), the step flare (fix 3), the window bar, the tier word (B), the chain line (C), the stamp's flash and shockwave (F) and the smash's ring and squares (G2).
  - **Numbers stop at orange.** The count, the ×N, the stamp and G2's number follow the ramp only up to heat ⅔ (`ed7614`). Red is about 4.7:1 against the background, under the 7:1 text needs; orange is about 6.8:1.
  - **What stays gold:** the coin counter, coin pop-ups and the landing on the coins. Coins are gold, and G2's number cools back to gold as it flies in, so the colour says where it went.
  - **Palette.** palette.md gives one hue per meaning, so this needs rows of its own: a "Combo heat" meaning holding the four stops, with gold shared with coins at its cool end. `ed7614` and `ea323c` aren't used in the game yet, but they sit close to abilities `ff5000` and danger `ff0040`. A hot combo next to a blast or the lost-ball flash must still tell them apart: check it in the shots, with CRT on and off. If the blends muddy, the ramp can snap to the four stops instead. Every lit stop goes through `Palette.lit`, as gold does now.
  - *Built:* `Palette.HEAT` (the four stops) and `Palette.fire(heat, top := 1.0)`, blended in sRGB; `Palette.fire_text(heat)` is `fire` held at `HEAT_TEXT` (⅔). The HUD takes `Fx.heat_of(count)`, and the window bar is `UiBar.colour` over the dim of `&"coins"`. In the shots (`hot_vs_orange_red`, CRT on and off) the red marks and a blast's orange shockwave tell apart, but the count and ×N at orange sit close to the ability readout's orange, and the red window bar close to the low timer's red bar. Lit, amber already reads orange, so on screen the ramp shows as gold, orange, red. Not snapped to the stops.

## How they work together

- **I colours the rest.** Every "fire" above is gold until I is built; build I last, or build "fire" as one function from the start.
- **G2 and Big ×N.** With Big ×N, the big number that grows by 1.3 is the ×N and the small one is the count; without it the other way round.
- **B and Big ×N.** The slam belongs to whichever number shows the ×N.
- **Fix 5 and F.** The milestone's 0.7 shake is outside the cap on breaks.
- **The round's end.** A combo running when the round ends is cut off by the Summary. For now the Summary doesn't wait: the round's end drops a cash-out under way, and the coin counter shows `Round.coins` whole. Whether the Summary should wait the 1.45 s for it is still open.
- **Sound.** None of these has a cue yet ([audio.md](audio.md)). The smash, the landing and the milestone want one.
