---
id: 080
title: Cut the powers, the drops and the queue
status: done
kind: build
parent: 078
blocked_by: [079]
---

## Original ask
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

## Intent
The 072 list drops the powers: their bricks, the drops the paddle catches, the queue and the click that fires it, and every upgrade that belongs to them. The click still launches the ball. Today's blast and Zap rules stay if a later proc can use them *(assumed: Explosion and Chain Lightning build on them)*.

## Done when
- No power brick, drop, queue or power upgrade is left in the game, the HUD, the hints, the cues, the Admin panel, the bot or the tests.
- The web holds no node for them and stays connected.
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- Whether `Round.blast` and `Round.zap` stay as they are or are trimmed now.

## Pointers
- `src/kinds/` (`power.gd`, `ability_kind.gd`, `zap.gd`, `blast.gd`, `valve.gd`, `valve_wall.gd`, `volley.gd`, `multiply.gd`), `data/kinds/`, `data/upgrades/`.
- `src/sim/round.gd` ("POWERS"), `src/sim/drop.gd`.
- `src/level/hud.gd`, `src/level/arena.gd`, `src/level/level.gd`, `src/autoload/hints.gd`, `src/autoload/sfx.gd`.
- `src/hub/web.tscn`, `src/debug/admin.gd`, `src/debug/phases.gd`, `tests/balance.gd`.

## Feedback

## Notes
- Cut: power bricks, drops, the queue, charges, Zap, Volley, Multiply, the Valve (its wall and VALVES rules), Shockwave, their 13 upgrades (refunded at old prices through `Progress.GONE`), 23 web nodes (69 left, relinked: Booster2 and PaddleSize4 to SpareBall, ToughBrick to Splitter3, Pierce to PaddleSize4, Pierce3 to Pierce2), 4 cues, the O6/O7 hints with `hints_arena` (case and shots), the Admin's Max powers, and the bot's drop chasing and `charges`.
- Your call: `Round.blast` stays for Explosion (085), trimmed of Shockwave and marked `ponytail:` since nothing calls it in play; `Round.zap` is cut, since Chain Lightning's jumping arc is another rule. The Black Hole is now the only key option (2 keys), so level 1's key buys nothing until Chain Lightning; contracts checks at most one key option per level.
- Docs: architecture.md, devtools.md and CLAUDE.md fixed to the code. Shots run clean for level, hub, play_hub_menu, hints_hub, fx and items; not seen in motion.
- Broken, not fixed: clips `_kit.gd` (so likely every clip), `ability_pick`, `mechanic`, `shockwave`, `valve`, `web_buy`, `tb_b1d_l2`, and the render `tb_ecc`.
