---
id: 117
title: Mockup of the brick that pays a third resource
status: done
kind: explore
parent: 113
---

## Original ask
> Another upgrade for a new enemy type which give a third resource matching the color with this type when destroyed and does not contribute to the normal combo system. This enemy would be a different color and could be the 'idea 2' above which breaks apart in which case it would have the same color but the shape of the 'idea 2' bricks.

## Intent
Show the user what this brick and its resource could look like (on the board, when broken, in the HUD, on the Summary and in the web) so they can pick its colour, name and rules before 118 and 119 build it. See 113.

## Done when
- A round in the gallery (`plan/mockups-ball/r/117-1-*.html`, linked from `plan/mockups-ball/index.html`) shows the brick among the level's bricks in a few colours, breaking and paying its resource, in a plain shape and in 115's breaking shape.
- It shows the resource's counter beside coins and keys, its line on the Summary, and a price in it on an upgrade card.
- Each variant carries a candidate name for the brick and the resource.
- Notes describe each variant and ask the questions below, plus any the mockup raises.

## Decided
- An upgrade brings in a new brick that pays a third resource when destroyed.
- The resource matches the brick's colour, which differs from the plain brick's.
- It does not contribute to the normal combo system.
- It could be the breaking brick (115): then it has this colour and that brick's shape.

## Your call
- The colours to offer. `docs/palette.md` gives one hue per meaning and is nearly full; the chat noted the free lit hues each clash with one (lime `d3fc7e` with Survival's green, sky `00cdf9` with the player's blue, rose `c85086` with magenta, gold `ffc825` with the coins' amber), and floated merging the resource with keys in deep violet.
- Names to offer. The chat's pairs: Geode → Gems, Vein → Ore, Bit brick → Bits, Prism → Light; avoid Shards (Frag's).
- If 115's round is out, draw its picked shape; otherwise draw the breaking shape as a placeholder.
- Questions for the user, at least: what the resource buys (the chat suggested the field upgrades: Arena Size, the breaking brick and this brick); whether it merges with keys; what "does not contribute to the combo" covers (its hits don't grow or restart the combo, its pay isn't multiplied, or both); whether procs can break it; whether more upgrades raise its spawn chance; how much one pays.

## Pointers
- `plan/mockups-ball/index.html`, `plan/mockups-ball/r/077-1-upgrade-web.html` (the web and card), `plan/mockups/r/047-4-play-screen-pause.html` (the play screen); `plan/096-measure-ball-build.md` Notes link the published gallery.
- `docs/palette.md`, `docs/art.md` (HUD, Summary, upgrade screen), `docs/design/overview.md` ("Coins"), `docs/design/upgrades.md` (keys).

## Feedback
> Vault idea sounds good for 117. Update it and mark it as ready for a new version.

(Planner: the Vault, from the chat, is a ring of bricks around one core brick; the core is the prize, so the ball has to break through the ring to reach it. This answers round 1's question 4 (shape): round 2 draws it as a Vault. The other questions are still open.)

- Round 2: "Another version of vault third resource with the bricks being 1x1. So it would be a 1x1 resource brick surrounded by 1x1 normal bricks."
- Round 3: "Give a few different versions of the mockup with the surrounding bricks being gray and having 1hp."
- Round 4: "These greys clash heavily with the color scheme. Can you find some other kind of neutral rocky type colors that would work with the existing color scheme?"
- Round 5: "Lets just make it match the standard brick. What are the open questions for 117?"
- Answers to the planner's merged list of 13 open questions (1 ring matches the standard brick in colour only or also HP and pay; 2 layout; 3 bigger later; 4 colour and name; 5 core HP; 6 core pay; 7 combo X/Y/Z and coins; 8 procs reach the core, proc kill pays the same; 9 count a stretch or chance a brick; 10 what the resource buys, Fracture onto it; 11 unlock in coins, later copies in the resource; 12 own category; 13 counter place):
  > 1. Color only, 1hp.
  > 2. 8-12 randomly dispersed around the center. always the 8 surrounding it plus some.
  > 3. Later levels it may grow or with upgrades but first version it is one upgrade that unlocks them.
  >
  > 4. Gold
  > 5. 1 hp.
  > 6. Pays 1.
  > 7. Core should leave it alone.
  > 8. yes, yes
  > 9. Very low chance. Does not need to spawn in place of normal bricks.
  > 10. Spawn rate and arena size modifiers.
  > 11. No, vault spawn is always in coins.
  > 12. New catagory for gold purchasing upgrades.
  >
  > 13. Left of the keys.
  >
  > Give me some mock ups of the icon used to represent 'gold'.
- (Planner) Round 6 is the gold icon: a few looks for the symbol that stands for gold (its counter left of the keys, prices on cards, the Summary). For 118 and 119, answers 10 and 11 need reading together: gold buys "spawn rate and arena size modifiers", while the Vault's own unlock and spawn are always coins.
- Round 6: "117. Use stack. Anything else for this ticket?"
- Last: "Gold buys arena size upgrades only. Figure out the rest on your own." (to the planner's four left: coins or gold, the count's colour, the icon's size, the Vault node's icon). Closed into 118 and 119.

## Notes
- Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m117-1 (`plan/mockups-ball/r/117-1-third-resource.html`). Live: a ball plays a level 1 field (magenta, with explosive, splitter and shove bricks), and the new brick pays its resource as it breaks: the pay pops out of the brick, flies to its own counter (left of the keys, dimmed at 0) and lands with a swell, as the boss's keys do. Below it: the kinds side by side (plain, explosive, splitter, shove, boss, then A to E), the Summary and the upgrade screen with cards priced in the resource.
- Variants (my call; any name goes with any colour):
  - A Vein · Ore, gold `ffc825`. Clashes with the coins' amber in the HUD and on prices; the brick itself stands apart on the field.
  - B Geode · Gems, rose `c85086`. On the field it reads as a dimmer magenta, close to a holed plain brick. Its numbers can't be rose text (about 3.5:1), so they are primary text beside a rose glyph, as keys are.
  - C Bit brick · Bits, lime `d3fc7e`. Brightest on the field; next to the shove brick's green they are two greens.
  - D Prism · Light, sky `00cdf9`. Reads apart from magenta, but sits close to the splitter's and the paddle's blue.
  - E Lockbox · Keys, deep violet: the resource is keys, so no third counter; the brick pays keys, the Summary shows "+n keys" and the cards price in keys. Its brick is the boss's colour.
- Shape: Plain draws it as a plain brick in its colour; Breaking draws 115's shape as a placeholder (115 was running: four squares with seams, breaking into halves then squares), with some magenta breaking bricks beside it. Each piece's break pays 1 here, so a breaking one pays 7 against the plain one's 1; just a placeholder.
- Combo rules on screen: X, its hits leave the combo alone (no growth, its window keeps draining) and its pay is flat; Y, its hits grow the combo but its pay stays flat; Z, its hits leave the combo alone but its pay is multiplied by the running ×N. In all three it pays no coins.
- Summary: a row under Bricks with its swatch, name, count broken and "+n" in the resource, and the resource's gain and balance at the right of the COINS line.
- Cards: Arena Size and Crumble (115's stand-in name) priced in the resource, each node framed in its colour; the brick's own unlock priced in coins (nobody has the resource before it), and a "Rate" upgrade priced in the resource.
- Questions:
  1. Which colour and which name (any colour with any name)? Or E, merged with keys? Merging means keys get stored, not counted from the levels cleared as today, and the boss's violet then also means "a brick that pays keys".
  2. What does it buy: the field upgrades (Arena Size, the breaking brick, its own rate), or more?
  3. "Does not contribute to the combo": X, Y or Z? And does it pay coins for its HP on top, or only its resource?
  4. Plain or breaking shape? If breaking, does each piece pay, or only the last pieces?
  5. Can procs break it (an explosion, lightning, Frag, Burn), and does a proc's kill pay the same?
  6. Is its unlock priced in coins with the later copies (rate, more pay) in the resource, as drawn?
  7. How much does one pay: 1 a brick, or growing with level or depth like HP?
  8. Do the field upgrades get a category of their own on the web, in the resource's colour as drawn, or go in Survival or another existing one?
  9. Where does its counter go: left of the keys as drawn, or between keys and coins?
- Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m117-2 (`plan/mockups-ball/r/117-2-vault.html`). Round 1 with the brick drawn as a Vault, the Shape choice gone:
  - **The Vault** (my call): 3 columns × 3 bricks, a ring of 8 ordinary bricks around one core in the resource's colour. On Columns it takes a column pair and the gap after it. The 2-unit seams are narrower than the ball, so the core can only be reached once a ring brick is gone (stage 2 in Kinds). The ring bricks are level bricks in every way: they pay coins, grow the combo and take its column's HP. Only the core pays the resource (3 here, a placeholder), and the combo rule (X, Y, Z, as in round 1) applies to the core alone. Three on the field, so each round shows one get opened.
  - **Ring:** Magenta (lit, plain bricks; the Vault reads as a core sitting in the field), Tinted (the core's hue darkened toward the base, unlit; the whole Vault reads as one thing of that colour) or Slate (the paddle body's `657392`, unlit; reads as armour, maybe as a wall that can't be broken).
  - **Kinds:** the plain kinds and the boss, then the picked variant's four stages (1 whole, 2 a ring brick gone, 3 the core hurt, 4 the core broken), then A to E whole.
  - **Names:** the brick is the Vault in every variant; the resource candidates now fit it: A Bullion gold, B Gems rose, C Bits lime, D Crystals sky, E Keys violet (merged with keys, as in round 1).
  - **Cards:** Arena Size and Fracture priced in the resource, the Vault's unlock in coins (one a stretch) and Vault Rate (one more a stretch) in the resource. 116 built Fracture in Damage, priced in coins, so its card here is question 2.
- Round 2 questions (round 1's 1 to 3 and 5 to 9 stand; 4 is answered by the Vault):
  1. Which colour and resource name (A to E)?
  2. Which ring: Magenta, Tinted or Slate? Are the ring bricks ordinary bricks (coins, combo, HP) as drawn, or tougher, or do they pay nothing?
  3. Its size: 3 × 3 always, or larger at later levels or with an upgrade (a 5 × 3 with a thicker ring)?
  4. How many: a count a stretch (as drawn) or a chance a brick? A Vault needs 3 free columns, so a count fits the pattern better than a roll.
  5. Can a proc reach the core through a whole ring (an explosion's blast, a lightning arc, Burn's spread), or must the ring be broken first?
  6. Does the core's HP match its column's, or more, as the prize?
  7. Should Fracture move onto the resource with Arena Size, or stay on coins as built?
- Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m117-3 (`plan/mockups-ball/r/117-3-vault-squares.html`). Round 2's Vault in 1 × 1 squares, everything else as round 2 (colour A to E, ring Magenta, Tinted or Slate, combo X, Y or Z):
  - **The Vault** (my call): 3 × 3 squares of 16 × 16 (1 × 1 grid squares, a Fault Lines quarter's size), 8 ring squares around a square core, with the 2-unit seams still narrower than the ball. It sits in one brick row of a column pair and the gap after it (48 × 48 units in a 32 × 64 slot plus the gap); the row's last 16 units in the pair are two plain squares, so the pair stays solid.
  - **HP and pay** (placeholders): a ring square has a quarter of its column's HP, as a Fault Lines quarter, and pays its HP as any brick; the core has the full column's HP and pays 3 of the resource.
  - The Vault is now about the ball's size per square: small on the field and quick to open (a ring square goes in one hit here).
- Round 3 questions (round 2's 1 to 7 stand; its 3, the size, now reads for squares):
  1. Squares (round 3) or bricks (round 2) for the Vault?
  2. A ring square's HP: a quarter of its column's (as drawn), or a whole brick's in a smaller cell? And the core's: a quarter, the full brick's (as drawn) or more?
  3. How to fill the rest of the brick row: two plain squares (as drawn), left empty, or a Vault of 3 × 4 squares so it fills the row?
  4. Bigger with an upgrade or at later levels: 5 × 5 squares, a ring two deep?
- Round 4: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m117-4 (`plan/mockups-ball/r/117-4-grey-ring.html`). Round 3 with the ring grey and 1 HP: every ring piece breaks in one hit, whatever its size or level, and draws no hole. Colour A to E and combo X, Y or Z as before; the Ring control is now Grey.
  - **Layouts** (my call; the "few versions"), each a Layout button, all five side by side in Kinds:
    - 3×3: round 3's, 3 × 3 squares, two plain squares fill the rest of the brick row.
    - 3×4: 3 × 4 squares, filling the brick row; the core is 1 × 2 squares (half a brick).
    - Bricks: round 2's, 3 × 3 bricks, a ring of 8 grey bricks of 1 HP around a brick core.
    - Deep: 5 × 5 squares, a ring two deep (24 squares) around a square core; it overlaps the next pair's first column and a quarter of the next row, which become plain squares.
    - Long: 3 × 6 squares around a core of 1 × 4 squares (a whole brick's size), over a row and a half.
  - **Grey** (my call): Slate `657392` (the paddle body's; default), Dark `424c6e` (panel borders') or Light `92a1b9` (secondary text's), all unlit. The core is the only lit piece.
  - **Pay** (placeholders): a grey piece pays 1 coin times the combo and grows the combo, as a 1 HP level brick; the core keeps 3 HP and pays 3 of the resource.
- Round 4 questions (round 2's 1, 4, 5 and 7 and round 3's 4 stand):
  1. Which layout: 3×3, 3×4, Bricks, Deep or Long?
  2. Which grey: Slate, Dark or Light? Slate is also the paddle body and the Shield's dim; Dark is near the walls.
  3. Do the grey pieces pay coins and grow the combo, as drawn, or are they armour that pays nothing and leaves the combo alone? Grey reads as "not a level brick", so the second may fit.
  4. Do they stay 1 HP at every level, or does the core alone grow with level?
- Round 5: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m117-5 (`plan/mockups-ball/r/117-5-stone-ring.html`). Round 4 with the grey ring in warm stone colours, still unlit and 1 HP; the Grey control is now Stone. Layout, colour A to E and combo X, Y or Z as before.
  - **Stones** (my call), all from Endesga 64 but Taupe:
    - Umber `5d2c28` (default): a dark red-brown, free; the family of level 3's rust walls, so it sits quieter there.
    - Taupe `775d64`: a warm grey-brown, clay `8a4836` and slate `657392` mixed; outside Endesga 64, as the level tints are, so palette.md would need an exception.
    - Sandstone `bf6f4a`: Speed's dim, seen only on the web; the brightest, and nearest the explosive brick's orange-red.
    - Plum `3b1443`: the boss's inner square, otherwise free; the darkest, close to the base's own violet, so the ring reads as part of the backdrop.
    - Shale `134c4c`: a dark teal, the player's old cyan dim, free since 097.
  - **Level** (new): the play screen on each level's tint (Columns violet, Pairs sea, Checkerboard rust), since a brown ring sits differently on each.
  - **Stones sheet** (new, under Kinds): every stone on all three tints, the ring opened, beside a plain and an explosive brick.
- Round 5 questions (round 4's 1, 3 and 4 and the earlier ones still open):
  1. Which stone: Umber, Taupe, Sandstone, Plum or Shale? Or none, and a different direction?
  2. If Taupe: is an off-palette neutral fine (it would go under Neutrals in palette.md), or keep to Endesga 64?
  3. If Sandstone: does it sit too close to the explosive brick?
- Round 6: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m117-6 (`plan/mockups-ball/r/117-6-gold-icon.html`). The gold icon, in gold `ffc825`, lit, drawn from squares like the key:
  - **Icons** (my call): Ingot (a bar seen from the side, 8 × 4 units), Stack (three bars, two under one), Nugget (a lumpy cluster), Gem (round 2's gem shape in gold), Block (an upright gold square: the coin is a turned amber one), Core (a square inside a square ring) and Vault (the Vault itself in little: a gold square in 8 magenta ones). Sized so each is about as tall as the key in the top bar.
  - **Icons sheet:** each one large, then at the top bar's size held (24) and at 0 (dimmed to secondary text, as the keys are).
  - **Side by side:** every icon in each place at once: the top bar's right end (gold, keys, coins) at 1:1, the Arena Size card's price when it can be paid, the Vault Rate card's price when it can't, and the Summary's "+3" and balance.
  - **Count** control: Gold (the number in lit gold) or Primary (primary text, the way the keys' count is drawn; the default). Gold text sits right beside the coins' amber, so Primary leaves the icon alone to carry the colour.
  - **Play** is live with the answers so far: Vaults of a 1 HP gold core in its 8 squares plus 0 to 4 more touching them, all 1 HP plain magenta (the ring is a level brick in colour only). The core leaves the combo alone and pays 1 gold, which pops out, flies to its counter left of the keys and lands with a swell and gold squares. Not seen in a browser this round: Chrome didn't respond, and only the script's syntax was checked.
  - **Upgrades:** gold's category in gold (answer 12); Arena Size and Vault Rate priced in gold, and the Vault's unlock in coins (answers 10 and 11, drawn as the planner reads them).
- Round 6 questions:
  1. Which icon: Ingot, Stack, Nugget, Gem, Block, Core or Vault?
  2. Should the count be gold or primary text?
  3. Should the icon's size or detail change (a bigger icon than the key, a two-tone ingot with a lighter top face)?
  4. Vault and Core echo the brick, so they could also serve as the Vault upgrade's node icon. Should the node icon and the currency icon be the same?
