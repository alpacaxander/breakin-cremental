# Demo release

What is left before the demo goes to people who have never seen it. The loop is complete and has been played by hand; it is good enough to show and will keep being tweaked. Nothing here is built unless it says so.

The numbers are fixed ids: refer to an item by its number, and don't renumber when one is done or dropped. Tick the box when an item is done.

## Decide first

These two change what the rest of the list means.

- [ ] **1. Where it is released.** itch.io (free, no review, a web build is possible) or a Steam demo (the audience `design.md` names, but it needs a store page, the fee and a review of some days). itch.io first is the cheaper way to get strangers playing.
- [ ] **2. What the demo asks of the player at the end.** A wishlist, a feedback form, a Discord, or nothing. Items 8 and 10 need the link.

## Must have

Without these a stranger can't get the game, can't work it, or leaves with nothing to do.

### A build

- [ ] **3. Export presets.** There is no `export_presets.cfg`. Windows and Linux at least. Include the Godot licence text and the fonts' `OFL.txt` files (they are in `assets/fonts/`), which both licences require of a distributed build.
- [ ] **4. Check the release export.** A release build has no Admin panel (`Main` adds it only when `OS.is_debug_build()`). Confirm it in the exported game, and that it starts with no errors.
- [ ] **23. Export settings that hide the source.** None of these stops a decompiler (GDRE Tools gets the project back from any `.pck`); they only stop casual reading.
  - Script export mode "Compressed binary tokens": strips every comment; names stay readable.
  - "Convert text resources to binary" on: `data/` and the levels are no longer plain text. `Kinds` and `Progress` find files by listing a folder and checking for `.tres` (`src/kinds/kinds.gd`, `src/autoload/progress.gd`); check that every kind and upgrade loads in the export.
  - Exclude `tests/*`, `docs/*` and `src/debug/*`: the bot and the phase table spell out the formulas. `src/main.gd` names `Admin` directly, so a release build with `src/debug/` left out fails to parse; load the script by path inside the `OS.is_debug_build()` check first.
- [ ] **5. Icon, window title and a version.** The project has no icon. Show the version on the main menu: the demo will be tweaked after release, and a report without a version can't be placed.
- [ ] **6. Fullscreen.** Settings has the CRT, reduce flashing and two volumes. Add a fullscreen toggle (and Alt+Enter), and decide which the game starts in.
- [ ] **7. Reset the save.** A button in Settings, with a confirmation. Today the only way is the Admin panel or deleting the file.

### An ending

- [ ] **8. End of the demo.** After level 3's first clear the Summary keeps Retry and says nothing more. Add a screen, shown once: the demo is over, thank you, the link from item 2, and that the player can keep playing (about a third of the web is still unbought at that point). The save already knows the game is won (`unlocked` is one past the last level).

### Teaching the game

- [x] **9. Onboarding, priority 1.** Items O1 to O5 under "Onboarding" below. Built (`src/autoload/hints.gd`); nobody has seen them in motion.

### Hearing back

- [ ] **10. A feedback link.** On the main menu and on the end screen. The demo exists to answer whether placement and combos are fun; this is how the answer arrives.
- [ ] **11. Watch three to five people play.** People who have not seen it, with nobody explaining. Note where each one stops, and what they never find. This decides which of the priority 2 onboarding items are needed; do it before building them.

### Another machine

- [ ] **12. Run it somewhere else.** On a machine without the dev shell, on integrated graphics (bloom, HDR 2D and the CRT all cost), at 1080p, at a 16:10 size and on a high refresh rate monitor. Level 3's worst burst is more than 80 bricks at once; check the frame rate there.

### Yours

- [ ] **13. Level 3.** Checkerboard is tuned by the bot only: the target (12,000), its 25 painted Gold Bricks, its 4 s steps, and `COMBO_TOP` (160), which the best combos pass. Tune it by hand, in your own time, then rerun the bot's campaigns so the docs can be corrected.

## Should have

The demo works without these, and is noticeably worse.

- [x] **14. Onboarding, priority 2.** Items O6 to O12, less whatever item 11 shows nobody needs. All built; item 11 decides which stay.
- [ ] **15. Music.** One piece per level in stems, with heat layers and cash-out payoffs (see audio.md), heard only in the browser demo. Listen to it in the game. Check the default volumes (0.5 and 0.5) on speakers and on headphones.
- [ ] **16. Saves across tweaks.** The numbers and the web will change after release. Decide what a player's save is owed: today a file from an older version is upgraded step by step, and an unreadable or newer one is set aside. A web node that is renamed or removed needs a rule (the version 1 upgrade refunds as coins; the same would do).
- [ ] **17. A store page.** A cover image, four or five screenshots (`tests/run.sh shots` takes them from the real game), a short clip of a big combo with the bloom up, and three sentences. The game's name on the menu ("CREMENTAL") and in the project ("BreakIn cremental") should match what the page calls it.
- [ ] **18. Web build**, if item 1 is itch.io. Check that bloom, HDR 2D and the CRT look the same in the web renderer, and that the synthesised audio starts (browsers hold audio until the first click).
- [ ] **19. Credits.** One screen or a few lines in Settings: you, Godot, the three fonts, Endesga 64.

## Later

Worth doing, not for the first release.

- [ ] **20. A play log.** A local file of rounds per level, nodes bought and first clears, that a tester can send, to set real players beside the bot's 3, 11 and 20 rounds.
- [ ] **21. A Mac build.** It needs signing and notarising to open without a warning.
- [ ] **22. Steam Deck.** 1280 × 800 and a paddle on a stick or the touchpad.

## Not for the demo

Gamepad support, key rebinding, localisation, achievements, cloud saves, more levels, a prestige layer. None of them helps answer whether the game is fun.

## Onboarding

### What the game already says

Always on, in small secondary text:

- **Setup:** "Drag items onto the board, then press Start", with the keys that turn and remove an item, or "Press Start, or Space, to begin" when the tray is empty.
- **Waiting to launch:** "Click, or press Space, to launch the ball" and how to move the paddle; once an ability is owned, how to pick one.
- **Play:** the score against the target ("12 / 40"), and a legend of the bricks on the board.
- **Summary:** why the round ended, "Score 12 of 40" or "Level 2 unlocked".
- **Upgrade screen:** "Right click an owned node to undo it"; in the detail panel, what an upgrade does, "Buy a node next to it first", "Costs 1 key, no coins" and the undo notes; in the level panel, "First clear pays 1 key" and "Clear level 1 first".

So the controls are covered. What is missing is the goal, the loop, and a few mechanics that do nothing unless the player knows to act.

### Rules for every hint

- It shows once, at the moment it is about, and goes when the player does the thing. What has been seen is kept in the save, so a reset brings the hints back.
- It never stops the round and never takes a click to dismiss.
- It goes in a place that exists: the hint line under the HUD, a line on the Summary, a pulse on a control. No new panels.
- One at a time. If two are due, the later one waits for the next round.

### Priority 1: without these a new player is stuck or misreads the game

- **O1. The goal.** Nothing says before the first round what clearing a level takes, and a Breakout player assumes it is breaking every brick. In level 1's first Setup, name it: "Score 40 to clear the level". On a Summary that falls short, make "Score 12 of 40" bigger than a hint line, or a bar.
- **O2. Losing is the plan.** After the first round that doesn't clear: "You keep the coins. Spend them in Upgrades", and make Upgrades the first button rather than Retry while the player can afford a node. A player who retries six times with nothing bought has not found the game.
- **O3. The first purchase.** The first time the upgrade screen opens, pulse the seed node and its Buy button. After the first purchase, one line: "Buying a node opens the ones next to it". Then pulse Play Level once, since nothing else points back to the level.
- **O4. The first item to place.** The first Setup with an item in the tray: pulse the tray slot until the item has been dragged out. Placement is the pitch, and today its only prompt is a hint line in small grey type. A player who presses Start with a full tray gets the hint again, once, in the next Setup.
- **O5. Hints that can be read.** The hint lines are 14 px secondary text under the CRT. For the first three rounds, or until the action has been done once, show the line that matters in primary text.

### Priority 2: once each, at the moment a mechanic first appears

- **O6. Catch the drop.** The first drop to fall: a label that travels with it, "Catch it". A missed drop is a mechanic that silently did nothing, and the upgrade's text is by then a screen away.
- **O7. Fire the charge.** The first charge held: the ability hint is already there; show it in primary text this once and name what it carries ("Click to fire it with Zap").
- **O8. The combo.** The first round after Combo is bought: "Keep hitting bricks to hold the combo. It multiplies every point." The counter and the multiplier are on the HUD, but nothing says the window closes.
- **O9. The key.** A first clear pays a key and the Summary doesn't mention it. Show "+1 key" there, and on the next visit to the upgrade screen pulse the key nodes once.
- **O10. A lost ball still pays.** The first "BALL LOST" Summary: "Everything you hit still pays". It can share O2's line when both fall on the same round.
- **O11. Leaving a round pays nothing.** On the pause panel, always: a line under Retry and Upgrades. Not a tutorial, but the one rule here that costs the player coins if it is learned late.
- **O12. The web moves.** The upgrade screen's bar says how to undo. Add how to look around: "Drag to pan, wheel to zoom", until the player has done either. Check first whether the opening view shows the whole web; if it does, this one can go.

### Priority 3: quiet, and only on request

- **O13. A controls list.** A static page in Settings and on the pause panel. Nobody sees it who doesn't ask.
- **O14. A nudge when stuck.** Three rounds in a row on one level with nothing bought and a node affordable: repeat O2's line once.
- **O15. How long it is.** On the main menu or the store page: three levels, about 35 minutes.

### The cut line

Below this, a hint costs more attention than it returns. A round is 20 seconds; anything that takes reading during one is lost, and anything that stops one breaks the thing the demo is testing.

- **A scripted tutorial level**, or steps that lock input until the player does as told. Level 1 is 40 points and about three rounds; it is the tutorial.
- **Pop-ups that pause the round** to explain what just happened.
- **A tour of the HUD.** Time, combo, coins and score are labelled.
- **An explainer for each of the thirteen kinds** as it first appears. The legend names what is on the board, and an upgrade's text says what it does at the moment it is bought.
- **Placement advice**: ghost outlines, suggested layouts, "try a Booster here". Finding the layout is the game.
- **The coin and combo arithmetic.** The Summary's rows show what paid; the formula is still an open question.
- **Physics notes**: bounce angles off the paddle, what ends a boost, the boost cap. They are felt in a few rounds.
- **Animated previews** of each upgrade in the detail panel. Good, and a lot of work for 39 upgrades; a later build.
- **A codex or help screen** listing every brick, item and ability.
- **Tips on the Summary or between rounds**, and any hint that repeats after it has been acted on.
