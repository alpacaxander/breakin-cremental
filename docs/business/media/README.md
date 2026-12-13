# Store and marketing media

Every asset made for item 27 of `docs/demo-release.md`, how to remake it, and where the placeholder name still lives. All of it is real play (the balance bot's good player, bloom and CRT on, the real Main scene), rendered with llvmpipe under xvfb on a machine with no GPU.

The name is not final. The placeholder name is on no asset; the "Bust the Brick" logo (a candidate) is on the renders and the logo set alone (`render/`, `brand/logo/`). Other assets that will need a title have an empty title zone, filled by running their script again with `TITLE` set.

To browse everything: `node tests/media/gallery.mjs` writes `index.html` here (git-ignored) from the files present and the tables below; open it in a browser.

Run every command from the main checkout's root. `raw/` and `video/` are git-ignored: they exist only in the main checkout and are remade by the scripts. Committed files stay under about 5 MB each.

## Assets

"Title" is whether the asset shows the placeholder name (none do). "Slot" is whether it has an empty title zone waiting.

### Raw clips

Recorded masters in `raw/`: 1920 × 1080, 60 fps, H.264 CRF 16 with AAC, true peak at or under -1 dBTP. They double as creators' B-roll. Each is `tests/clips/<name>.gd`, recorded by `tests/run.sh clip <name>` into `raw/<name>.mp4` (knobs as `name=value`; see the top of `tests/clips.gd`). Ignored, no title, no slot.

| File | What |
|---|---|
| `raw/cash_out_l3.mp4` | 15 s. Level 3 maxed, every item placed, played to the clear, then the Summary |
| `raw/l3_chaos.mp4` | 10 s. Level 3 maxed: dozens of balls, a x49 combo, the board nearly emptied |
| `raw/black_hole_release.mp4` | 5.5 s. Level 1, three Black Holes fill and release in a burst |
| `raw/gold_break.mp4` | 6.5 s. Level 3: two Gold Bricks break, the combo climbs to x46 and cashes out |
| `raw/fresh_l2.mp4` | 10 s. Level 2 with early upgrades, seed 2 (left half of fresh against maxed) |
| `raw/maxed_l2.mp4` | 10 s. Level 2 with every node owned, the same seed and layout (right half) |
| `raw/level_columns.mp4` | 9 s. Level 1 Columns stepping, two or three balls |
| `raw/level_pairs.mp4` | 9 s. Level 2 Pairs sliding while Splitters break in |
| `raw/level_checkerboard.mp4` | 8 s. Level 3 Checkerboard stepping in its stagger |
| `raw/first_clear.mp4` | 9 s. Level 3's first clear, then the Summary with +5 KEYS and the key hint |
| `raw/timer_summary.mp4` | 9.5 s. Level 2: the timer runs out with ~20 balls in play, then the Summary |
| `raw/retry.mp4` | 11.7 s. Level 1 falls short, Retry, a Booster placed, the second round clears |
| `raw/setup_drag.mp4` | 6 s. A Booster dragged from the tray, turned and dropped |
| `raw/setup_brick.mp4` | 5.4 s. A Splitter brick snapping to an empty cell |
| `raw/launch.mp4` | 5.9 s. Start, aim, launch and the opening volley on level 2 |
| `raw/paddle_return.mp4` | 6 s. A fresh paddle races to meet a returning ball |
| `raw/web_buy.mp4` | 6 s. A web node selected and bought; its neighbours appear |
| `raw/web_key.mp4` | 6 s. A key node bought with a key |
| `raw/web_fill.mp4` | 55.7 s. The web filling from a fresh save to all 64 phase-table nodes |
| `raw/ability_pick.mp4` | 9.1 s. A Power Brick charge caught, the pick turned to Blast and fired (the pick is at ~6 s) |
| `raw/pierce.mp4` | 7 s. Pierce drills a tunnel into the checkerboard |
| `raw/catch.mp4` | 8 s. Four balls caught on the paddle, then fired together |
| `raw/cannon.mp4` | 7 s. A Cannon fires piercing shots through a Booster |
| `raw/valve.mp4` | 7 s. Level 1: balls pass two Valves going in and bounce off them coming out |
| `raw/black_hole_hold.mp4` | 7 s. Two Black Holes capture, hold and relaunch balls |
| `raw/wormhole.mp4` | 7 s. A ball taken in one Black Hole comes out of the others |
| `raw/splitter.mp4` | 7 s. A wall of Splitters turns two balls into about twenty |
| `raw/booster.mp4` | 7 s. The volley through two Boosters, long trails |
| `raw/shockwave.mp4` | 7 s. A Blast with Shockwave blows a hole and throws the balls |
| `raw/rear_paddle.mp4` | 7 s. Level 1: the Rear Paddle returns and speeds up balls at the back wall |
| `raw/combo_peak.mp4` | 8 s. Every upgrade maxed: the combo climbs past x33 with every effect lit (no cash-out; `cash_at=150` gives one) |

The main trailer also uses its own masters, `raw/tb_*.mp4`: each `tests/clips/tb_*.gd` is recorded with `tests/run.sh clip <name>`, then `tests/media/beats/b2b.sh` remaps `tb_b2b_one_take` into `tb_b2b_take`, `b4c.sh` wipes `fresh_l2` into `maxed_l2` as `tb_b4c_wipe`, and `ecc.sh render` renders `tests/renders/tb_ecc.gd` into the end card `tb_ecc_card`. Which part of which master plays where is in `tests/media/trailer/main.txt`.

### Edited video

In `video/`, cut from `raw/` by two scripts. Ignored, no title.

| File | What | Remake | Slot |
|---|---|---|---|
| `video/trailer_main.mp4` | 57 s trailer in nine chapters under one music thread: the hook, the loop once, an upgrade spree, before and after, the combo climbing, mechanics, the levels, the climax, end card. Cut from `tests/media/trailer/main.txt`, which addresses every chapter, cut and music change; `trailer_main.tsv` beside it gives where each starts. 99 MB | `tests/media/trailers.sh main` | The end card (`tb_ecc_card`, last 5.9 s) has the placeholder logo rendered in, so re-render it with `tests/media/beats/ecc.sh render` after the rename |
| `video/trailer_teaser.mp4` | 16 s teaser, no captions. 30 MB | `tests/media/trailers.sh teaser` | Same end card, last 3.2 s |
| `video/trailer_gameplay.mp4` | 2:50 of mostly uncut play in the order a player meets it. 117 MB | `tests/media/trailers.sh gameplay` | Same end card, last 6 s |
| `video/vertical_1.mp4` | 1080 × 1920, 12 s: the 34,542-coin cash-out, with a hook line | `tests/media/shorts.sh vertical` | Bottom zone y 1264 to 1920: TITLE at y 1440, CTA at y 1580 |
| `video/vertical_2.mp4` | 1080 × 1920, 10 s: level 3 chaos, x48, 62,016 coins | `tests/media/shorts.sh vertical` | As vertical_1 |
| `video/vertical_3.mp4` | 1080 × 1920, 10 s: level 2 fresh above maxed, same seed | `tests/media/shorts.sh vertical` | Bottom zone y 1548 to 1920: TITLE at y 1620, CTA at y 1720 |
| `video/vertical_4.mp4` | 1080 × 1920, 10.5 s: level 3's first clear, 21,955 coins and +5 keys | `tests/media/shorts.sh vertical` | As vertical_1 |
| `video/loop_6s.mp4` | 6 s silent loop of level 3 chaos; the last second crossfades into the first | `tests/media/shorts.sh loop` | None |
| `video/web_fill_fast.mp4` | 15 s silent: the web filling, 3.72× | `tests/media/shorts.sh web` | None |

### GIFs

In `gif/`, 640 × 360 (fresh_vs_maxed 800 × 261), 20 fps, 64 colours, each under 4.1 MB. Remake: `tests/media/shorts.sh gif`. Committed, no title, no slot.

| File | What |
|---|---|
| `gif/email.gif` | 5 s: the 34,542 cash-out on maxed level 3, for creator emails |
| `gif/web_fill.gif` | 13.9 s: the web filling at 4× |
| `gif/fresh_vs_maxed.gif` | 8 s: level 2 side by side, EARLY UPGRADES and EVERY NODE OWNED |
| `gif/black_hole.gif` | 5.5 s: a Black Hole holds balls, then releases them |
| `gif/splitter.gif` | 6 s: a Splitter fans a ball out against the checkerboard |
| `gif/wormhole.gif` | 5.5 s: balls through a Wormhole pair |

### Screenshots

In `screenshots/`, 1920 × 1080. Remake: `tests/run.sh shots store_hd` (`tests/shots/store_hd.gd`) writes strips to `tests/out/shots/store_hd/`; the frame was picked by eye and copied by hand, and a re-run plays a little differently, so pick again. Committed, no title, no slot.

| File | Frame | What |
|---|---|---|
| `screenshots/01_cash_out.png` | `cash_flight_03` | Lead shot: level 3 maxed, a cash-out flying into COINS |
| `screenshots/02_level3_busy.png` | `l3_busy_06` | Level 3 mid-round, x17, chain lightning |
| `screenshots/03_setup.png` | `setup_l3` | Level 3 Setup with every item placed |
| `screenshots/04_level2_busy.png` | `l2_busy_03` | Level 2 maxed mid-round, x8 |
| `screenshots/05_web_detail.png` | `web_detail` | The web with Black Hole selected and its detail panel |
| `screenshots/06_level1_maxed.png` | `l1_maxed_06` | Level 1 maxed (pairs with 07) |
| `screenshots/07_level1_fresh.png` | `l1_fresh_07` | Level 1 on a fresh save; sparse on purpose, use only beside 06 |
| `screenshots/08_summary.png` | `summary_02` | The Summary after a maxed level 3 round |
| `screenshots/09_web_late.png` | `web_late` | The web late in the game, mostly bought |
| `screenshots/10_end.png` | `end` | The end screen: DEMO COMPLETE, no title |

The first batch beside this file (`1_` to `5_*.png`, `clip.mp4`, `clip.gif`; `tests/run.sh shots store` and the old clip) is 1280 × 720 and superseded by `screenshots/` and `raw/cash_out_l3.mp4`. It shows no title. `5_level1_early.png` is too sparse; 06 and 07 replace it.

### Brand

In `brand/`, made by `tests/media/brand.sh` from the committed 4K frames in seconds; `tests/media/brand.sh render` renders the 4K frames again first (`tests/shots/brand.gd`, minutes). Committed, no title.

| File | What | Slot |
|---|---|---|
| `brand/icon/icon_{16,32,64,128,256,512,1024}.png` | `icon.svg`, the brick K (the logo's stem and the ball's path), point-sampled | None |
| `brand/icon/icon_184.png` | Steam community icon | None |
| `brand/icon/icon.ico` | Windows icon, 16/32/48/256; `application/icon` in `export_presets.cfg` can point at it | None |
| `brand/emoji/{ball,brick,coin,combo,black_hole}.png` | Discord emoji, 128 × 128 | None |
| `brand/palette.png` | Every colour in `docs/palette.md` with hex and meaning (hard-coded in brand.sh) | None |
| `brand/4k/play_l3_early.png` | 3840 × 2160, level 3 early, no text in the arena: source of the hero and wide capsules | None |
| `brand/4k/play_l3_busy.png` | 3840 × 2160, level 3 at x29: source of the tall capsules | None |
| `brand/4k/web.png`, `brand/4k/setup_l3.png` | 3840 × 2160, the web mostly bought and level 3 Setup | None |
| `brand/capsule/library_hero_3840x1240.png` | Steam library hero; the logo goes over it, so no title in it | None (the logo is its own asset) |
| `brand/capsule/header_920x430.png` | Steam header capsule | x 40, y 115, 400 × 200 |
| `brand/capsule/small_462x174.png` | Steam small capsule | x 16, y 32, 430 × 110 |
| `brand/capsule/main_1232x706.png` | Steam main capsule | x 60, y 220, 560 × 266 |
| `brand/capsule/vertical_748x896.png` | Steam vertical capsule | x 54, y 640, 640 × 220 |
| `brand/capsule/library_600x900.png` | Steam library capsule | x 40, y 650, 520 × 210 |
| `brand/capsule/itch_cover_630x500.png` | itch.io cover | x 40, y 360, 550 × 120 |
| `brand/capsule/*_zone.png` | Each capsule with its title zone outlined and labelled: the brief for a capsule artist | The outline is the slot |
| `brand/logo/{header_920x430,small_462x174,main_1232x706,itch_cover_630x500}.png` | The capsules with the one-line logo over a soft base-colour shadow, in its own box (wider than the title zone) | The logo is in |
| `brand/logo/{vertical_748x896,library_600x900}.png` | The tall capsules with the stacked logo | The logo is in |
| `brand/logo/library_logo_1280x720.png` | Steam library logo: the logo, transparent, 1280 wide, laid over the library hero | Is the logo |
| `brand/logo/avatar_1000.png` | The mark on the base colour, inside the circle platforms crop avatars to (X, Bluesky, YouTube, Discord, Steam) | None |
| `brand/logo/bluesky_banner_3000x1000.png`, `x_header_1500x500.png` | Banners: the early frame, the logo in the middle, clear of X's avatar at the bottom left | The logo is in |
| `brand/logo/youtube_banner_2560x1440.png` | YouTube channel art, the logo inside the 1546 × 423 every device shows | The logo is in |
| `brand/logo/discord_banner_960x540.png` | Discord server banner | The logo is in |

### Renders

In `render/<list>/<name>@<scale>x.png`: pieces the game draws, drawn by the real render chain (Main's View with HDR 2D and bloom, then the Crt pass with the CRT off) at 1×, 2× and 4× the 1280 × 720 frame, keyed to a transparent PNG and cropped to what was drawn; an `opaque` piece keeps the whole frame on the base colour, and a loop (`seconds`) is written as frames and encoded to `<name>@<scale>x.mp4`. For artifacts, store pages and posts. Remake: `tests/run.sh render [list...]`; each list is one file in `tests/renders/` (format atop `tests/render.gd`). Under Hyprland it runs on the GPU on the hidden special workspace `render`; elsewhere under xvfb. Committed.

The key: the backdrop is black and glow only adds light, so alpha is a pixel's brightest channel and its colour is divided by it. Exact over black, close over the game's base `#0e071b`; over a light page the glow reads as a tint and the white ball path vanishes, so put them on dark.

| File | What |
|---|---|
| `render/logo/logo@{1,2,4}x.png` | "Bust the Brick", the menu's logo (`src/menu/logo.gd`) held at `TIME` in `tests/renders/logo.gd`. 825 × 164 at 1× |
| `render/logo/mark@{1,2,4}x.png` | The mark alone: the K, its ball path, the shockwaves and thrown squares. About square, 164 at 1× |
| `render/logo/stack@{1,2,4}x.png` | The words on two lines, "BUST THE" over "BRIC" and the K, for tall formats. 498 × 255 at 1× |
| `render/logo/logo_loop@1.5x.mp4` | The logo in motion on the base colour, 1920 × 1080, 30 fps, 24 s (`Logo.LOOP`): the last frame runs into the first, so it loops seamlessly. For posts, a stream overlay or an end card |

## Where the placeholder title appears

### In assets

None. No asset shows "BreakIn cremental", "CREMENTAL" or the "BREAKIN" brick logo: every clip leaves the main menu before its first frame, and no shot list takes the menu. Checked by eye on stills of every asset.

The menu itself is the one screen that shows it, so keep it out of every new asset: a clip must navigate away before its first `await` (`tests/clips.gd`).

### Title slots and the command that fills each

| Slots | Command |
|---|---|
| The six capsules (header, small, main, vertical, library, itch cover) | `TITLE="NAME" tests/media/brand.sh` (Jersey 10, fitted to the zone; `TITLE_COLOR` sets the colour) |
| The three trailers' end cards | `TITLE="NAME" tests/media/trailers.sh` (all three; `TITLE_SIZE` overrides the fitted size) |
| The four verticals | `TITLE="NAME" CTA="WISHLIST NOW" tests/media/shorts.sh vertical` |

The trailers' end card also says FREE DEMO and WISHLIST ON STEAM, hard-coded in `tests/media/trailers.sh`; change them if item 1 picks itch.io.

### In code, config and docs

Found with `grep -rnI "cremental\|[Bb]reak[Ii]n\b\|BREAKIN"` (outside `tests/out`, `build`, `.godot`).

- `project.godot`: `config/name="BreakIn cremental"` (the window title and the web build's page title) and `config/custom_user_dir_name="breakin-cremental"` (the save folder; changing it leaves existing saves behind).
- `src/menu/main_menu.tscn`: the `CREMENTAL` label. `src/menu/main_menu.gd`: the "BREAKIN" brick logo, one string per letter.
- `export_presets.cfg`: the export paths `build/linux/breakin-cremental.x86_64` and `build/windows/breakin-cremental.exe`, and the Windows `application/product_name` and `application/file_description`.
- `tests/run.sh`: the Linux build's file name in the `export` check (follows `export_presets.cfg`). The build files in `build/` take the same names.
- `assets/audio/gen.mjs` and the page it writes, `assets/audio/demo.html`: the page title and heading.
- `flake.nix`: the description.
- Docs: `CLAUDE.md`, `docs/design.md` (title and logline), `docs/art.md` (the mockup link's name and the menu title spec), `docs/architecture.md` and `docs/devtools.md` (the user folder), `docs/demo-release.md` (items 17 and 27, and the Windows and Linux file names), `docs/business/release-and-marketing.md` (the trademark section and the recommendations' heading), `docs/business/store-kit.md` (throughout; name candidates in section 5).
- The mockup artifact "BreakIn cremental look" linked from `docs/art.md`.

## Still needs the name

- The logo and the logo set (`brand/logo/`: capsules, library logo, banners, avatar) are made for the candidate "Bust the Brick"; a final name means a new `src/menu/logo.gd`, then `tests/run.sh render logo` and `tests/media/brand.sh`.
- The Steam and itch.io pages, their URLs and the wishlist link.
- Social accounts and handles, the press kit, festival submissions, and the UTM links in the creator emails.
- The menu title, the window title, the build names and the save folder (the list above).

## Rerender on a real GPU before anything goes public

Everything here was rendered with llvmpipe. Bloom is computed at render resolution, so the 4K frames glow tighter than the game at 1080p. On a machine with a GPU:

1. `for f in tests/clips/*.gd; do n=$(basename "$f" .gd); [[ $n == _kit || $n == hand || $n == mechanic ]] || tests/run.sh clip "$n"; done` (one at a time; two clips in one checkout collide).
2. `tests/media/trailers.sh && tests/media/shorts.sh`.
3. `tests/media/brand.sh render`, then check `tests/out/shots/brand/` (it copies frames 00 and 27 by number).
4. `tests/run.sh shots store_hd` and pick the screenshot frames again.

If the rules or balance change, the clips' seeds and skip times move (each clip's comment gives its numbers), and the hook lines in `tests/media/shorts.sh` carry figures read off the masters' HUDs.
