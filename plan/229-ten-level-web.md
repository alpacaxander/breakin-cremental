---
id: 229
title: The upgrade web for 10 levels (mockups)
status: ready
kind: group
---

## Original ask
> I am trying to build this game out to 10 levels and I need to pace the upgrades for this. I expect We will need dramatically more upgrades and a few more proc type things to keep it interesting. I have 2 new mockups running one for a new proc mechanic and one in the same vein as the splitter brick. Dont investigate these new mechanics but just keep them in mind for theoretical pacing. For more upgrades during progression I want to create new upgrades which are more powerful versions of stat upgrades. So we have a +1 damage upgrade with many ranks but later we can have a +5 damage and later a +20 damage each with their own upgrade nodes and ranks.

> Lets stick with your table of what upgrades we need.

> I want each level to have at least one 'fun upgrade' per level. What I consider a fun upgrade is an upgrade which clearly and visually contributes to the progress in a round in a new way.

> Payload is a 'fun upgrade', the others are not.

> Sounds like we have enough fun upgrades to fill out the levels but we need to redistribute them.

> Paddle size, paddle speed can also have teirs.

> The key sinks I think we can rework to instead of unlocking procs, they onlock scaling type upgrades including arena size and density.

> I want the upgrade tree to be 4 branches off of the root node. One branch would be damage related, proc related, health related, and arena related.

> My idea is to have keys spread out throught each branch which roughly block off branches.

> For damage branch, These teirs are good.
> Procs should be some of the proces I consider instrumental to progression:
> - Splitter
> - Zap
> - Explosive
> Health can be shove and paddle 2. There is no ball cap.
> Arena should be arena density and size.
> I like that this is only 9 keys.

> 1. Each purchase is one currency. Rank 1 can cost a key and rank 2+ can cost coins.
> 2. Yes, you should not need to get damage as soon as possible.
> 3. Low choice late is fine. At that stage of the game you are completing the tree, choice isn't as big a part of it.

> Now set up some mockups of what the tree will look like. Make sure to include phase 1, 2, 3 of each level.

## Intent
Mock up the upgrade web as it would be for a 10-level game, so the user can see its shape: four branches off the root, about 100 nodes, 9 key nodes spread through the branches, and what the player owns and has on offer at phase 1, 2 and 3 of every level. 230 writes the node plan the mockups share; 231 to 233 each draw it as one layout.

## Decided
- **10 levels**, each with phases 1, 2 and 3 (docs/design.md, "Progression"). The pacing the user accepted:

  | Level | Rounds P1 / P2 / P3 | Copies a round | Copies in the level |
  |---|---|---|---|
  | 1 | 15 / 7 / 6 | 2 | ~55 |
  | 2 | 12 / 6 / 5 | 2.4 | ~53 |
  | 3 | 9 / 4 / 4 | 2.9 | ~49 |
  | 4 | 7 / 3 / 3 | 3.5 | ~45 |
  | 5 | 5 / 3 / 2 | 4 | ~41 |
  | 6 | 4 / 2 / 2 | 5 | ~38 |
  | 7 | 3 / 2 / 1 | 6 | ~36 |
  | 8 | 2–3 / 1 / 1 | 7 | ~33 |
  | 9 | 2 / 1 / 1 | 8.5 | ~34 |
  | 10 | 1–2 / 1 / 1 | 10 | ~35 |

  About 100 nodes in all (52 today). Each level has 3 to 4 long ladders priced in its band plus 6 to 10 buys of one copy.
- **Four branches off the root node:** Damage, Procs, Health, Arena.
- **9 key nodes**, one per key the player can spend before the last boss (levels 1 to 9's clears), spread through the branches and roughly blocking off what lies behind them:
  - Damage: Damage II and Damage III (the next tiers).
  - Procs: Splitter, Zap (read as Chain Lightning *(assumed)*), Explosive (Explosion).
  - Health: Shove, Paddle II.
  - Arena: Arena Size, Brick Density.
- **Each purchase is one currency.** Rank 1 can cost a key and rank 2 and up coins.
- **Stat tiers:** more powerful versions of a stat upgrade, each its own node with its own ranks (the user's example: +1, then +5, then +20 Damage). Damage, Damage % and Boss Damage tier (the planning session put them about Damage at levels 4, 6, 9; Damage % at 5, 8; Boss Damage at 4, 7, 10), and so do Paddle Size and Paddle Speed.
- **The player need not get Damage as soon as possible:** Damage I lasts long enough that Damage II is a strong pick, not a toll.
- **Low choice late is fine:** late on, the player is completing the tree.
- **At least one fun upgrade a level.** A fun upgrade "clearly and visually contributes to the progress in a round in a new way". Today's fun upgrades, to be redistributed across the 10 levels: Multiball, Combo, Shove, Vault, Chain Lightning, Splitter, Splitter Split, Shield, Booster, One-Way, Burn, Explosion, Cluster, Payload, Frag. Guide, Guide Bounces and Arena Size are not.
- **Two new mechanics** have mockups of their own (a new proc, and a brick in the vein of the splitter). Keep them in the plan only as placeholders for pacing; don't design them.
- **No ball cap** node.
- Frag and Burn are coin unlocks, placed on their level by price.

## Pointers
- `docs/design.md` "Progression"; `docs/design/upgrades.md` (rules, categories, "Mechanics by level", "The list"): today's 52 upgrades.
- `data/upgrades/` (one file per upgrade) and `src/hub/web.tscn` (today's web).
- `src/debug/phases.json`: what today's bot buys, phase by phase, on levels 1 to 3.
- `plan/mockups-ball/r/141-1-pacing-web.html`: the last web layout mockups (141's C was picked).
- `docs/art.md` "Upgrade screen" and `docs/palette.md`: how the web looks and its colours.

## Feedback
- Approved: "Ready and set up a /runner loop"

## Notes
