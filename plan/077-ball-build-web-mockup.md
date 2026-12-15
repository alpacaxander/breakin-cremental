---
id: 077
title: Mockup of the upgrade web and card for the ball build
status: done
kind: explore
parent: 070
blocked_by: [071, 072]
---

## Original ask
> Upgrades around the ball doing more damage
> Upgrades that revolve around speeding balls up
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

## Intent
The upgrade web holds the ball build's upgrades, from the list the user settled in ticket 072. Its categories need their own node colours, and since play shows no numbers, the card has to show what a stat is and what the next copy makes it. The mockup shows the web and the card for the new list.

## Done when
- A round in the gallery shows the web with the new categories and upgrades, and the card for a few nodes (a stat, a proc chance, a late proc-on-proc node).
- The card shows the current and next value.
- Variants for how many-rank stats sit in the web (one node with ranks, or a node per copy), if the 072 spec leaves it open.
- Notes list the questions for the user.

## Decided
- The upgrades and categories are those 072's Feedback settled.
- See 070's Decided.

## Your call
- Category colours, within 060's decisions so far.
- The web's layout and how far it departs from today's.

## Pointers
- `plan/072-ball-build-upgrade-list.md`: its Feedback and Notes, and its page in the gallery.
- `plan/mockups/r/049-6-upgrade-web-back.html`: the settled upgrade screen and card.
- `docs/art.md`: "Upgrade screen".
- `docs/design/upgrades.md`: "Upgrade screen", keys, previews and undo.

## Feedback

> 77:
> 1. Option B
> 2. Mix
> 3. Procks as blue
> 4. Remove the count of copies and total copies ie the '4/10'
> 5. I will need to do a rebalance pass later. Use best guess for now.

## Notes
Round 1 (`plan/mockups-ball/r/077-1-upgrade-web.html`): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m077-1

Three live upgrade screens (049 round 6's, keys gone) on the same mid level 2 save (1,240 coins), then six cards at the game's size. Hover for the card, click buys, right click undoes, drag pans, wheel zooms, arrows and Enter work after a click on the screen.

- **The list:** 072's, as its feedback left it: Overkill and Echo cut, the Return Lane an upgrade in Speed (3 copies: cap ×1, ×0.75, ×0.5; first price 500, ×8 a copy, my numbers), the Shield 076's C behind the paddle (a copy is a layer, 3 copies). 25 upgrades, 90 copies: Damage 7 (32), Speed 4 (16), Procs 9 (26), Survival 5 (16). Prices are 072's.
- **Colours (my call), switch II/I:** II (default) is Damage cyan, Speed lemon, Procs blue, Survival green. Procs take blue because 073 settled their effects in blue (Explosion C, Lightning C, Frag C), so a node looks like what it does; lemon and green are free once powers and Knockback go. I is 072's (Speed blue, Procs lemon). Owned Speed nodes fill with lemon's dim, the rust-tan `bf6f4a`, which reads orange, near the combo's heat; that is the palette's, not new.
- **Layout (my call):** a pinwheel. The seed (Paddle Speed) sits in the middle and each category is an arm: Damage right, Speed up, Procs left, Survival down. Along an arm, each upgrade's first node links to the next's, ordered by first price; its copies run off as a column on the arm's clockwise side, and what follows on from it (Explosion Size after Explosion, Arcs after Chain Lightning, Crit Damage after Crit, Combo Window and Combo Damage after Combo, Cascade after Proc Damage, Shards after Frag, Split after Multiball) continues the column. So each quadrant holds one arm, nothing crosses, and depth means price. It departs from today's: categories no longer mix, and the web is a grid of combs rather than clusters. The same rule lays out A, B and C. Spacing, tiles, states, lines and previews are 049's.
- **A, a node per copy** (today's rule, 90 nodes): long columns (Damage is 10 nodes).
- **B, one node with its ranks** (25 nodes): a part-owned node fills with its category's dim from the bottom by its share of copies; full, it is owned as today. A node opens what hangs off it at its first copy.
- **C, a node per four copies** (31 nodes): copies split evenly (10 is 4, 3, 3); a tier opens when the one before is full.
- **The card:** 049's (name, price on its row), plus a value row under the name: the value now in secondary text, a pixel arrow in the category's colour, the value with the next copy in primary, and copies owned of all (4/10) at the right. Owned or maxed, only the value now shows. Values are the upgrade's total, not the copy's: Damage 5 → 6, Explosion 4% → 8%, Cascade 0% → 25%, Return Lane ×1 → ×0.75, Shield 0 → 1, Combo Window 4.4s maxed. Combo (one copy, an on switch) has no value row.
- **New icons** on the 16-unit grid: Damage (a ball and a holed brick; Damage % adds a % badge), Crit (a swollen ball with its chips), Frag (needles), Burn (a stepped flame), Proc Damage (a spark), Cascade (a small spark setting off a big one), Return Lane (paddle, dashed lane, ball), Shield (three layers behind a paddle). The rest are 049's with badges.

Questions:
1. Ranks: A (a node per copy), B (one node with its ranks) or C (a node per four copies)?
2. Layout: is the pinwheel, one arm per category, right, or should categories mix as today's web does?
3. Colours: II (Procs blue as on the field, Speed lemon) or I (072's)?
4. The card: is "now → next" with the copies count enough to read a stat? Should it show the value now only as the total (as drawn), or also what one copy adds?
5. Order along the arms: by first price (as drawn). Should any upgrade move earlier, such as the Return Lane right after the first Ball Speed copies, or the Shield before Shove?
