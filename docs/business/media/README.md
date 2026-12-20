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
| `raw/paddle_return.mp4` | 6 s. A fresh paddle races to meet a returning ball |
| `raw/web_fill.mp4` | 55.7 s. The web filling from a fresh save to all 64 phase-table nodes |

The main trailer also uses its own masters, `raw/tb_*.mp4`: each `tests/clips/tb_*.gd` is recorded with `tests/run.sh clip <name>`, then `tests/media/beats/b2b.sh` remaps `tb_b2b_one_take` into `tb_b2b_take`, `b4c.sh` wipes `fresh_l2` into `maxed_l2` as `tb_b4c_wipe`, and `ecc.sh render` renders `tests/renders/tb_ecc.gd` into the end card `tb_ecc_card`. Which part of which master plays where is in `tests/media/trailer/main.txt` (trailer 1) and `features.txt` (trailer 2).

### Edited video

In `video/`, cut from `raw/` by two scripts. Ignored, no title.

| File | What | Remake | Slot |
|---|---|---|---|
| `video/trailer_main.mp4` | Trailer 1, the main trailer: 34 s in four chapters under one music thread: the hook, an upgrade spree, the combo climbing, the climax, end card. Cut from `tests/media/trailer/main.txt`, which addresses every chapter, cut and music change; `trailer_main.tsv` beside it gives where each starts. 84 MB | `tests/media/trailers.sh main` | The end card (`tb_ecc_card`, last 5.9 s) has the placeholder logo rendered in, so re-render it with `tests/media/beats/ecc.sh render` after the rename |
| `video/trailer_features.mp4` | Trailer 2, the features: 33 s in four chapters: the loop once, before and after, mechanics, the levels, end card. Cut from `tests/media/trailer/features.txt`, with `trailer_features.tsv`. 47 MB | `tests/media/trailers.sh features` | Same end card as trailer 1 |
| `video/trailer_teaser.mp4` | 16 s teaser, no captions. 30 MB | `tests/media/trailers.sh teaser` | Same end card, last 3.2 s |
| `video/trailer_gameplay.mp4` | 2:50 of mostly uncut play in the order a player meets it. 117 MB | `tests/media/trailers.sh gameplay` | Same end card, last 6 s |
| `video/vertical_1.mp4` | 1080 × 1920, 12 s: the 34,542-coin cash-out, with a hook line | `tests/media/shorts.sh vertical` | Bottom zone y 1264 to 1920: TITLE at y 1440, CTA at y 1580 |
| `video/vertical_2.mp4` | 1080 × 1920, 10 s: level 3 chaos, x48, 62,016 coins | `tests/media/shorts.sh vertical` | As vertical_1 |
| `video/vertical_3.mp4` | 1080 × 1920, 10 s: level 2 fresh above maxed, same seed | `tests/media/shorts.sh vertical` | Bottom zone y 1548 to 1920: TITLE at y 1620, CTA at y 1720 |
| `video/vertical_4.mp4` | 1080 × 1920, 10.5 s: level 3's first clear, 21,955 coins and +5 keys | `tests/media/shorts.sh vertical` | As vertical_1 |
| `video/loop_6s.mp4` | 6 s silent loop of level 3 chaos; the last second crossfades into the first | `tests/media/shorts.sh loop` | None |
| `video/web_fill_fast.mp4` | 15 s silent: the web filling, 3.72× | `tests/media/shorts.sh web` | None |

### GIFs, screenshots and the 4K frames

None is committed: the GIFs, the 1080p screenshots, the first 720p batch, the 4K frames and the capsules and banners cut from them showed the game from before the redesign, and were deleted (ticket 123). They come back at item 27's re-record:

- GIFs into `gif/`, 640 × 360, 20 fps, 64 colours, each under about 4 MB: `tests/media/shorts.sh gif`, from the raw clips.
- Screenshots into `screenshots/`, 1920 × 1080: `tests/run.sh shots store_hd` (`tests/shots/store_hd.gd`) writes strips to `tests/out/shots/store_hd/`; pick the frames by eye and copy them by hand.
- The 4K frames into `brand/4k/`, then the capsules and banners: `tests/media/brand.sh render` (`tests/shots/brand.gd`, minutes).

### Brand

In `brand/`, made by `tests/media/brand.sh`. Committed, no title.

| File | What | Slot |
|---|---|---|
| `brand/icon/icon_{16,32,64,128,256,512,1024}.png` | `icon.svg`, the brick K (the logo's stem and the ball's path), point-sampled | None |
| `brand/icon/icon_184.png` | Steam community icon | None |
| `brand/icon/icon.ico` | Windows icon, 16/32/48/256; `application/icon` in `export_presets.cfg` can point at it | None |
| `brand/emoji/{ball,brick,coin,combo,booster,key}.png` | Discord emoji, 128 × 128: the ball, a brick, the coin (amber), the combo's ×8, a booster brick (sky) and the key (the boss's violet) | None |
| `brand/palette.png` | The palette sheet: every colour in `docs/palette.md` with its hex and meaning, kept in step with it by hand in `brand.sh` | None |
| `brand/logo/library_logo_1280x720.png` | Steam library logo: the logo, transparent, 1280 wide, laid over the library hero | Is the logo |
| `brand/logo/avatar_1000.png` | The mark on the base colour, inside the circle platforms crop avatars to (X, Bluesky, YouTube, Discord, Steam) | None |

`brand.sh` also writes, from the 4K frames, the Steam library hero, the six capsules (header, small, main, vertical, library, itch cover), each with a `_zone` brief and a logo version in `brand/logo/`, and the Bluesky, X, YouTube and Discord banners. They show the game in sky (`00cdf9`) but are not committed: they come back at the re-record.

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
| The four trailers' end cards | `TITLE="NAME" tests/media/trailers.sh` (all four; `TITLE_SIZE` overrides the fitted size) |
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

1. `for f in tests/clips/*.gd; do n=$(basename "$f" .gd); [[ $n == hand ]] || tests/run.sh clip "$n"; done` (one at a time; two clips in one checkout collide).
2. `tests/media/trailers.sh && tests/media/shorts.sh`.
3. `tests/media/brand.sh render`, then check `tests/out/shots/brand/` (it copies frames 00 and 27 by number).
4. `tests/run.sh shots store_hd` and pick the screenshot frames again.

If the rules or balance change, the clips' seeds and skip times move (each clip's comment gives its numbers), and the hook lines in `tests/media/shorts.sh` carry figures read off the masters' HUDs.
