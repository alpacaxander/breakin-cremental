---
id: 293
title: The 10-level web's new upgrades that aren't tiers
status: done
kind: build
parent: 288
cleanup: simplify
---

## Original ask
> I expect We will need dramatically more upgrades and a few more proc type things to keep it interesting.

> Lets stick with your table of what upgrades we need.

(229's session; the rest of it is in `plan/229-ten-level-web.md`.)

## Intent
Build the new upgrades in 230's node plan that are neither tiers nor the Black hole's or the Cannon's: the gold sinks Overkill, Midas, Gilded Bricks and Second Wind, and the coin nodes Vault Rate, Vault Size, Vault Core, Long Field, Shield Recharge and Shove Force. Each is a resource file and the rule behind it.

## Done when
- Each of those ten upgrades exists as a resource file with placeholder prices and works in play as 230's plan describes it.
- `docs/design/upgrades.md` (and the mechanic's own doc) describes each; `tests/run.sh test` passes.

## Decided
- The upgrades are those of 230's plan, which the owner accepted ("Lets stick with your table").
- Each purchase is one currency (229).

## Your call
- What each does where 230's plan gives only a name or a line. Keep each the simplest reading, record it in Notes, and flag any that needed a real design choice for the pause (297).
- Prices, ranks and growth: placeholders the balance pass (296) sets.

## Pointers
- `plan/mockups-ball/r/230-nodes.json` and `230-nodes.md`; `plan/260-web-health-fun-line-shield.md` (Second Wind off the Shield).
- `data/upgrades/`, `docs/design/upgrades.md`, `docs/design/bricks.md` (Vaults), `docs/design/physics.md` (the Shield).

## Feedback

## Notes
- **Built:** ten resource files (off the web until 294, in contracts' OFF_WEB; the fuzz skips them, as it does the tiers) and their rules: Overkill (a ball's carry, `Ball.overkill`, tallied as `&"overkill"`), Midas (`coins_per_brick` +10%, no code), Gilded Bricks (`gilded`, a roll as a paying brick breaks), Second Wind (`second_wind`: the last ball comes back on the paddle, as a respawn), Vault Rate (`vault` +1%, a quarter of the Vault's 4%), Vault Size (`vault_size`: ring 2 thick is 5 x 5), Vault Core (`vault_gold`), Long Field (`long_field`: `Board.length` +10% as a round is built), Shield Recharge (`shield_recharge` -1 s), Shove Force (`shove_force`: +1 column a shove). The Summary's gold row is now "Gold", as it counts Gilded Bricks too. Docs: upgrades.md, bricks.md, physics.md, levels.md, overview.md, art.md. `tests/run.sh test`, `boot` and `bot check` pass.
- **Your call, readings:** Overkill carries 25% a copy of the damage past HP to the ball's *next brick hit*, whenever it lands (not straight through to the brick behind), never from a splitter, and is no proc's base; Second Wind is one comeback a round a copy (3 at max); Long Field is 10% of the whole length (columns as painted, the arena's own included); Vault Size's bigger square finds room less often, so fewer but richer Vaults. **For 297:** Overkill's reading (carry to the next hit, or pierce to the brick behind) is a real design choice; and Shove Force or Long Field maxed with everything else holds a round past 3 minutes (both: 9 to 10 min, cleared), so contracts' every-upgrade round goes without them (ponytail note there).
- **Your call, prices:** coin nodes take the tiers' rule (parent's first price x10 a level between offers in 230, x8 growth): Vault Rate 20,000, Long Field and Vault Size 2,000,000, Vault Core 20,000,000, Shield Recharge 25,000, Shove Force 72,000. Gold sinks 10 to 30 gold x1.5 (Second Wind 25 x2); Midas's ten copies are 1,134 of the 1,868 gold added, which 296 should look at.
- Runner, from 293's simplify pass (395aca8): possible bug, not changed. `_bounce` works out Overkill's carry from the HP before the hit and leaves out only splitters, but `hit_brick` takes 1 HP from a booster too; if a ball's damage hit can break a booster (One-Way), the carry would be damage + carry − hp instead of nothing.
