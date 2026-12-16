---
id: 117
title: Mockup of the brick that pays a third resource
status: running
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
