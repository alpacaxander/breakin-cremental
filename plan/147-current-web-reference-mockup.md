---
id: 147
title: Reference mockup of the web as built, with levels and phases
status: done
kind: explore
parent: 133
---

## Original ask
> Create a new mockup like 141 for the current upgrade tree with the levels and phases noted. I will use that as reference for iteration

## Intent
A gallery page like 141's, but showing the upgrade web as it is built now rather than proposed layouts. Each node is noted with the level and phase it comes in at. The user will use it as the reference when iterating on the web and the pacing.

## Done when
- A round in the gallery (`plan/mockups-ball/r/147-1-*.html`, linked from `plan/mockups-ball/index.html` and added to its STATUS map) shows the whole web as built: every node at its place in `src/hub/web.tscn`, with its lines, gates and key nodes marked as 141 marks them.
- Each node shows its first price (coins, gold or 1 key) and the level and phase it is first bought at, taken from the phase table (`src/debug/phases.gd`).
- The page lets the user step through the phases (level 1 phase 1 through level 3 phase 3) and see what is owned at each one.
- Notes give the numbers' source (the commit and the run) and any node whose price and phase disagree.

## Decided
- Build it from the tree, prices and phase table as 145 leaves them *(assumed: 145 is recutting `phases.gd` now, so the planner dispatches this once 145's commit lands)*.

## Your call
- Everything else in the page: how levels and phases are shown, the hover card, zoom, and whether to reuse 141's page code.

## Pointers
- `plan/141-pacing-web-mockup.md` and `plan/mockups-ball/r/141-1-pacing-web.html`: the page to work like.
- `src/hub/web.tscn` (layout and lines), `data/upgrades/` (each upgrade's cost, growth, max rank and effect), `src/debug/phases.gd` (the phase table).
- `plan/mockups-ball/r/138-1-bot-report.html`: the bot report, with the web at each phase change.
- `docs/design/upgrades.md`, `docs/art.md` ("Upgrade screen"), `docs/palette.md`.
- `plan/mockups-ball/index.html`: the gallery and its STATUS map.

## Feedback
- Round 1, the user's next message, verbatim:
  > Percent damage should be phase 2 level 2
  > Ball speed should phase level 2 phase 3
  > Damage should be seed upgrade.
  > The bosses should spawn bricks much less often and instead spawn bricks when hit on a cooldown of 5 seconds.
  > Level 3 does not handle different sized arenas well. A row of bricks is broken on different sizes.
  > Overhaul multiball. Multliball should include a way to get the multiball back at some point. After dropping a ball (assuming there is another ball in play keeping the round alive) after time has passed the ball should respawn and the player should be able to fire it.
  > Revive the guideline upgrade and make it so you get the guideline upgrade before multiball.
  > Give me some mockups for booster brick designs that are blue.
  > Make level 1 and level 2 groups of bricks 3 wide instead of 2.
  > We need a way to make bricks iregular and fit some odd bricks which are currently allowed outside the normal bricks to be put into the normal brick pattern. I figure we have the squares that bricks are made of should be populated with all the brick types that can spawn in them & normal bricks size 4, 3, 2 with a bias for size 3, then fill remaining squares with size 1 bricks. This means we should make a brick pay 1 per size.
  > Add an upgrade to increase the payout of coins by 1 per brick broken to replace the normal brick splitter.

  The page's three questions were left unanswered. Closed into 148 to 155.


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m147-1 (`plan/mockups-ball/r/147-1-web-as-built.html`, gallery version `1797566571-a2d9`; `plan/mockups-ball/index.html` lists it, with `"147":"needs-input"` in STATUS). Both files are left in the tree, not committed. Nobody has looked at it in a browser: Chrome could not be reached, so only the page's script was run, against a stubbed DOM (48 nodes, 47 lines, every step renders).

**Source of the numbers:** the repo at `4bae622` (145). The cells and links come from `src/hub/web.tscn`, the prices from `data/upgrades/*.tres`, ADDS from `src/debug/phases.gd`, and the rounds, pay and phase spans from `tests/out/bot/paths.json`, path "best value". That is the `bot paths` run that 145's ADDS were cut from (16 workers, written 19:42, before the 19:56 commit). The table matches the path copy for copy up to L3·3's start (round 59). A scratch script copies all of this into the page's data block, so nothing is typed in by hand.

**What the page shows (my calls):**
- Every node is drawn at its web.tscn cell, at the game's 52 px grid with 72 px tiles. Lines, the amber **G** on gates, the amber frame on key nodes and the dashed amber gate line follow 141. A gate is the coin node a key node is linked to: Combo Window, Multiball, Fault Lines and Combo Damage.
- Top left of each tile is the phase it is first bought in, which is the phase before the one whose ADDS first lists it, because ADDS gives what is owned when a phase starts. Bottom is the first price: amber for coins, gold for gold, or 1 key.
- **Owned at** buttons step from L1·1 to L3·3 (the arrow keys work too). Each step shows what is owned at that phase's start, as the Admin presets give it: fill and n/max for the copies, a blue frame for what is new since the step before, and dim for nodes that are locked. A line above the web gives the copies owned, coins and gold spent, keys unspent, and best value's rounds and pay in that phase. **All** lights every node.
- The hover card gives the ladder, the effect, the first round best value buys the node, the round it was first on offer with one round's pay covering it, and its links. Zoom offers Fit or 1×, and drag pans.
- The web is 2,776 × 1,320 px and fits the game's view at zoom 0.44.
- Phase spans are per level (the bot samples levels side by side), so level 1's phase 3 (rounds 21 to 26) overlaps level 2's phase 1 (22 to 25). The steps' "bought in" windows are the table's cuts. For example, L1·3 → L2·1 is round 21 alone.

**Where price and phase disagree** (the flags under the web):
- **Bought 8 or more rounds after it is on offer and one round pays for it:** Booster (40,000, ready round 37, bought 45), Burn (80,000, 40 → 50), Fault Lines (120,000, 41 → 53) and Combo Damage (200,000, 47 → 56). Fault Lines and Combo Damage are the gates for Explosion and Frag, so those two keys wait on them.
- **Saved up:** Arcs (3 gold) is bought in round 43, and no single round pays 3 gold until round 54.
- **Never bought by L3·3:** Splitter and its line (Splitter Health, Splitter Split), Payload, and Frag with its extensions (Shards, Magazine, Frag Damage). Best value buys Frag and those three in round 59, its last. The fourth key never comes, because three levels pay three keys.

Questions:
1. Is "the phase it is first bought in" the label you want on the tiles, or "the phase whose start first owns it" (the ADDS index, one step later)?
2. The late flag fires at 8 rounds. Is that the right line, or should it count in phases?
3. Should the page also step past L3·3 to the path's end, so Frag and its line show as bought?
