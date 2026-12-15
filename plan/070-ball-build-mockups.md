---
id: 070
title: Mockups of the ball build
status: ready
kind: group
---

## Original ask
> I want to theory craft a dramatic shift in how the upgrades generally work so that they are more like more casual incremental roguelites.
>
> As a baseline reference, nodebuster:
> Enemies have more health as the round goes on and the levels get higher.
> Upgrades built around:
> - More flat damage
> - Attacking faster (rare)
> - Ways to multiply damage with explosions and chain reactions of sorts
>
> In this game that would translate to:
> Bricks having more health as a round goes on and levels increasing starting hp / hp scaling,
> Upgrades around the ball doing more damage
> Upgrades that revolve around speeding balls up
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> Damage numbers do not need to pop up.
>
> Cut gold brick
>
> Keep combos for sure. Coins based on brick hp is fine. Combo damage multiplier can be a late game upgrade.

> How tough a brick is does not need to be shown other than the hole being based on percent damage.
>
> We do not need a respawn. The round ending when the balls are dropped is fine.
>
> Write mockup tickets. Present decisions as they are needed. Present mockups in a consolidated artifact for this.

(Asked by Claude: a new gallery or the existing "BreakIn mockups" one? The user: a new gallery. Should a spec draft the upgrade list before the web is mocked up? The user: spec first.)

## Intent
The user is theorycrafting a shift from upgrades that change the field (special bricks placed by counts and chances, powers caught into a queue) to upgrades that build the ball, as in casual incremental roguelites such as Nodebuster. The ball deals damage; brick HP grows deeper into the field and with each level; upgrades raise damage and ball speed, and give hits a chance to set off explosions, lightning and frag, which can chain. Each child mocks up one part of how that looks, so the user can judge the direction before any docs or code change.

The direction, as Claude proposed it in the chat and the user amended it (the children draw to this, not to today's docs where they disagree):
- **The ball does damage**: flat damage, damage %, crit. Brick HP grows with depth (column) and level. Coins come from brick HP.
- **Speed is attack speed**: ball speed %, more balls. A **Return Lane**, a band by the paddle where the ball slows, keeps a fast ball playable *(proposed, not yet judged)*.
- **On-hit procs** carry the chain reactions: Explosion (today's blast), Chain Lightning (arcs brick to brick), Frag (a broken brick throws shards that hit), Burn (damage over time that spreads on break), Crit, Echo (a hit lands twice), and late nodes where one proc can roll another. A step of a chain still lands 0.15 s after the one that set it off *(proposed)*.
- **Overkill carries through**: damage beyond a brick's HP goes on into the next brick, in place of Pierce *(proposed)*.
- **A Shield** on the loss line that recharges, in place of the Valve power *(proposed)*.
- **Proposed cuts**: the power queue and catching drops, most special-brick kinds (Splitter, Booster, Black Hole, Cannon, Knockback, Tough), Catch, Guide, keys.

## Decided
- No damage numbers pop up.
- The gold brick is cut.
- Combos stay. A combo damage multiplier is a late-game upgrade.
- Coins are based on brick HP.
- How tough a brick is shows only through the hole, sized by the percent of its HP lost. Nothing else marks toughness.
- No respawn: the round ends when the balls are lost, as now.
- From ticket 060 (the palette, still open): violet is the boss and keys; blue means "a positive effect for the player"; the combo's amber, orange and red and danger red stay.

## Standing rules for every child
- **The gallery.** A new artifact, "BreakIn ball build mockups", made by ticket 071; its slug and link are in 071's Notes. Never publish to the old "BreakIn mockups" artifact, and never make another.
- **Its files live in `plan/mockups-ball/`.** `index.html` there is the gallery, made as `plan/mockups/index.html` is: it lists every round from the array between `// MOCKUPS` and `// END MOCKUPS` and shows one or two at a time. Write each round as its own page, `plan/mockups-ball/r/<id>-<round>-<slug>.html`, and add one line for it to that array. Never remove or change another round's file or line.
- **Publish** with `publish_files`, mode patch, files `index.html` and your round's file, each `as` its path under `plan/mockups-ball/`. Get the live version first with `get_artifact`. Other agents publish to it at the same time: on a conflict, take the version the error names and publish again.
- **Then open it**: `xdg-open '<the gallery link>#m<id>-<round>'`.
- **Commit** your round's file, `plan/mockups-ball/index.html` and your ticket file together as `<id>: ready for input` (round 2 on: `<id>: round <n> ready for input`), staging only those paths.
- **Rounds.** Round 1 answers the ticket. When the ticket comes back with Feedback, make the next round as a new file and line.
- **Decisions.** Put each open choice on screen as labelled variants (A, B, C) and list in Notes, as short questions, the decisions the user has to make before the next round or a build.
- **Look.** HTML at the game's 1280 × 720 frame, drawn to `docs/art.md` and `docs/palette.md` (flat squares, no circles, glow only on lit colours, white only for the ball and its trail; fonts Jersey 10, Silkscreen, Chakra Petch). Start from the settled play screen, `plan/mockups/r/047-4-play-screen-pause.html`, without the power queue.
- **Text.** Only the essentials on screen: no control hints, category or state labels, or explanatory lines. Notes can explain; the screen doesn't.
- **Scope.** Don't change game code or docs.
