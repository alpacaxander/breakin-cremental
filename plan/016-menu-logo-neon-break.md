---
id: 016
title: The main menu's title becomes the "Brick Must Break" logo, round 17 option 1
status: cancelled
kind: build
role: frontend
---

## Original ask
> Write a ticket to implement round 17 option 1 in game. Require validation from me when done.

Asked whether "CREMENTAL" goes too, and whether the window title and the store media keep the old name for now:
> 1. Yes remove full current title from branding.
> 2. Yes

## Intent
The owner picked round 17 option 1 ("Swap") from the logo mockups and wants it in the game.

The logo has three parts:
- **BRICK MUST:** the main menu's brick-pixel letters, each row in its brick HP colour.
- **BREAK:** all-lit cyan neon tubes, ending in the locked paddle K (slate body, cyan stripe, white ball path).
- **Fire:** the combo fire burning up from under the logo.

The game shows its title only on the main menu, so that is where the logo goes. It replaces the full current title, both "BREAKIN" in bricks and "CREMENTAL" under it. The project name, the window title and the store media keep their current names.

When it's built, the owner wants to see it and approve it before the ticket is closed.

## Done when
- The main menu shows the round 17 option 1 logo in place of the old title, matching the mockup's hero: the layout, the colours, the locked K and the fire.
- The rest of the menu is unchanged and fits around the logo: the buttons, the links, the version and the arena behind.
- `tests/run.sh shots menu` shows the new logo, with the CRT on and off, and `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/art.md`, "Main menu", describes the new title as built.
- The ticket ends in `needs-input`, with the work committed. Its Notes name the commit and the screenshots to look at, so the owner can approve it or ask for changes.

## Decided
- The design is round 17 option 1, "Swap", as drawn. The K of BREAK is the locked paddle K, unchanged.
- The logo replaces the menu's full current title: "BREAKIN" and the "CREMENTAL" subtitle both go.
- The project name (`config/name`), the window title and the store media are not renamed in this ticket.
- The owner reviews it before it is `done`.
- The project's rendering rules apply (CLAUDE.md, "Rendering"):
  - flat engine-drawn shapes, no textures;
  - squares, never circles;
  - glow only from the bloom, so the mockup's CSS glow becomes lit colours pushed over the bloom threshold;
  - white only for the ball and its trail;
  - colours only from `docs/palette.md`.

## Your call
- How the logo is built in Godot: drawn in `main_menu.gd`'s `_draw`, or as its own node or scene.
- Whether the floor fire is the live combo fire, reusing `src/level/fx/fire.gd` and its shader, or a still drawn once.
- The logo's size and position on the 1280 × 720 menu.

## Pointers
- `src/menu/main_menu.gd`: draws the current "BREAKIN" brick title (`LETTERS`, `LOGO_TOP`, `LOGO_CELL`, `LOGO_HP`, `_draw`).
- `src/menu/main_menu.tscn`: the menu scene, with the `Subtitle` label ("CREMENTAL").
- `docs/art.md`: "Rules", "Effects" and "Main menu" (the title's current description).
- `docs/palette.md`: the colours.
- `src/level/fx/fire.gd` and `assets/shaders/fire.gdshader`: the combo fire, which the logo's fire copies.
- `tests/shots/menu.gd`: the menu's shot list.
- The mockup is round 17 option 1, on the "Brick Must Break · neon BREAK" page of the design canvas (https://claude.ai/artifact/M6bLdhNbXTdYREZFSp8Jds). Copies of its files are in `plan/016-mockup/`:
  - `gen.mjs`: the mockup's generator, with the letter grids, tube geometry, sizes and colours;
  - `hero.png`: the primary lockup;
  - `shot.png`: the whole sheet;
  - `heavy-k.mjs`: the locked K's generator.

## Feedback
> Mark that ticket as cancelled.

## Notes
Cancelled by the owner on 2026-12-10, before any work started. The mockup copies in `plan/016-mockup/` are kept.
