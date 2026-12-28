---
id: 287
title: "10-level web: the Black hole and Cannon upgrades added, today's layout kept as a preset"
status: done
kind: explore
parent: 229
---

## Original ask
> Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete. Make a ticket to add the relevant upgrades to 232 and keep the existing layout as a preset just for posterity. Also mark 232 as needs input, not complete.

## Intent
232's web mockup gains the upgrades of the two designs just settled, and the layout as it stands today stays selectable as a preset, unchanged.
- **Black hole** (278, shown as 281's Spaghetti): Black Hole (opens on 3 crits in a row), Hair Trigger (2 crits), Mass (more growth a ball taken), Accretion (bricks the hole destroys grow it; a few ranks), Rebirth (bricks it consumes become balls). The names are 278's placeholders.
- **Cannon** (279, round 4's Favourite): Cannon (a cannon a rank), Cannon Frag (its shots can set off Frag), Pierce (more bricks a shot; ranks). Names *(assumed)* placeholders.

## Done when
- A new round of 232 shows the web with these 8 upgrades placed, each with its effect, ranks and level of offer filled in as the other nodes are.
- A preset (or switch) shows today's web exactly as round 6 draws it with its current picks (Fun line, Generations, Braid, the diagonal Procs line).
- No warnings from the page's own checks (the wedge rule and the rest) in the new layout.
- Notes say where each upgrade went and why, what moved to make room, and what it does to the node count (95) and the keys (9).
- In the gallery: a new round file and its line in `plan/mockups-ball/index.html`'s `M` list, filed under 232's heading as round 7 (see `plan/280-gallery-group-rounds.md` Notes for the `g` and `gr` fields); re-read the index and the live version just before publishing, so no other round's line is lost.

## Decided
- The Black hole and Cannon upgrades go into 232's web (Original ask).
- The existing layout is kept as a preset, for posterity (Original ask).
- The upgrades are the ones the owner described: for the Black hole, the unlock on 3 crits, 2 crits, more growth a ball, bricks growing it with a few ranks, bricks into balls (278's Original ask); for the Cannon, more cannons by rank, Frag from its shots, piercing, and no damage upgrade (279's Original ask).

## Your call
- Where each upgrade goes (the Procs line's "New proc" placeholder, a branch of its own, or elsewhere), which levels offer them, and their ranks and costs.
- Whether Black Hole or Cannon needs a key, and if so which key it takes or whether the count grows.
- How the preset is offered (a top-level switch, or an option in each branch's menu).

## Pointers
- `plan/mockups-ball/r/232-6-branches.html` and the branch files it loads (`232-6-health.js`, `232-6-arena.js`, `232-6-damage-246.js` for Braid, and the rest): round 6, the starting point.
- `plan/232-web-mockup-quadrants.md`: its Notes and Feedback; `plan/260-*.md` to `plan/263-*.md` Notes: the current picks.
- `plan/278-black-hole-crit-design.md` and `plan/279-cannon-behind-paddle.md` Notes: the upgrades' numbers and names.
- `plan/230-ten-level-node-plan.md`: the node plan and pacing.

## Feedback
- Approved: "yes" (no export of the owner's edits was given: the preset is the layout as the page files have it).

- "It looks like you didn't keep my changes from round 6. Here is the export:" (the export, pasted, saved as `plan/mockups-ball/r/232-6-owner-edits.json`: Braid, Fun line, Generations, 41 nodes changed, all positions or parents, none added or removed. Round 2: the Round 6 preset is round 6 with these edits applied, and Round 7 is built on them, the new nodes placed around the moved ones. `new_brick_rank` and `new_brick_gold` were the placeholders the Cannon's nodes replaced: the owner put them at [1,6] and [2,7], on the east side, swapped with Splitter's side. Gallery: update round 7 in place, or add round 8 under 232's heading, agent's call. Round 1's questions are still open.)

- "you pick" (on the four questions, in planning 288; closed: the mockup's answers are built by 294: Cannon at level 3, Black Hole at level 5, Rebirth at level 9, no Black hole damage ladder, Cannon Frag off Pierce.)

## Notes
Round 7: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m232-7 (gallery round 232-7 under 232's heading, `plan/mockups-ball/r/232-7-cannon-black-hole.html` and its `M` line, gallery version `1798425306-0087`; both in the working tree, not committed). It loads round 6's branch files (`232-6-*.js`) unchanged. Checked in headless Chrome: all 96 menu mixes draw in both webs, step all 30 phase starts and give no `232-6:` warning or error (wedge, shared slots, lines, Health/Arena/Damage copies); level 10 P3 shows 97 tiles (Round 7) and 95 (Round 6); 421 copies owned at level 10 P3 in both.

**Where they went** (my call): into the Procs line's two placeholders, which 229 put there for these two mechanics (its "new proc" and "brick in the vein of the splitter" were the Cannon and Black hole mockups then running). Each takes its placeholder's place on the line, so the line's pattern holds: own upgrades west, a keyed proc east.
- **Cannon** in the new brick's place, 3 slots down (level 3 P2): Pierce (3 ranks, coins, 4 P1) and Cannon Frag (1, gold, 5 P2) hang west of it, both off Cannon; Splitter (K3) east, now off Cannon. Cannon: 5 ranks (a cannon each), coins, fun. It comes first because it works from rank 1 with any build.
- **Black Hole** in the new proc's place (level 5 P1), off Cannon: Mass (1, coins, 5 P2) and Hair Trigger (1, coins, 6 P1) off Black Hole, Accretion (3 ranks, gold, 6 P2) off Mass, Rebirth (1, coins, fun, 9 P1) off Accretion; Explosion (K5) east, now off Black Hole. It comes later because 3 crits in a row need Crit (offered 3 P1) well owned. Rebirth at level 9 gives that level a fun upgrade again (232 round 5's question 2).
- **Keys:** neither takes one; still 9, one a clear on levels 1 to 9 (229 Decided), and the key order is unchanged.
- **Gold:** the placeholders' two gold sinks become Cannon Frag and Accretion.
- **Fun by level now:** 3 Booster, Cannon, Splitter; 5 Black Hole, Splitter Split, Explosion; 9 Rebirth; the rest as round 5.
- Effects are 278's and 279's numbers; names are their placeholders.

**What moved to make room:** nothing outside Procs. The six placeholders (new brick, its ladder and gold; new proc, its damage and gold) are gone; the line's code places the new nodes as it placed them (45-degree sides). The Black Hole's west side is one deeper than the new proc's was, so Procs reaches a row further down at Accretion and Rebirth; still in its wedge.

**Node count and keys:** 95 − 6 + 8 = 97 nodes (Procs 30 → 32); 9 keys, unchanged.

**Copies owned:** Procs owns the same total as round 6 at every phase start, so the web spends the same copies a round. The new nodes take the copies the placeholders held (Cannon 1, 2, 3, 4, 5 at 3 P3, 4 P2, 5 P3, 6 P3, 8 P2; Pierce at 4 P2, 5 P3, 7 P2; Black Hole 5 P2; Mass and Cannon Frag 5 P3; Hair Trigger 6 P2; Accretion 6 P3, 7 P2, 8 P2; Rebirth 9 P2). The placeholders held 15 copies by level 10 P3, the new nodes 16 when maxed, and the 30-copy New proc damage ladder bought 4 at once at 5 P3, so the difference goes to or from the proc damage ladders: Frag Damage II +2 from 5 P3 on; Explosion Damage, Lightning Damage and Lightning Damage II give back 1 to 2 copies later. All 8 new nodes are maxed by level 9 P2 (24 maxed at level 10 P3, was 19).

**The preset** (my call): a Round 7 / Round 6 switch in the header. Round 6 (`#r6`, or `#r6-l4p2` for a phase) is the 95-node plan exactly as round 6's page has it, drawn by the same code on round 6's picks; Round 7 is the default. Both start on Braid, Fun line and Generations and keep the menus. Each keeps its own edits in this browser, apart from round 6's own saved edits (none were exported), and an export says which web it came from.

Questions:
1. Cannon at level 3 and Black Hole at level 5, or the other way round?
2. Rebirth at level 9 (to give it a fun upgrade), or earlier, nearer Accretion (6 P2)?
3. The Black hole has no damage ladder of its own and the Cannon none by design, so Procs lost the New proc damage ladder (30 copies). Fine, or should the Black hole get one (the hole's damage)?

**Round 2** (same link, round 7 updated in place; gallery version `1798425851-e8f6`; page and `M` line in the working tree, not committed). The owner's round 6 export (`232-6-owner-edits.json`) is now part of both webs' start, so an export from either shows only the changes made after it:
- **Round 6** (`#r6`) is round 6 with those edits: all 41 nodes at the owner's slots and parents, and the lines into moved nodes drawn as square elbows, as round 6's page drew them while editing. The Procs edits always apply. Each other branch's edits apply only on the variation they were made on (Braid, Fun line, Generations), because on another variation those slots mean nothing.
- **Round 7** has the same edits, and the new nodes go where the owner left the placeholders. The owner swapped the new brick's sides, so the Cannon's sides are swapped the same way in the line layout (`R7.flip`): Splitter west, its upgrades at [-1,6] to [-3,8]; Pierce at [1,6] and Cannon Frag at [2,7], in the slots of the new brick's ladder and gold. To fill them as the owner did, **Cannon Frag now hangs off Pierce**, not off Cannon (the gold node off the ladder, as the placeholders were). The Black Hole is back in the new proc's slot [0,7], with Explosion and its subtree where the owner put them. Mass [-1,8] and Accretion [-2,9] take the new proc's damage and gold slots, with Rebirth [-3,10] below them and Hair Trigger at [-1,9]. Nothing else moved, and the counts are as in round 1 (97 nodes, 9 keys, 421 copies at level 10 P3).
- Checked in headless Chrome: in both webs all 96 mixes step all 30 phase starts with no `232-6:` warning. On the owner's mix every edit is in place, and no Procs line runs over a tile it doesn't join.

Question 4: should Cannon Frag need Pierce, or hang off Cannon with Pierce (a sibling at [1,7])?
