---
id: 230
title: The node plan for a 10-level web
status: done
kind: build
parent: 229
---

## Original ask
See 229.

## Intent
Write the one node plan that 231 to 233's mockups draw, so they show the same web: every node of a 10-level game in its branch, with what it hangs off, its cost and the level and phase it comes on offer, and what the player owns as each phase of each level starts.

## Done when
- `plan/mockups-ball/r/230-nodes.json` lists about 100 nodes. Each has a name, a one-line effect, its branch (Damage, Procs, Health, Arena), the node it hangs off (the root for each branch's first), its currency for rank 1 and for rank 2 and up (key, coins or gold), its copies, whether it is a fun upgrade, and the level and phase its first copy comes on offer.
- The same file gives, for each of the 30 phase starts (level 1 phase 1 to level 10 phase 3), the copies owned of each node, consistent with 229's pacing table.
- Every one of today's 52 upgrades is in it or named as cut, every fun upgrade comes on offer on some level and every level has at least one, and the 9 key nodes are those 229 names.
- A short `plan/mockups-ball/r/230-nodes.md` beside it says the calls made, in a few lines.
- No game code or doc changes.

## Decided
- See 229's Decided.

## Your call
- Which branch each of today's outliers joins (the planning session suggested: Ball Speed and Boss Rush in Damage; Multiball, the Guide and the Return Lane in Health; Splitter and its extensions in Procs; the Booster, Combo, Combo Window, Bounty and the Vault in Arena).
- Where each fun upgrade lands (the session suggested Shield, Burn, the Booster with One-Way, Explosion with Cluster and Payload, and Frag as candidates to move past level 3), and the placeholders for the two new mechanics.
- The new nodes past today's 52: names, effects, tier sizes, which coin ladder sits behind a key node's rank 1, more gold sinks.
- The copies owned at each phase start: arithmetic from the pacing table is enough; no bot run.

## Pointers
- See 229's Pointers.

## Feedback
- Approved: "Ready and set up a /runner loop"

## Notes
- Wrote `plan/mockups-ball/r/230-nodes.json`, with 95 nodes (today's 52, none cut, and 43 new) and the copies owned and on offer at all 30 phase starts, plus `230-nodes.md`, which gives the calls made. No game code or doc changes.
- Outliers go where the session suggested, plus Boss Slow and the Shield in Health and Burn and Frag in Procs. The keys go to the nodes in this order, one per clear and each spent at that level's phase 3: Chain Lightning, Arena Size, Splitter, Damage II, Explosion, Damage III, Shove, Brick Density, Paddle Size II (229's Paddle II). Every key node has coin ranks 2 and up.
- Fun upgrades are spread so each level has 1 to 3. Explosion moves to level 5, Cluster to 6, Payload to 10, Frag to 9, One-Way to 8, Shove to 7 and the Shield and Burn to 4. The new brick and the new proc are placeholders at levels 6 and 8. The new gold sinks are Overkill, Midas, Gilded Bricks, Second Wind and the placeholders' gold upgrades.
- The copies owned come from arithmetic on 229's table: 422 coin and gold copies plus the keys. They match its copies per level within 2. Prices and gold balances are not worked out, and the offer phase stands in for the price band.
