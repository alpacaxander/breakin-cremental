---
id: 060
title: Mockup of fewer colours, with blue for the player
status: ready
kind: explore
parent: 046
---

## Original ask
> 5. Too many colors on screen. We should review the usage of colors that appear on screen. Give me a chart.

> Violet being for the boss / keys is good. Also make sure keys match the boss colors.
> Gold I think we can scrap all together for the time being. It is just too much clutter to be worth it.
> Lemon / power bricks should move to blue. Blue should be the official indicator for 'possitive effect for player'. While we are at it, lets explore removing cyan and switching it to blue so blue is 'player'
> We need symbols or something to distinguish different 'blue' things. Move green to blue.
> Amber, orange, red are good.
> Danger red is good.

(Claude's chart measured a late level 3 field: magenta 49% of lit pixels, gold 19%, violet 16%, lemon 9%, blue 4%, cyan 2%, green 1%. Gold and lemon read alike on bricks.)

## Intent
The field shows too many hues. The palette collapses so each hue has one job: violet is the boss and keys; gold goes; blue means "a positive effect for the player", taking in the power bricks (lemon) and the knockback brick (green), and, to explore, the player's own things (cyan) too. The blue things are told apart by symbols. The combo's amber-orange-red and danger red stay. The mockup shows the new palette on the play screen and wherever else the change shows, so the user can judge it.

## Done when
- A round in the mockups artifact shows a late-game field (every special brick kind, the boss, the paddle, ball, combo and queue) in the new palette, beside today's for comparison.
- It shows two variants at least: the player stays cyan, and the player becomes blue.
- Each blue thing has a symbol that tells it apart from the others at its size in the arena.
- It shows the upgrade web's categories in the new palette (Arena was cyan, Powers lemon).
- A chart lists each hue, its one meaning, and every thing drawn in it.
- Notes list what moved, the open questions, and what in `docs/palette.md` would change.

## Decided
- Violet: the boss and keys. Keys match the boss's colour.
- Gold is scrapped for now, gold bricks with it.
- Power bricks move from lemon to blue. Knockback moves from green to blue.
- Blue is the colour for "positive effect for the player". Explore removing cyan so blue is the player's colour too.
- The blue things need symbols to tell them apart.
- Amber, orange and red (the combo's heat) stay. Danger red stays.

## Your call
- What colour coins take once gold is gone, and where the heat ramp starts (it began at gold). Show options if it's open. *(The user didn't say.)*
- Whether lemon survives anywhere (drops, the queue, fired powers), or goes with the power bricks. Show options if it's open.
- How the upgrade web keeps its three categories apart if Arena and Powers both go blue.
- The symbols' design, drawn from squares, on the 16-unit icon grid the web glyphs use.
- Plain bricks stay magenta unless there's a reason to change them; say so if there is.

## Pointers
- `docs/palette.md`: every colour and its meaning today.
- `src/ui/palette.gd`: the same in code.
- `docs/art.md`: "Rules", "Level screen", "Upgrade screen".
- `src/kinds/`: each special brick kind and its `colour`.
- `plan/mockups/r/047-4-play-screen-pause.html`, `plan/mockups/r/049-6-upgrade-web-back.html`: the settled play and upgrade screens to draw on.
- `tests/out/shots/level/play_boss.png`, `tests/out/shots/level/play_maxed_3.png`: today's late fields.

## Feedback

## Notes
