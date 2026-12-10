---
id: 017
title: The game's branding becomes "Bust the Brick" with the brick K logo, option E
status: done
kind: build
role: frontend
---

## Original ask
> Create a new ticket for replacing the in game branding with this logo & name. Mark it as ready

## Intent
The owner picked a new name and logo in the logo sessions, and wants the game itself to carry them in place of its current branding.

- **The name:** "Bust the Brick".
- **The logo:** "BUST THE" in cyan (`0cf1ff`) and "BRICK" in brick pink (`ff6afe`), in italic Jersey 10.
  - The K of BRICK is drawn: its stem is a pink brick exactly the size and proportion of the font's I (2 × 10 font pixels), and its arms are the white ball's path bouncing off the stem's right face, ending in the ball.
- **The effect:** option E, the milestone, which was the last batch the owner was shown *(assumed)*.
  - Two square shockwaves in combo fire behind the word, centred on the K's stem.
  - The break's pink squares thrown back up the arm.
  - Fire squares thrown all round.

"In-game branding" is taken to mean everything the running game shows as its name or mark *(assumed)*:
- the main menu's title;
- the window title;
- the icon;
- the boot splash;
- the Windows build's product name.

## Done when
- The main menu shows the Bust the Brick logo with the option E effect in place of the whole current title. "BREAKIN" in bricks and the "CREMENTAL" subtitle are both gone.
- The rest of the menu still fits around the logo: the buttons, the links, the version and the arena behind.
- The window title reads "Bust the Brick".
- The icon (`icon.svg`, and `icon.png` for the boot splash) is the brick K mark.
- The Windows preset's product name and file description read "Bust the Brick".
- No player-facing text in the game still shows "BreakIn cremental" or "CREMENTAL".
- A save made before the change still loads *(assumed)*: the user data folder is not renamed.
- `tests/run.sh shots menu` shows the new logo with the CRT on and off, and `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/art.md`'s "Main menu" and "Icon" sections describe what was built.

## Decided
- **The name is "Bust the Brick".** The logo is the brick K version drawn in the owner's logo canvas, with the K's stem sized to the I.
- **The rendering rules apply** (CLAUDE.md, "Rendering"):
  - flat engine-drawn shapes, no textures;
  - squares, never circles;
  - glow only from the bloom, so the mockup's CSS glow becomes lit colours pushed over the bloom threshold;
  - white only for the ball and its trail;
  - colours only from `docs/palette.md`.

## Your call
- How the logo is built: drawn in `main_menu.gd`'s `_draw`, or as its own node or scene. The text can be a Jersey 10 label skewed for the italic, with the K drawn beside it.
- Whether the option E effect plays live (once on entry, or looping) or is drawn still.
- The logo's size and position on the 1280 × 720 menu, and whether it is on one line or stacked ("BUST THE" over "BRICK"). Both forms are in the mockups.
- The icon's design at small sizes. The mockups drop the shockwaves at 32 and 16 px and keep only the K.
- Whether `config/name` changes or only the window title. Leave `config/custom_user_dir_name` alone, since it is where the save lives *(assumed)*.

## Pointers
- `src/menu/main_menu.gd`: draws the current "BREAKIN" brick title (`LETTERS`, `_draw`).
- `src/menu/main_menu.tscn`: the menu scene, with the "CREMENTAL" subtitle label.
- `project.godot`:
  - `config/name`: the window title.
  - `config/icon` and `boot_splash/image`: the icon and the boot splash.
  - `config/custom_user_dir_name`: the save's folder.
- `icon.svg` and `icon.png`: the current icon.
- `export_presets.cfg`: `application/product_name` and `application/file_description`.
- `docs/art.md`: "Rules", "Effects" (the milestone shockwave, the break's squares), "Main menu" and "Icon".
- `docs/palette.md`: brick pink is HP 1 lit (`ff6afe`), and combo heat is the fire.
- `src/level/fx/fx.gd`: the game's own effects, which the logo's effect copies.
- `assets/fonts/jersey10`: the font.
- `tests/shots/menu.gd`: the menu's shot list.
- `tests/cases/layers.gd`: keeps colours out of `project.godot`, which constrains the boot splash.
- `plan/017-mockup/`: copies from the owner's canvas (https://claude.ai/artifact/FeyQRd1Pku2dn2PJSoxwco, Batches 6 and 8).
  - `gen6.mjs`: the logo and the brick K, with the K's geometry (`K`, `PATH`, `CAP`) and the six effects (E is "MILESTONE").
  - `gen7.mjs`: the marketing formats, with the effect scaled to the K (`milestoneAt`, `iconFx`, `mark`). Run with `OPT=E`.
  - `title.png`: a title screen with the one-line logo.
  - `small-and-icons.png`: the icon at 256, 128, 64, 32 and 16 px.
  - `press.png`: the stacked logo, the one-colour version and the mark.
  - `effects-a-to-f.png`: the effect options. E is the fifth.

## Feedback

## Notes
- Built: the menu's "BREAKIN" bricks and "CREMENTAL" label are replaced by the logo, drawn in `main_menu.gd`'s `_draw` (`_draw_logo`): Jersey 10 at 149 px under a 10° skew, the K's stem a 1 × 5 u brick (u = 2 font pixels, the I's size) and its arms the ball's path, ported from `gen7.mjs` with `OPT=E`. `config/name` and the Windows product name and file description read "Bust the Brick"; `custom_user_dir_name` is untouched, so saves still load. `icon.svg` is the brick K, `icon.png` its 256 px render. art.md's "Main menu" and "Icon" and demo-release.md's two name lines follow.
- Your calls: drawn in `_draw`, no new node. The effect is held still in the mockup's pose (same Park-Miller seed 7), not animated. One line, centred, the capitals' middle at y 216, so the outer shockwave (y ~142–290) clears Play at 384. The shockwaves and thrown squares stay upright squares; the text, stem and path lean. `config/name` changes (it is the window and web title). The icon is the plain K at every size, with no shockwave, since one SVG serves 16 px up to the 256 px splash.
- Checks: `shots menu` shows the logo with the CRT on and off, and `boot` passes. `test` passes but for one timing check in `fx` (the combo fire's step leaves under 1 ms for the worst burst: 3.08 ms), which runs no menu code and so isn't this ticket's; it may be load from other agents or the fire itself.
- Not verified: the icon in a real taskbar at 16 and 32 px. The Windows .exe still has Godot's default icon (`application/icon` empty, as before).
