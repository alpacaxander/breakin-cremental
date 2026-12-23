---
id: 133
title: Incremental pacing: new phase goals, paddle HP, a bot that charts, and upgrades moved to fit
status: done
kind: group
---

## Original ask
> I am making changes to the balance goals & design.
>
> Thinking about the level design in phases is good but with the shift to more of an incremental roguelite the phases should be more:
> Phase 1 is about rounds ending quickly because the bricks are scaled to be difficult and each round getting further and further because of upgrades.
> Phase 2 is about having enough upgrades to get far enough to encounter the boss but not beat it and continually getting upgrades to be able to beat the boss.
> Phase 3 is about being able to defeat the boss and when level N+1 is unlocked you can come back to this level N to easily clear it for more money if Phase 1 of level N+1 is too dificult. This would make phase 3 have moderate overlap with phase 1 of the next level.
>
> Each phase should be roughly 10-20 rounds for level 1 and gradually go down by per level to pace to level 10 being 1-2 rounds per phase and level out from there. The entire fantasy of the game is number go up where the player gets more and more powerful and more and more money and more and more upgrades since they can afford it with more and more money. This is just a balance goal, not a hard requirement and later levels do not exist yet so this is guidence. I may describe when I expect players to get certain mechanics but it is typically only set through cost and not hard requirements on level. Keys are an exception as a way to give the player choices at certain times.
>
> Level 1 is mostly about getting basic stat upgrades to feel more powerful. Most basic stats should have an upgrade in this level. The level should start with the ball doing relatively low damage to bricks and end with 1 shotting early bricks and two shotting later bricks.
> Some later upgrades in this level are plus a percent damage against bosses (25%) and hitting a boss slows it down by a small amount (slow the entire field by ~0.1s for the current wave / cycle). These upgrades are expensive late phase 2 upgrades meant to unlock beating the boss by doing enough damage in round to get enough money to clear the level.
>
> Level 2 is about getting some more fun mechanics like combo & multiball & basic brick split. They start having choices with what to do with rare resources by choosing between zap & splitter with the key they got from beating level 1. Past zap they get more upgrades to make zap more effective and past splitter they get more ways to make splitter more effective.
> The basic upgrade later ranks from level 1 are expensive enough that you need to be doing decent in this level to get enough coins to get more stat upgrades. (upgrades only gradually encrease in price).
> They also can afford larger arena size in this level.
>
> Level 3 is about getting ways to exponentially grow their power. They get an upgrade to start spawning the third resource rarely. This third resource is what onlocks scaling on more special mechanics that multiply power like splitter, zap, explosion, etc. This would be spliter split, zap number of jumps, explosion size etc.
> It is also where we move toward different kinds of scaling basic stats like conditional damage, crits, and conditional ball speed.
>
> Balance bot should also be completely reworked to remove skill and just asume the player is average at catching balls and almost never drops a ball when there is only one ball. The balance bot should be about making charts of capabilities, expected outcomes based on performance with different upgrade paths & strategies. Identify weakpoints where it is too long or two quick to go through a phase. Identify where there are gaps between upgrade costs where players are not regularly getting upgrades.

Answers to the planning chat's notes (round 1):
> 1.
>   a. The paddle should be able to go to 0. This way a round ends early when you cant break the bricks fast enough because then you won't be able to catch the ball. For the bot this means you can drop the ball more likely as the paddle gets smaller.
>   b. There should also be upgrades for max hp (paddle size) and paddle regen.
>   c. I am not sure exactly how quick is quick but I imaging the arena starts moving toward the paddle and at level 1 with no upgrades you are able to clear a column (2 width) or two.
> 2. All good.
>
> 3.
>   a. Lets say phase 2 of a round is roughly half the number of rounds as phase 1. Ignore the demo goal for now, this is an experiment on setting pace.
>   b. I do not think we need a full campain bot. The bot should be more for identifying performance at different levels with different upgrades to identify resources earned and progress made for use in charting for use in identifying balance opportunities. This running of single rounds with certain upgrades should be able to run a lot in paralell.
>
> 4. I would like to aim for 1.15 - 1.5 for typical upgrade ranks. Yes, raise max ranks a lot, but not unlimited. This target sounds good.
>
> 5.
>   a. Damage percent is not a basic stat. Boss damage percent is for level 1.
>   b. Put explosion in level 3. Each level has 1 key per first boss clear.
>   c. Boss damage is put in late phase 2 by price alone.
>   d. Everything else you said sounds good, use your default.
>
> 6.
>   a. Fracture, yes.
>   b. Explosion and frag are being upgrades that are meant for early phase 3 (balanced by cost) but only take 1 key to unlock.
>   c. No hard lockouts. Limitations are just balance by cost. Keys are used to unlock new procs. Procs themselves are not necessarily more valuable than another (but can be by happenstance) so unlocking one over the other should be the player choice. But since procs can proc each other one key per level unlocking a new proc will be a force multiplyer for other procs.
>   d. use your defaults for the rest.
>
> 7.
>   a. Gold buys the single most multiplicative (conceptualy) upgrade for each key unlock.
>   b. Propose some conditinal damage ideas.
>   c. Crit is considered a conditional damage.
>
> 8.
>   a. For simplicity & balance lets say the bot plays well but moves at 80% the paddle speed.
>   b. All these sounds good but also find what upgrades or options of upgrades a bot has at certain phase changes. Would be nice to explore the upgrade trees of bots for these phase changes in the report.
>
> 9. Docs change as needed

Round 2:
> 1. Use your defaults. Also track damage from certain proc upgrades.
> 2.
>   a. Upgrades only cost 1 type of resource (hard design rule) so key upgrades are only keys. When I say a key upgrade my be for a certain phase through cost, what I mean is the keyed upgrade sits behind another upgrade which is cost balanced for a certain phase. This way a player is typically at a certain phase when the ugprade is available to them.
>   b. These keyed upgrades are technically allowed at the start but as mentioned above they are behind other upgrades which are priced for a certain phase.
>   c. Burn is sort of a proc but consider it a combo upgrade.
> 3.
>   a. round 1 target is not strict but the user must clear roughly this many bricks just as a check for the starting state then move toward clearing more and more during this phase.
>   b. Lets clarify that phase 2 starts the first time a player damages a boss.
>   c. Figure out the rest with your defaults
>
> 4. Sounds good.
>
> 5. Lets move gold to phase 2 of level 2. This way it can help beat level 2 boss.
>
> 6. Execute, openner, deep strike are good. Lets bring back the booster brick for speed.
>
> The rest sounds good.

Round 3:
> 1. use your best guess for what needs a lot of upgrades and what needs a few. The ones with a few should be slow paced (higher multiplier in cost) so you improve them over the course of the 10-20 levels that are planned. In this demo that might mean only one upgrade, again use your best guess.
>
> 2. Remove this rule. The boost & boss rush should be flat increases to the ball speed with no cap.

## Intent
The game is an incremental roguelite: number go up. Each level's three phases are re-defined around that (rounds end early because the bricks are too tough, then reach the boss, then beat it and farm it), paced to shrink from 10–20 rounds a phase on level 1 toward 1–2 on level 10. A round now ends early when the bricks win: they shrink the paddle to nothing and the ball is lost. The upgrades move to the levels the user described, set there by price (keys aside), with gentle price growth and many ranks, plus new upgrades (boss damage, boss slow, Execute, Opener, Deep Strike, the booster brick). The balance bot stops playing campaigns at three skills and instead samples many single rounds in parallel, chains them into upgrade paths for several strategies, and reports charts, phase lengths, purchase gaps and the upgrade web at each phase change, so the user can see where the pacing is off. All numbers are guidance, not hard requirements.

## Done when
- Every child is done.

## Decided
Each line below is the user's, or was proposed in the planning chat and accepted by them ("use your default", "All good", "The rest sounds good"); a line marked *(not objected)* was proposed in the last round of notes, which the user answered only on points 1 and 2 before asking to plan.

**Phases** (`docs/design.md`, "Progression" is rewritten to these):
- Phase 1 starts on the level's first round: rounds end quickly because the bricks are scaled to be difficult, and each round gets further because of upgrades. Round 1 on level 1 with no upgrades clears roughly one or two walls (a wall is 2 columns wide), as a check of the starting state, not strict.
- Phase 2 starts the first time the player damages the boss (any damage), and lasts until the first boss kill. It is roughly half as many rounds as phase 1.
- Phase 3 starts on the first boss kill and ends when one round of level N+1 pays more than one clear of level N. It overlaps level N+1's phase 1 moderately: N+1 overtakes N about halfway through N+1's phase 1.
- Pace: phase 1 of level 1 lasts 10–20 rounds; the rounds a phase shrink by about the same factor each level (about ×0.77) to 1–2 at level 10, and level out. Guidance only; levels past 3 don't exist. The demo's ~30-round goal is ignored for now.
- Phase 2 may start early on a level with open lanes (a ball down an empty row of Pairs reaching the boss); accepted, and the report shows distance reached beside it *(not objected)*.

**The round:**
- The paddle's length (its HP) can shrink to 0. At 0 it can't catch, so the ball is lost and the round ends as now (the Shield still sends a ball back while it has layers).
- Bricks crossing the loss line take a share of the paddle for each brick that crosses, not one take a cycle.
- The field's starting distance from the paddle is tuned with level 1's front HP to meet the round 1 check.
- Paddle Size (max HP) and Regen stay as upgrades.

**Upgrades and resources:**
- Hard rule: an upgrade costs one kind of resource only. A key node costs only keys (1 key).
- Each level's first boss kill pays 1 key.
- Keys unlock new procs, as the player's choice; no hard lockouts. A key node is open from the start in principle, but sits behind a coin-priced node priced for the phase it belongs to.
- Key nodes: Chain Lightning (zap) and Splitter, behind nodes priced for level 2; Explosion and Frag, behind nodes priced for early phase 3 of level 3. Each key node's coin-priced extensions hang off it (zap: Static, Capacitor, Lightning Damage; Splitter: Splitter Health; Explosion: Explosion Size, Explosion Damage, Cluster; Frag: Magazine, Frag Damage).
- Burn is a combo upgrade, not keyed: it hangs off Combo and is priced for level 3, with no gold upgrade *(not objected)*.
- Gold, the third resource: the Vault moves to phase 2 of level 2, so gold helps beat level 2's boss. Gold buys the single most multiplicative upgrade of each key unlock: Arcs (zap), Splitter Split (Splitter), Payload (Explosion), Shards (Frag) *(the picks not objected)*. Arena Size moves to coins, on level 2.
- Mechanics are placed on a level by price alone (keys aside):
  - Level 1: Damage, Ball Speed, Paddle Speed, Paddle Size, Regen, Recovery; late in phase 2, Boss Damage (+25% damage to the boss) and Boss Slow (a ball's hit on the boss delays the field's current cycle by about 0.1 s, at most once a cycle).
  - Level 2: Combo, Combo Window, Multiball, Fracture (the basic brick split), Damage % (not a basic stat), Arena Size, Return Lane, Shove; the zap or Splitter key and their extensions; the Vault and its gold upgrades.
  - Level 3: Crit and Crit Damage (conditional damage), Execute, Opener, Deep Strike, Boss Rush, the booster brick, the Shield; the Explosion and Frag keys and their extensions; Burn, Kindling, Burn Damage; Combo Damage late; Fault Lines in coins.
- New conditional damage: Execute (+X% damage to bricks below half HP), Opener (+X% on the first hit on an undamaged brick), Deep Strike (damage grows with how far into the field the brick stands).
- The booster brick comes back for speed: a ball passes through it and it loses 1 HP each pass, breaking at 0 and paying as any level brick; lemon, the Speed hue; upgrades Booster (the chance a brick is made one) and Booster Speed, in coins, on level 3 *(not objected)*.
- Ball speed is no longer constant-but-for-Boss-Rush: the booster's boost and Boss Rush are flat increases to the ball's speed with no cap. "Flat" read as a fixed amount added, not a share of the current speed *(assumed)*. The Return Lane still caps a ball on its way in *(not objected)*.
- Prices: ×1.15 to ×1.5 a rank for typical upgrades, with many more ranks than now but never unlimited. Upgrades that need only a few (stats with a natural ceiling: ball speed, paddle size, chances, crit chance, combo window, the Return Lane and the like, by best guess) get steeper growth so they improve slowly over the 10–20 planned levels, which may mean one copy in the demo. Later ranks of level 1's basic stats cost enough that buying more needs a decent level 2.
- The upgrade web gets a new layout, mocked up in the gallery for the user's pick before it is built *(not objected)*.

**The bot:**
- No skills: one player that plays well (today's good skill: 0.12 s reaction, 8-unit aim error, steering) and moves the paddle at 80% of its upgraded speed. It follows the ball that arrives first; drops come from a shrunk paddle, fast balls and several balls at once.
- No campaign. A round sampler plays one level with one set of upgrades over many seeds, many processes in parallel. Paths chain it: start fresh, sample, take the median pay, spend it by a strategy, repeat.
- Strategies: cheapest first, best value (power per coin), save up for the next unlock, one category first, and each order of key choices.
- The round tallies damage by source: the ball, crit's extra, Execute, Opener, Deep Strike, Explosion, Lightning, Frag, Burn, so the report can track the damage of each proc upgrade.
- The report, an HTML page in the ball build gallery built from the bot's JSON: per strategy over rounds, coins and gold a round, distance reached, damage by source, rounds between purchases and the phase boundaries; at each phase change, the upgrade web with what is owned, on offer and affordable; and a list of flags: a phase too long or too short for its band, more than 2 rounds in a row with nothing bought, a level overtaken too early or too late, a stat at its ceiling early.
- The skills, the campaign and `merge` modes and `STAGE_GOALS` go; the phase table (`src/debug/phases.gd`) and the Admin presets are cut again from the default strategy's path.

## Standing rules for every child
- **Docs are the spec.** Ticket 134 writes the design into `docs/`; later children follow it. Where code shows a doc is wrong or silent, fix the doc in the same commit. Keep CLAUDE.md's summary and "Design constraints" true (the upgrade count, "only Boss Rush boosts", "keys gate Chain Lightning and Frag").
- **Leave it working.** Each commit keeps `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` passing, the Admin panel working and the upgrade web connected (every owned node still reaches the seed). Delete what a change leaves unused; don't stub it.
- Clips and store shots that break: list them in Notes, don't fix them.
- Numbers are best guesses, kept in `data/` and the level scenes, easy to tune.
- Follow `docs/architecture.md` (rules in `src/sim/`, no nodes) and CLAUDE.md's conventions.
- Long bot runs: read their logs and JSON with tail, grep or a summary script, never whole; stop background monitors when done.
- In Notes, list any look the user has not seen in the game.

## Pointers
- `docs/design.md` ("Progression"), `docs/design/upgrades.md`, `docs/design/overview.md`, `docs/design/physics.md`, `docs/design/bricks.md`, `docs/design/levels.md`.
- `tests/balance.gd`, `src/debug/phases.gd`, `src/debug/admin.gd`, `src/hub/web.tscn`, `data/upgrades/`, `data/balance.tres`.
- `plan/096-measure-ball-build.md`: the last measured report and its gallery page.

## Feedback
- The user: "Close 133". Every child is done.
