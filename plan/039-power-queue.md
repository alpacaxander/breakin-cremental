---
id: 039
title: "Power bricks drop powers into a queue"
status: done
kind: build
parent: 027
blocked_by: [038, 053]
---

## Original ask
> The valve could be a part of a reworked snowballs system of power ups. Snowballs in this rework would be for specific types of powers. So hitting an zap brick will drop a zap power up that is put into a queue for use on click.

> 14.
> - Power brick goes away.
> - Queue is in order, not chosen.
> - Unlimited Queue
> - No, does not keep you alive.
> - Yes, has to be caught or it is lost.
> - Yes, one click for powers, valve is considered a power.
> - Remove power efficiency.
> - Not sure. Figure out defaults for keys and I can iterate later.

## Intent
The Power Brick goes. Each power has its own special brick (a Zap Brick and a Blast Brick here; the Valve, Volley and Multiply follow) that drops that power when it breaks. The drop must be caught by the paddle or it's lost. Caught powers line up in an unlimited queue in the order caught, and one click fires the next; the player can't choose. The queue doesn't keep the round alive. Power Efficiency is removed. Zap and Blast become level 2's key options at 1 key each.

## Done when
- No Power Brick remains; Zap and Blast each have a brick that drops their power.
- Uncaught drops are lost; caught ones queue in order without limit, and a click or Space fires the next one.
- The queue shows as a set of icons behind the paddle, with a hint to use it when powers are first introduced; the ability wheel selection is gone.
- A queued power does not keep the round alive. Power Efficiency is gone.
- Zap and Blast are level 2's key options at 1 key each.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Zap and Blast at level 2 for 1 key each (the user swapped levels 2 and 3).
- The queue is a set of icons behind the paddle, with a hint to use it when powers are first introduced (the user). If ticket 047's mockup has been decided by then, follow it.

## Your call
- How Catch shares the click with the queue (redesign.md "Open questions").
- How Zap and Blast unlock their bricks (unlock copies add to the count, say).
- What the old Power Brick upgrade and its web nodes become.

## Pointers
- `src/kinds/power.gd`, `src/kinds/ability_kind.gd`, `src/kinds/zap.gd`, `src/kinds/blast.gd`, `src/sim/drop.gd`
- `data/upgrades/power_brick.tres`, `data/upgrades/power_efficiency.tres`, `data/upgrades/catch.tres`, `data/upgrades/zap.tres`, `data/upgrades/blast.tres`
- `src/level/hud.gd`, `src/hub/web.tscn`
- `docs/design/redesign.md` — "Powers", "Key options"

## Feedback

## Notes
- The Power Brick kind and Power Efficiency are gone. `zap_brick` and `blast_brick` (`src/kinds/power.gd`) drop their power, and a caught drop joins `Round.queue`. A click or Space fires the queue's first power as a new charged ball (`AbilityKind.use`, so the Valve can override it). The HUD readout, the wheel and Q / E selection are gone, and the queue draws as glyphs in the strip behind the paddle, riding with it. O7 now names the next power and sits by the queue.
- Your calls: Catch goes first, so a click sends the held or caught balls on the face and fires a power only when nothing is there. The Zap and Blast upgrades raise `zap_brick_count` / `blast_brick_count`, one brick per copy. Power Brick keeps its 4 nodes as `power_bricks`: one more brick of each power you own. Power Efficiency's 2 leaf nodes are removed and refunded through `Progress.GONE`.
- Beyond the ticket: the key contract needs two options per level, so the Valve and the Black Hole now cost 2 keys, and the phase table swaps them to match. A falling drop no longer keeps the round alive either. All of this is recorded in redesign.md as (039).
- `test`, `boot` and `bot check` pass, and I checked the queue in `shots level hints_arena`. The fuzz_physics hunt now hits a ticket 038 case: a falling Cannon can set up over a ball, which is then let out through it. The test accepts this, and src is unchanged.
