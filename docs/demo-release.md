# Demo release

What is left before the demo goes to people who have never seen it. The loop is complete and has been played by hand; it is good enough to show and will keep being tweaked. Nothing here is built unless it says so.

The numbers are fixed ids: refer to an item by its number, and don't renumber when one is done or dropped. Tick the box when an item is done.

## Decide first

These two change what the rest of the list means.

- [ ] **1. Where it is released.** itch.io (free, no review, a web build is possible) or a Steam demo (the audience `design.md` names, but it needs a store page, the fee and a review of some days). itch.io first is the cheaper way to get strangers playing.
- [ ] **2. What the demo asks of the player at the end.** A wishlist, a feedback form, a Discord, or nothing. Items 8 and 10 need the link.

## Waiting on a human

What the build left for a person, gathered when the release branches merged (2026-12-03). Everything above it that is ticked was built and checked by tests and screenshots only. Delete a line when it is done.

### Defaults chosen for you

- The game starts windowed (6); fullscreen is the Settings toggle or Alt+Enter, kept in settings.cfg.
- `WISHLIST_URL` and `FEEDBACK_URL` in `src/ui/links.gd` are empty, so both buttons are hidden on the menu and the end screen (2, 8, 10).
- `MADE_BY` in `src/menu/credits.gd` is the placeholder `YOUR NAME` (19).
- The game is "Bust the Brick" on the menu (the logo), in the window title and in the Windows build; the save folder keeps its old name, `breakin-cremental`, so older saves still load. No trademark check has been done (17).
- The .pck ships beside the binary, not embedded, and the Windows .exe is unsigned, with Godot's default icon (3).
- Under Reduce flashing, shake is halved, not off.
- The boot splash shows icon.png on Godot's default background: `tests/cases/layers.gd` keeps colours out of project.godot (5).

### Decide

- Items 1 and 2, which the links above wait on.
- Whether a renamed or removed node refunding at today's price, and a removed upgrade at its `Progress.GONE` prices, is what a save is owed; a changed price on a node that still exists refunds nothing (16).
- A name from `docs/business/store-kit.md` section 5, then a full trademark clearance search, since the doc's was only a knockout check; and whether a rename also changes `config/custom_user_dir_name`, which leaves existing saves behind (17).
- One of the three short descriptions in `docs/business/store-kit.md` section 1, and the seven tags and their order (17).
- Which festivals to apply to (Journiarc's itch.io showcase closes Dec 15, 2026, MGN Feb 28, 2027, Monochropoly Mar 2, 2027); most need a public Steam page first. Set a reminder for the 2027 An Event About Incrementals, Short Games Showcase and Tiny Teams.
- The demo's length (O15): this list says 35 minutes, the store kit 30, the bot ~20 rounds (about 25 minutes, measured on the old 20 s rounds, before the redesign). Time a fresh save by hand.
- .pck beside the binary or embedded (`binary_format/embed_pck`; antivirus tools flag some embedded ones), and whether an unsigned Windows .exe is acceptable (SmartScreen warns) (3).
- Whether `build/<platform>/licences/` (the engine's notices and three OFL files) covers what the storefront needs, or a README should point to it (3).
- Whether the credits should list every Godot component and licence (about 77 KB, the safe choice) (19).
- Whether the menu's Wishlist/Feedback row stays below Exit, or Exit comes last (10).
- What Exit does on the web build: hide it, or leave it doing nothing (18).
- Whether the end screen gets its own music or a quieter mix; today it keeps the Summary's (8).
- Whether halved shake under Reduce flashing is enough, or shake should go to zero.
- Which store media to use, from `docs/business/media/README.md`; whether to delete the first 720p batch beside it, which `screenshots/` and `raw/cash_out_l3.mp4` supersede (`5_level1_early.png` is too sparse) (27).
- The trailers' end card says FREE DEMO and WISHLIST ON STEAM, hard-coded in `tests/media/trailers.sh`: change it if item 1 picks itch.io (27).

### Look and listen

- Play level 3 to its first clear: the end screen shows once, after the Summary's count-up, and Keep Playing goes to the hub. Read its wording (8).
- The main menu with the links set: the Version label (x 64, y 656) beside the Wishlist/Feedback row (y 600 to 656) was never in one screenshot (`tests/run.sh shots menu`) (5, 10).
- The reset confirmation's wording ("Erase coins, upgrades and levels?", ERASE, KEEP), and that the onboarding hints come back after a reset (7).
- The credits' text and scrolling with the wheel and the arrow keys (19).
- The store media (`docs/business/media/README.md`), above all the audio, which nobody has heard: the masters carry the game's music, and the trailers lay the stems over it at 0.45, so the two can clash in tempo and key (a music-off knob on the clip harness and a re-record would fix it). The verticals' sound and their 0.5 s fade (27).
- The trailers' caption band (Silkscreen on a `0e071b` band over the HUD legend) has a visible edge; and the main trailer's COLUMNS shot is a near-empty board, a step down before PAIRS and CHECKERBOARD (27).
- `raw/ability_pick.mp4` is busy: the Blast's hit is hard to tell from the other orange hits (recorded while abilities were orange; they are lemon now, so remake it). `raw/level_columns.mp4` is calm (two or three balls), `raw/black_hole_release.mp4` has few bricks left, and its HUD coins read 284 then 264 in two frames, not looked into (27).
- The GIFs use 64 colours and no dither to stay under 5 MB (the CRT grain changes every pixel); check the banding. `video/loop_6s.mp4` crossfades its seam, so the HUD numbers blend there (27).
- `vertical_3.mp4`'s CTA (y 1720) sits near TikTok's and Reels' caption area (27).
- The music and cues in the game, at the default volumes, on speakers and headphones (15). The clip's mix peaks at 0 dB, so stacked cues may clip.
- The web build in a real browser (`tests/run.sh export web`, serve `build/web/`): music after the first click, clean cues with no gaps or crackle, colours (the Compatibility `to_srgb` branch in `assets/shaders/crt.gdshader`), and bloom at `GLOW_COMPAT` 4, whose menu, hub and coin halos are about a third as strong as desktop's and whose ball halo is mostly gone (18).
- The play log's lines from real play, including a round left from the pause panel and counts across sessions; and a save from an older build loaded after a web change, to see the refunds (16, 20).
- The newer mechanics, the effects in motion and the hints, as CLAUDE.md lists (9, 14).

### Other machines

- Windows: run `build/windows/breakin-cremental.exe` with its .pck: no error dialog, the backtick opens no Admin panel, the save lands in `%APPDATA%\breakin-cremental`, and playlog.jsonl appears beside it (3, 4, 20).
- Linux off NixOS: run `build/linux/breakin-cremental.x86_64` in a window: bloom, HDR 2D and CRT as in the editor, sound and music play (3, 12).
- Fullscreen on real desktops: the toggle and Alt+Enter on Windows and Linux (X11 and Wayland), that Alt+Enter presses no button, and that it is restored on the next launch (6).
- The icon at 16 and 32 px in the taskbar, title bar and Alt+Tab, and the boot splash (5).
- The Credits panel in the exported release build, which reads the engine's notices at runtime (19).
- The web build in Chrome, Firefox and Safari, resized and fullscreen; only SwiftShader was tried, at about 13 fps (18).
- The web build uploaded to itch.io as HTML5 with SharedArrayBuffer off: it boots in the iframe, takes focus, and keeps its save across reloads (1, 18).
- Integrated graphics, 1080p, 16:10, a high refresh rate (12).

### Fill in

- `WISHLIST_URL` and `FEEDBACK_URL` in `src/ui/links.gd`, once item 2 is decided; check each opens in the system browser on Windows and Linux (10).
- `MADE_BY` in `src/menu/credits.gd` (19).
- The privacy policy in `docs/business/store-kit.md`: match what ships (the play log, the feedback link, Steam Cloud), the contact address and date, a public URL, and a read by someone qualified (17).
- The cover image and the three sentences (17).
- The full game's price, level count, node count and length in the About text and the launch email (17).
- Before emailing a channel from `docs/business/store-kit.md`: still active, its business address, its fit video watched, and the [first name] and [video title] slots (17). The channel list, counts, dates and links were read once and not checked at their source.
- A version number in the Windows preset, and the icon in `application/icon` (3, 5).
- A button in Settings that opens the user folder (`OS.shell_open(ProjectSettings.globalize_path("user://"))`), so a tester can find playlog.jsonl (20).

### Bugs and loose ends

- The `l3_cleared_final` shot (`tests/shots/play_level.gd`) shows the Summary's COINS total at 0 while its rows add up to about 1,188: likely the count-up has not started by its 130-frame wait, now that the Summary waits for the cash-out. Lengthen the wait if the frame should show the total.
- The exported `global_script_class_cache.cfg` names `Admin` and `Phases` with paths into the left-out `src/debug/`. Harmless now; a release script naming either would fail (23).
- Nothing checks the web build automatically; headless Chrome is not in the flake (18).
- Recording a clip with the movie maker logs leaked ObjectDB instances and resources in use at exit (the audio streams still playing); a plain run does not. `tests/run.sh clip` lets that error through (17).
- A window put into or out of fullscreen by the window manager is not synced back into Settings (6).
- The end screen also shows for a save won before this build, on the next Summary exit of any level, once (8).
- A round cut short by closing the window is not logged, the log is never trimmed, and a reset save keeps its round counts (20).
- Shells opened before the export merge need to re-enter `nix develop` for `GODOT_EXPORT_TEMPLATES`. python3 is not in the dev shell; ffmpeg is, so a shell opened before the media merge needs re-entering too (`tests/media/*.sh` fall back to `nix shell nixpkgs#ffmpeg`).

## Must have

Without these a stranger can't get the game, can't work it, or leaves with nothing to do.

### A build

- [x] **3. Export presets.** Windows and Linux at least. Include the Godot licence text and the fonts' `OFL.txt` files (they are in `assets/fonts/`), which both licences require of a distributed build. Built (`export_presets.cfg`, `tests/run.sh export`, `licences/godot.gd`); nobody has run the Windows build, or the Linux one outside NixOS.
- [x] **4. Check the release export.** A release build has no Admin panel (`Main` adds it only when `OS.is_debug_build()`). Confirm it in the exported game, and that it starts with no errors. Built (`tests/export.gd`, run by `tests/run.sh export linux`: every kind and upgrade loads, no `src/debug/`, no Admin); headless on Linux only.
- [x] **23. Export settings that hide the source.** None of these stops a decompiler (GDRE Tools gets the project back from any `.pck`); they only stop casual reading. Built (`export_presets.cfg`; `Main` loads admin.gd by path); the class cache still names `Admin` and `Phases`, harmless unless a release script names them.
  - Script export mode "Compressed binary tokens": strips every comment; names stay readable.
  - "Convert text resources to binary" on: `data/` and the levels are no longer plain text. `Kinds` and `Progress` find files by listing a folder and checking for `.tres` (`src/kinds/kinds.gd`, `src/autoload/progress.gd`); check that every kind and upgrade loads in the export.
  - Exclude `tests/*`, `docs/*` and `src/debug/*`: the bot and the phase table spell out the formulas. `src/main.gd` names `Admin` directly, so a release build with `src/debug/` left out fails to parse; load the script by path inside the `OS.is_debug_build()` check first.
- [x] **5. Icon, window title and a version.** Show the version on the main menu: the demo will be tweaked after release, and a report without a version can't be placed. Built (`icon.svg`, `icon.png` for the boot splash, version 0.1.0 on the main menu); nobody has seen the icon at 16 and 32 px in a real taskbar, and the Windows .exe still has the default icon.
- [x] **6. Fullscreen.** Settings has the CRT, reduce flashing and two volumes. Add a fullscreen toggle (and Alt+Enter), and decide which the game starts in. Built (`src/autoload/settings.gd`, Alt+Enter in `Main._input`); it starts windowed. Not tried on a real desktop.
- [x] **7. Reset the save.** A button in Settings, with a confirmation. Today the only way is the Admin panel or deleting the file. Built (`src/menu/settings.gd`, KEEP and ERASE); check on a real play-through that the hints come back.

### An ending

- [x] **8. End of the demo.** After level 3's first clear the Summary keeps Retry and says nothing more. Add a screen, shown once: the demo is over, thank you, the link from item 2, and that the player can keep playing (about a third of the web is still unbought at that point). The save already knows the game is won (`unlocked` is one past the last level). Built (`src/menu/end.tscn`); seen only in screenshots, and its links stay hidden until item 2 fills them in.

### Teaching the game

- [x] **9. Onboarding, priority 1.** Items O1 to O5 under "Onboarding" below. Built (the hint table at the top of `src/autoload/hints.gd`); O4 went with Setup. Nobody has seen them in motion.

### Hearing back

- [x] **10. A feedback link.** On the main menu and on the end screen. The demo exists to answer whether chain reactions and combos are fun; this is how the answer arrives. Built (`src/ui/links.gd`); the URLs are empty, so the buttons are hidden until item 2 gives them.
- [ ] **11. Watch three to five people play.** People who have not seen it, with nobody explaining. Note where each one stops, and what they never find. This decides which of the priority 2 onboarding items are needed; do it before building them.
- [ ] **24. Fill in the links and the name in the credits.** Items 8, 10 and 19 are built but wait on three values: `FEEDBACK_URL` and `WISHLIST_URL` in `src/ui/links.gd` and `MADE_BY` in `src/menu/credits.gd`. The feedback link needs a form somewhere (a Google Form, the itch.io page's comments or a Discord), minutes of work; the wishlist link needs the Steam page (item 1, and the paperwork in `docs/business/release-and-marketing.md`), weeks. Until the Steam page exists, ship with only the feedback link. Check each link opens in the system browser on Windows and Linux.

### Another machine

- [ ] **25. Pre-check the builds here.** Before item 12 needs another computer: run the Windows export under Wine and the Linux export in a plain distro container (Ubuntu, no Nix), each under xvfb. That catches a missing file, a crash on start, a save landing in the wrong folder or an Admin panel in a release build. Both still render in software, so the look and the frame rate stay item 12's.
- [ ] **12. Run it somewhere else.** On a machine without the dev shell, on integrated graphics (bloom, HDR 2D and the CRT all cost), at 1080p, at a 16:10 size and on a high refresh rate monitor. Level 3's worst burst is more than 80 bricks at once; check the frame rate there.

### Yours

- [ ] **13. Level 3.** Checkerboard is tuned by arithmetic only, not yet measured since the redesign: its boss (150 HP, a lump sum of 18,000), its advance (a column every 0.8 s), its painted Gold Bricks, and `COMBO_TOP` (160), which the best combos pass. Tune it by hand, in your own time, then rerun the bot's campaigns so the docs can be corrected.

## Should have

The demo works without these, and is noticeably worse.

- [x] **14. Onboarding, priority 2.** Items O6 to O12, less whatever item 11 shows nobody needs. All built but O12, which went with the hub's text hints; item 11 decides which stay.
- [ ] **15. Music.** One piece per level in stems, with heat layers and cash-out payoffs (see audio.md), heard only in the browser demo. Listen to it in the game. Check the default volumes (0.5 and 0.5) on speakers and on headphones.
- [x] **16. Saves across tweaks.** The numbers and the web will change after release. Decide what a player's save is owed: today a file from an older version is upgraded step by step, and an unreadable or newer one is set aside. A web node that is renamed or removed needs a rule (the version 1 upgrade refunds as coins; the same would do). Built (the refund rule in `src/autoload/progress.gd`: a dropped node refunds at today's price, a removed upgrade at its `Progress.GONE` prices); tested headless only. Whoever removes an upgrade adds its prices to `GONE`.
- [ ] **17. A store page.** A cover image, four or five screenshots (`tests/run.sh shots` takes them from the real game), a short clip of a big combo with the bloom up, and three sentences. The game's name on the menu and in the project ("Bust the Brick") should match what the page calls it. Partly built: drafts in `docs/business/store-kit.md`; screenshots, clips, trailers and capsules in `docs/business/media/` (item 27). The three sentences and the name are still to do, and the cover waits on the name.
- [ ] **26. Check the store kit and clear the name.** `docs/business/store-kit.md` is research read once: recheck the channels (active, subscriber counts, the fit videos), the festival dates and form links, and the name knockout checks at their sources, then mark what changed. The name still needs a full trademark clearance search and an attorney's opinion before any public page (`docs/business/release-and-marketing.md`); the knockout check is not that.
- [ ] **27. Review the store media and expand it.** Real play by the bot's good player, bloom and CRT on, the best frame picked by eye. Built, every piece listed with its command in `docs/business/media/README.md`: 31 recorded masters (`tests/run.sh clip <name>`, one file each in `tests/clips/`; git-ignored in `raw/`), three trailers, four verticals, a loop and the fast web fill (`tests/media/trailers.sh`, `tests/media/shorts.sh`; git-ignored in `video/`), six GIFs, ten 1080p screenshots (`tests/run.sh shots store_hd`), and the icon sizes, .ico, emoji, palette sheet, 4K frames, library hero and six capsules with their title zones (`tests/media/brand.sh`). No asset shows the placeholder name. Waits on the name: the capsules' and verticals' titles and the trailers' end cards (one `TITLE=` command each, README), the library logo and the cover. Waits on a GPU: everything was rendered with llvmpipe, so re-record and re-cut it all (README, last section) before anything goes public. It also all shows the game before the redesign (Setup, placed items, the timer, the footer), so the clips' scripts in `tests/clips/` need redoing for the advancing field and the boss before the re-record. Nobody has watched or heard any of it (see Look and listen).
- [x] **18. Web build**, if item 1 is itch.io. Check that bloom, HDR 2D and the CRT look the same in the web renderer, and that the synthesised audio starts (browsers hold audio until the first click). Built (`tests/run.sh export web`, single-threaded); checked only in headless Chrome. Its bloom is weaker than desktop's (`GLOW_COMPAT` in `src/main.gd`) and nobody has heard its audio.
- [x] **19. Credits.** One screen or a few lines in Settings: you, Godot, the three fonts, Endesga 64. Built (`src/menu/credits.gd`, in Settings); "Made by" is still the placeholder `YOUR NAME`.

## Later

Worth doing, not for the first release.

- [x] **20. A play log.** A local file of rounds per level, nodes bought and first clears, that a tester can send, to set real players beside the bot's rounds per level (3, 11 and 20 before the redesign; not measured since). Built (`src/level/play_log.gd`, `user://playlog.jsonl`, see devtools.md); tested in state.gd only, never read from real play.
- [ ] **21. A Mac build.** It needs signing and notarising to open without a warning.
- [ ] **22. Steam Deck.** 1280 × 800 and a paddle on a stick or the touchpad.

## Not for the demo

Gamepad support, key rebinding, localisation, achievements, cloud saves, more levels, a prestige layer. None of them helps answer whether the game is fun.

## Onboarding

### What the game already says

Always on, in small secondary text:

- **Waiting to launch:** in the top bar's middle, "Click, or press Space, to launch the ball" and how to move the paddle.
- **Play:** no labels. The top bar holds the combo, the keys and the coins; the boss's HP shows only as the hole in it.
- **Summary:** why the round ended (LEVEL CLEARED, LINE CROSSED or BALL LOST), the boss's HP left on a loss, "Boss defeated" or "Level 2 unlocked" on a clear.
- **Pause panel:** that leaving a round pays nothing (O11).
- **Upgrade screen:** no text hints. A node's card, while the pointer is on it, says what the upgrade does and costs; a key node is framed, and a locked level shows a padlock in the level dialog.

So the controls are covered. What is missing is the goal, the loop, and a few mechanics that do nothing unless the player knows to act.

### Rules for every hint

- It shows once, at the moment it is about, and goes when the player does the thing. What has been seen is kept in the save, so a reset brings the hints back.
- It never stops the round and never takes a click to dismiss.
- It goes in a place that exists: the hint line in the top bar, a label in the arena, a line on the Summary, a pulse on a control. No new panels.
- One at a time. If two are due, the later one waits for the next round.

### Priority 1: without these a new player is stuck or misreads the game

- **O1. The goal.** Nothing says before the first round what clearing a level takes, and a Breakout player assumes it is breaking every brick. As level 1's first round waits on its launch, the hint line says "Defeat the boss to clear the level", ahead of the launch line.
- **O2. Losing is the plan.** After the first round that doesn't clear: "You keep the coins. Spend them in Upgrades", and make Upgrades the first button rather than Retry while the player can afford a node. A player who retries six times with nothing bought has not found the game.
- **O3. The first purchase.** The first time the upgrade screen can buy the seed node, pulse it. After the first purchase, pulse PLAY until the next purchase or round, since nothing else points back to the level. (The line "Buying a node opens the ones next to it" went with the hub's text hints.)
- **O4. The first item to place.** *Gone with Setup:* nothing is placed.
- **O5. Hints that can be read.** The hint lines are 14 px secondary text under the CRT. For the first three rounds, or until the action has been done once, show the line that matters in primary text.

### Priority 2: once each, at the moment a mechanic first appears

- **O6. Catch the drop.** The first three drops to fall, until one is caught: a label that travels with it, "CATCH IT". A missed drop is a mechanic that silently did nothing, and the upgrade's text is by then a screen away.
- **O7. Fire the power.** The first three powers caught, until one is fired: "CLICK TO FIRE ZAP", naming the queue's next power, above its icon in the queue behind the paddle.
- **O8. The combo.** The first round after Combo is bought: "Keep hitting bricks to hold the combo. It multiplies every point." The counter and the multiplier are on the HUD, but nothing says the window closes.
- **O9. The key.** A first clear pays keys. Its Summary says "Spend keys on a framed node in Upgrades", and the next visit to the upgrade screen that can buy one pulses the key nodes.
- **O10. A lost ball still pays.** The first "BALL LOST" Summary: "Everything you hit still pays". It can share O2's line when both fall on the same round.
- **O11. Leaving a round pays nothing.** On the pause panel, always: a line under Retry and Upgrades. Not a tutorial, but the one rule here that costs the player coins if it is learned late.
- **O12. The web moves.** "Drag to pan, wheel to zoom", until the player had done either. *Cut* with the hub's other text hints: the upgrade screen shows none.

Beside these, the hint line tells Pierce ("The ball goes through bricks with Pierce. It refills at the paddle.") and Catch ("Hold right click or Shift to catch balls. Click to fire them.") before the first round that has them, and the arena shows "CLICK TO FIRE" over caught balls the first three times.

### Priority 3: quiet, and only on request

- **O13. A controls list.** A static page in Settings and on the pause panel. Nobody sees it who doesn't ask.
- **O14. A nudge when stuck.** Three rounds in a row on one level with nothing bought and a node affordable: repeat O2's line once.
- **O15. How long it is.** On the main menu or the store page: three levels, about 35 minutes.

### The cut line

Below this, a hint costs more attention than it returns. A round moves fast and the field keeps coming; anything that takes reading during one is lost, and anything that stops one breaks the thing the demo is testing.

- **A scripted tutorial level**, or steps that lock input until the player does as told. Level 1's boss has 25 HP and is meant to fall in a few rounds; it is the tutorial.
- **Pop-ups that pause the round** to explain what just happened.
- **A tour of the HUD.** The top bar holds only the combo, the keys and the coins.
- **An explainer for each special brick** as it first appears. An upgrade's card says what it does at the moment it is bought.
- **The coin and combo arithmetic.** The Summary's rows show what paid; the formula is still an open question.
- **Physics notes**: bounce angles off the paddle, what ends a boost, the boost cap. They are felt in a few rounds.
- **Animated previews** of each upgrade in its card. Good, and a lot of work for 41 upgrades; a later build.
- **A codex or help screen** listing every brick and power.
- **Tips on the Summary or between rounds**, and any hint that repeats after it has been acted on.
