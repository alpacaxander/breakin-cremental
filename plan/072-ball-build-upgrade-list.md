---
id: 072
title: Spec of the ball build's upgrade list
status: done
kind: explore
parent: 070
blocked_by: [071]
---

## Original ask
> Upgrades around the ball doing more damage
> Upgrades that revolve around speeding balls up
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

> Keep combos for sure. Coins based on brick hp is fine. Combo damage multiplier can be a late game upgrade.

(The user chose a spec of the upgrade list before the web is mocked up.)

## Intent
A draft replacement for the 41 upgrades, in the direction set out in 070's Intent, for the user to judge before the web and its card are mocked up (ticket 077). It says what the categories are, what each upgrade does a copy, how many copies and what they cost, what of today's list goes, and how brick HP grows against them.

## Done when
- A page in the gallery lists the categories and every upgrade: name, category, what a copy does, copies, prices.
- It lists which of today's 41 upgrades stay, change or go.
- It shows brick HP per level and per column against the damage a round can reach at the level's start and with its upgrades, enough to see that each level starts too hard and gets beatable (the three stages in `docs/design.md`, "Progression").
- Notes list the decisions for the user.

## Decided
- See 070's Decided. The combo damage multiplier is a late-game upgrade; combos themselves stay.

## Your call
- The categories (the chat suggested Damage, Speed, Procs, Survival) and their count.
- How many upgrades. The chat suggested about 25; fewer, deeper ones are fine.
- How brick HP grows (per column, per level) and how coins follow brick HP.
- Whether any of the cut special bricks survive as something else.

## Pointers
- `docs/design/upgrades.md`: today's 41 upgrades, the price bands, the mechanics by level.
- `docs/design.md`: "Progression", the stages and their goals.
- `docs/design/levels.md`: the levels' sizes, the advance, the boss's HP.
- `data/balance.tres`, `src/sim/coins.gd`: today's numbers and the coin formula.

## Feedback
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default but keep the mockup around somewhere for later iteration after I get to play with it.

(Planner: the round stays in the gallery and in `plan/mockups-ball/r/072-1-upgrade-list.html`. Its defaults answer its open questions: keys cut, Paddle Speed the seed, brick HP and coins as drawn, the long stage 1 accepted for now. The same day's feedback on the other tickets changes the list: Overkill and Echo are scrapped (075, 073); the Return Lane's slow is a cap of 1, 0.75 and 0.5 of base speed by copies owned, so it is an upgrade (075); the Shield is 076's option C, behind the paddle (076).)

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m072-1 (file `plan/mockups-ball/r/072-1-upgrade-list.html`).
- **Categories (my call):** four, as the chat suggested: Damage (cyan, 8 upgrades), Speed (blue, 4), Procs (lemon, 9), Survival (green, 5): 26 upgrades, 95 nodes. Combo and Combo Window sit in Damage beside Combo Damage. Echo is in Speed, since a second hit is attack speed. Colours reuse meanings: lemon was the powers' and their blasts and bolts, green the Knockback's, now Shove's.
- **Today's 41:** 6 stay (Paddle Speed, Paddle Size, Combo, Combo Window, Spare Ball, Multiball), 12 change into 10 (Booster to Ball Speed, Splitter to Split, Knockback Brick to Shove, Pierce to Overkill, Zap to Chain Lightning, Zap Range to Arcs, Zap and Blast Damage to Proc Damage, Blast to Explosion, Blast Size to Explosion Size, Valve and Valve Duration to Shield), 23 go. There are 10 new ones.
- **Cut bricks that live on (my call):** the Splitter becomes Split (a chance a hit splits the ball), the Knockback becomes Shove (a chance a break pushes the field back a column). The rest go with the special-brick placement. Rear Paddle goes because Ball Speed covers it, and Combo Reach goes because it is a paddle trick from the old build.
- **Brick HP (my call):** it grows evenly (exponentially) from the front of a level's pattern to its back, ×4 or ×5: Columns 1 to 5, Pairs 8 to 32, Checkerboard 75 to 300. Bosses have 125, 6,000 and 80,000 HP and pay 100, 2,000 and 30,000. The boss is each level's late check: once the field can be held, the boss decides stage 2 against stage 3.
- **Coins (my call):** every point of HP taken off a level brick pays 1 coin, times the combo's multiplier, plus the boss's lump sum, flat. Overkill pays once, where it lands. That makes the first round of a new level pay more than a win on the old one: 569 against 328, and 10,340 against 6,486.
- **How the numbers were set:** by a small model in the page's script, not by the bot. A ball hits 1.5 times a second at base speed, and skill scales that (good 1, average 0.7, clumsy 0.45). Damage clears the front column first. Procs add hits of 50% damage. The combo pays 1 + 0.15 × (its top step − 1) × skill. An average player buys the cheapest node after each round and moves on at the first win. It is arithmetic, there to show the shape. Measuring it waits for a build.
- **Against the stage goals (rounds from the level's first):** stage 1 ends at 2, 7 and 9 (goals 2, 4, 6) and stage 2 at 5, 10 and 14 (goals 6, 10, 16). Stage 1 runs long on levels 2 and 3, and stage 2 is short: a round's pay buys a big step of damage, because the categories multiply. The average player kills the last boss on round 19. On round 30 they own 90 of the 95 nodes.
- **Questions:**
  1. Are these four categories and 26 upgrades the right list? Is anything missing, or does anything need to go?
  2. Keys: A, cut (as drawn), or B, kept as the gate on Chain Lightning and Frag?
  3. Return Lane: A, a rule that is always there (as drawn), or B, an upgrade in Speed?
  4. Seed: A, Paddle Speed (as drawn), or B, Damage?
  5. Is brick HP growing about ×4 from front to back within a level, and about ×8 to ×10 from one level to the next, the feel you want?
  6. Is coins as HP taken, times the combo, right? Or should a brick pay its HP only when it breaks?
  7. Is the late stage 1 on levels 2 and 3 acceptable for now, or should prices or HP move before ticket 077 draws the web?

