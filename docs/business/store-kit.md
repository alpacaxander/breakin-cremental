# Store kit

Drafts for the store page, the privacy policy, creator emails, festivals and the name, for the developer to edit. They follow `docs/business/release-and-marketing.md` (the plan), `docs/design.md` and the game as built, and serve `docs/demo-release.md` items 2, 17 and 19 and its O15. Gathered on December 3, 2026; everything here is provisional, and anything marked *unverified* was not checked at its source.

The game's name is still open (see "Name" below), so the drafts say **[Name]**.

## The numbers the copy uses

| What | Value | Source |
|---|---|---|
| Levels in the demo | 3: Columns, Pairs, Checkerboard, each a painted pattern built into a field when the round starts, with a boss at its end | `docs/design/levels.md` |
| Upgrades | 41, in three categories (Arena, Bricks, Powers) | `docs/design/upgrades.md` |
| Upgrade web | 92 nodes, grown from one seed node (Paddle Speed); undo gives back the last price paid, as long as no other bought node is cut off | `docs/design/upgrades.md` |
| Round | no timer: the field, boss included, advances toward the paddle. It is won when the boss dies, lost when a brick crosses the loss line or the last ball is lost; every round pays | `docs/design.md` |
| Special bricks | Splitter (splits the ball), Booster (a gate that speeds it), Black Hole (spawns holes), Cannon (drops a cannon that fires along its row), Knockback (pushes the field back), Gold (worth 20), Tough (3 HP), and a brick for each power. Everything chains: a special brick goes off however it breaks | `docs/design/bricks.md` |
| Powers | dropped by their bricks, caught with the paddle and fired in order from a queue: Zap (hits the rest of the row), Blast (an explosion), Valve (a wall on the loss line for a few seconds), Volley (a fan of three balls), Multiply (every ball becomes two) | `docs/design/bricks.md#powers` |
| Demo length | about 30 minutes: the design aims at ~30 rounds and ~35 minutes; the bot's average campaign cleared it in ~20 rounds, about 25 minutes at ~1¼ minutes a round, measured before the redesign (timed 20 s rounds) and not since | `docs/design.md`, "Progression" |
| Full game length | not built; the plan says three to five hours | `docs/business/release-and-marketing.md` |

## 1. Store page

*Needs rewriting.* The short descriptions, the About text and the email below pitch the game before its redesign: placing items on the board before a timed 20-second round, "set up the board, then break it". That hook is retired. The new one is chain reactions (one hit sets off a cascade that clears the screen), and its logline is still to be written; rewrite these drafts from it. The table above is current.

### Short description

Steam's limit is about 300 characters. The hits lead with genre, length and verb ("a short, experimental incremental game about busting nodes", "A short active incremental game"). Each variant below is under 260 characters, so a word can still be added. None says "Breakout"; "brick-breaker" is the generic word.

**A. Genre first**

> A short, active incremental with a paddle. Set up the board, then break it in 20 seconds: place boosters, splitters and black holes, chain hits into combos, and spend every coin in a 92-node upgrade web. Losing still pays.

**B. The hook first**

> Build the board, then break it. A short brick-breaker incremental: place items on a hand-made level, play a 20-second round, and turn every hit into coins for a sprawling upgrade web. Three levels, about half an hour.

**C. The spectacle first**

> A short brick-breaker incremental about setting up the shot. Place boosters, cannons and black holes, hold the combo for 20 seconds, cash out, upgrade, and go again, until the screen is one long chain reaction.

B names the demo's length; on the full game's page its last sentence becomes the full game's length.

### About this game

> **[Name] is a short incremental game you play with a paddle.**
>
> Before each round you set up the board. Place Boosters that speed the ball up, Splitters that turn one ball into two, Cannons that fire through a row when the ball hits them, one-way Valves, and Black Holes that swallow the ball and throw it back faster. Then you have 20 seconds to break what you can. Every hit pays, and a running combo multiplies every point.
>
> Missing the target is part of the plan. A round that falls short still pays for everything it hit, and the coins go into an upgrade web that grows out from a single node: a faster, longer paddle, longer rounds, more balls, Gold Bricks worth twenty, and Power Bricks whose charges you catch and fire back as balls that zap a row or blow a hole.
>
> **Features**
>
> - Three hand-made levels, each bringing in its own mechanics
> - 41 upgrades on a 92-node web, bought one node at a time, and a node you regret can be undone for what it cost
> - Combos that turn a quiet board into a light show
> - Nothing plays itself: you hold the paddle in every round
> - Flat shapes, bloom and a CRT filter; square-wave sounds that climb with the combo, over music that heats up with it
> - A "reduce flashing" setting
>
> The demo is the first three levels and takes about half an hour.

For the full game, the features list takes the full game's level and node counts and its length.

### Tags

In this order, since the first tags weigh most: **Incremental, Arcade, Physics, Score Attack, Short, Casual, Minimalist.** If more are wanted, 2D, Singleplayer, Colorful and Retro also describe it.

Never: Idler (it doesn't play itself, and Nodebuster's players called its Idle tag misleading), Rogue-lite or Roguelike (progress never resets), Clicker, and "Breakout" anywhere: not as a tag (Steam has none), not in the title, the short description, the capsule or the trailer text.

### Stated length

On the page, in the About text and on the main menu (O15): **"Three levels, about 30 minutes"** for the demo. For the full game, its own figure once measured; the plan wants three to five hours, past Steam's two-hour refund window.

## 2. Privacy policy

Steam asks for a privacy-policy URL. The text below is for an offline game; it can live on the itch.io page, a GitHub Pages site or any static page.

> **Privacy policy for [Name]**
>
> [Name] is an offline game. It does not collect, send or sell any personal data, and it contains no analytics, telemetry, advertising or tracking.
>
> The game keeps its files on your own computer: your save (coins, upgrades bought and levels unlocked), your settings, and a play log (rounds played per level, upgrades bought and first clears) that you can choose to send to the developer to help tune the game. The game never sends any of them by itself. On Windows they are in `%APPDATA%\breakin-cremental`, on Linux in `~/.local/share/breakin-cremental`, and in the web version in your browser's storage for the page. Deleting them removes everything the game knows.
>
> The main menu has links, such as a feedback form and the store page, that open in your web browser. Those sites, and the store you got the game from (Steam or itch.io), have their own privacy policies. If you send feedback or a play log, it is used only to improve the game and is not shared or sold.
>
> Questions: [contact address]. Last updated: [date].

Change the folder name if the game is renamed (`config/custom_user_dir_name` in `project.godot`), drop the play-log sentence if the play log (item 20) does not ship, and add a line if Steam Cloud is turned on.

## 3. Creator outreach

### The email

*Needs rewriting* for the chain-reaction hook, as the store page does (see section 1): its pitch line describes placing items before a 20-second round. Short, personal, one game, no attachments. It goes to the channel's business address (in the channel's About tab) or through Keymailer. Every link carries a UTM tag so the Steam page's UTM report shows which channel sent the visits, for example `?utm_source=youtube&utm_campaign=<channel>`.

> **Subject:** [Name]: a short brick-breaker incremental ([free demo on Steam / in Next Fest / out now])
>
> Hi [first name],
>
> I enjoyed your [video title], especially [one specific moment in it]. I made a game I think fits your channel: [Name], a short, active incremental where you set up the board before you break it. You place boosters, splitters and black holes on a hand-made level, then play a 20-second round, and every hit pays into an upgrade web.
>
> [GIF: 5 to 10 seconds of a big combo cashing out, inline, under 5 MB]
>
> [The line for the moment, below.]
>
> No need to reply. If you'd like keys, footage or anything else, just ask.
>
> [Your first name]
> [Steam page link with UTM]

The line for each moment:

- **Steam demo release** (the week the demo goes live, inside its 14-day wishlist-email window): "The free demo came out on Steam today: [demo link]. It's three levels and about half an hour."
- **Next Fest press preview** (about a week before the fest): "It's in Steam Next Fest, June 14 to 21, and the demo is playable now for press and creators: [demo link]. It goes public on the 14th."
- **Launch**: "The full game is out [date] for [price]. Here's a key if you'd like one: [key or Keymailer link]."

Send one email per channel per moment, each by hand. A channel that covered the demo gets the launch email with a key and a thank-you line naming that video.

### Target list

Channels that covered Ballionaire, BALL x PIT, Balatro-likes or short incrementals. Found by searching YouTube for each game on December 3, 2026; each video's channel comes from YouTube's oEmbed data and each size from the channel page's header the same day. *Unverified for all of them:* whether the channel is still active, takes email pitches, or has a business address. Fit beats size: the small channels that play every new incremental are likelier to say yes than the millions.

| Channel | Size | The video that makes it a fit |
|---|---|---|
| [Wanderbots](https://www.youtube.com/@wanderbots) | 522K | [I Destroyed Ballionaire With A Billion Dollar Grape!](https://www.youtube.com/watch?v=U6alsJOoFUM); also [Nodebuster Is Pure Incremental Dopamine](https://www.youtube.com/watch?v=OS1qN6CjMzk) and [Shelldiver](https://www.youtube.com/watch?v=Q0NaE-afz6M). The best fit found: all three of the comparables |
| [Retromation](https://www.youtube.com/@Retromation) | 292K | [I Broke This New Pachinko Roguelike in Half! \| Ballionaire](https://www.youtube.com/watch?v=MLkis3w9a5I) |
| [Northernlion](https://www.youtube.com/@Northernlion) | 1.39M | [Get it twisted, it's never over (Ballionaire)](https://www.youtube.com/watch?v=ZyuQcf3C1lQ) and [You've made a fool of me... (Ballionaire)](https://www.youtube.com/watch?v=XGFn-Ky_IPk). A long shot at this size |
| [Second Wind](https://www.youtube.com/@SecondWindGroup) | 520K | [Ballionaire Is a Fun Pachinko Roguelite for a Few Hours \| Bytesized Review](https://www.youtube.com/watch?v=TJcPLB_I2xA) |
| [Skoottie](https://www.youtube.com/@Skoottie) | 443K | [I Broke this Game and Made Infinite Money](https://www.youtube.com/watch?v=OXmT_k7Ve-I) (Ballionaire, from the search) and [I Played 100% of Scritchy Scratchy](https://www.youtube.com/watch?v=t7UBqgTfB_A) |
| [Real Civil Engineer](https://www.youtube.com/@RealCivilEngineerGaming) | 2.9M | [They made this game TOO ADDICTIVE...](https://www.youtube.com/watch?v=xlt7fBOwu-g); *unverified* that the game is Ballionaire (the search for it found the video, the title doesn't name it). A long shot |
| [Jokefish](https://www.youtube.com/@Jokefish) | 10.9K | [Curious about BALLIONAIRE? Watch this!](https://www.youtube.com/watch?v=sqK7UAj3Zc4) |
| [Sinvicta](https://www.youtube.com/@Sinvicta) | 335K | [Ball x Pit #48 - The Final Evolution Revealed!](https://www.youtube.com/watch?v=aoqT5QRB2HA), a long series |
| [idlecub](https://www.youtube.com/@idlecub) | 207K | [I Can't Stop Playing This Brick Breaker Roguelite! \| Ball x Pit](https://www.youtube.com/watch?v=UKiDvXzdLTQ) |
| [Grubby Plays](https://www.youtube.com/@GrubbyPlays) | 66.3K | [FUSING BALLS & BUILDING A CITY! - Ball X Pit Roguelite First Run](https://www.youtube.com/watch?v=y5HbbZCnw2w) |
| [MabiVSGames](https://www.youtube.com/@MabiVSGames) | 40.2K | [Ball X Pit Review & Gameplay - Brick Breaking Roguelike!](https://www.youtube.com/watch?v=M6mmoqgAlxg) |
| [GoatForceGaming](https://www.youtube.com/@GoatForceGaming) | 12.6K | [The Next Big Brick-Breaker Roguelite Is Here! \| Ball X Pit](https://www.youtube.com/watch?v=_3ecWdVdbL0) |
| [Sifd](https://www.youtube.com/@Sifd) | 149K | [From just a Square to TOTAL DESTRUCTION in 3 Hours! \| Nodebuster](https://www.youtube.com/watch?v=Na3fTfRJBk0) |
| [apqLIVE](https://www.youtube.com/@apqLIVE) | 22.7K | [Nodebuster is Your Next Addiction.](https://www.youtube.com/watch?v=SNpXkEIp1pI) |
| [DarkJedi Plays](https://www.youtube.com/@DarkJediPlays) | 7.4K | [Nodebuster - Excellent Incremental With Tons Of Upgrades!](https://www.youtube.com/watch?v=vR0cxjI2oLk) |
| [drae](https://www.youtube.com/@drae) | 2.62M | [One Satisfying Incremental Game - Bills Must Be Paid](https://www.youtube.com/watch?v=a7eyxx_fKsI). A long shot |
| [DexTag](https://www.youtube.com/@DexTag) | 317K | [This Piggy Bank Incremental is Amazing](https://www.youtube.com/watch?v=wXw5SSFW49I) and [I 100% Bills Must Be Paid by Gambling too much](https://www.youtube.com/watch?v=hfqXQsTW85w) |
| [Stumpt Price](https://www.youtube.com/@stumptprice) | 60.4K | [An Incremental Dave the Diver? ... - Shelldiver](https://www.youtube.com/watch?v=dH3nknIfdko) and a [Bills Must Be Paid](https://www.youtube.com/watch?v=aIFep0UZpr8) video |
| [KatherineOfSky](https://www.youtube.com/@KatherineOfSky) | 167K | [Incremental Plinko Shooty Thing! - Space Rock Breaker Demo](https://www.youtube.com/watch?v=G3M4EU-A8bg): she plays demos |
| [Frazzz](https://www.youtube.com/@FrazzzYT) | 85.4K | [I UPGRADED My SPACESHIP By Playing TOO MUCH plinko in Space Rock Breaker](https://www.youtube.com/watch?v=slM-TLsSaJw) |
| [The Dutch Actuary](https://www.youtube.com/@TheDutchActuary) | 25.5K | [Chilling and Breaking Space Rocks](https://www.youtube.com/watch?v=CRQuQwYHDSE) (Space Rock Breaker) |
| [Jyku](https://www.youtube.com/@Jyku) | 154K | [I Became a MILLIONAIRE in this SCRATCH CARD Roguelite Game! - Scritchy Scratchy](https://www.youtube.com/watch?v=iGn8JBdmXhw) |
| [Dr. Incompetent](https://www.youtube.com/@DrIncompetent) | 59.2K | [Scritchy Scratchy \| Indie Incremental!](https://www.youtube.com/watch?v=LVtKHhUPPRY) |
| [Olexa](https://www.youtube.com/@OlexaYT) | 299K | [There's a New Balatro Inspired Game ...](https://www.youtube.com/watch?v=wMyO_iazCcY) |
| [Nookrium](https://www.youtube.com/@Nookrium) | 192K | [The Gnorp Apologue - (Incremental Settlement Builder)](https://www.youtube.com/watch?v=wEq0gpy67vo), the solo incremental that YouTube carried |

Also found, smaller or unsized: [Orbital Potato](https://www.youtube.com/@orbitalpotato) ([This Is The BEST Clicker Of 2024! - Nodebuster](https://www.youtube.com/watch?v=EVW3OvXP_d0); size not read), [Insert Coin Gaming](https://www.youtube.com/@insertcoingamingofficial) (24.9K, BALL x PIT first impressions), [The Indie Buffet](https://www.youtube.com/@TheIndieBuffet) (7.9K, Scritchy Scratchy).

## 4. Festivals

Free third-party Steam festivals from [howtomarketagame.com/festivals](https://howtomarketagame.com/festivals/), read on December 3, 2026. The [Game Outreach calendar](https://gameoutreach.co/steam-festivals-calendar/) listed no third-party festival with a later deadline, and none of Valve's own 2027 themed fests ([Steamworks: upcoming events](https://partner.steamgames.com/doc/marketing/upcoming_events)) fits a brick-breaker incremental. The list rarely gives exact festival dates, only months. A festival on Steam needs a public Steam page by its start, and the plan opens the page in mid-February 2027, so a festival in January or early February is out unless the page opens sooner.

### Open as of December 3, 2026

| Festival | Deadline | Festival | Theme | Fit |
|---|---|---|---|---|
| [The 2nd Journiarc In-Progress Game Showcase](https://itch.io/jam/journiarc-showcase-in-progress-games) | Dec 15, 2026 | January (awards) | In-development games, run as an itch.io jam | Good, for the itch.io build; needs no Steam page |
| [Spring into Love with Probably a Game](https://docs.google.com/forms/d/e/1FAIpQLScOZa1lar941BWusKhOs-ZDbp9gB1oerMooEUO9fOdLDnCCFA/viewform) | Dec 12, 2026 | February | Small human-made games, about 5 or fewer core developers | Only for members of the Probably a Game community (*unverified* what joining takes); February is before the page opens |
| [Rocks and Rolls](https://docs.google.com/forms/d/e/1FAIpQLScDR-2OvlisbImm05k9GqJK4zYDQG1Nk0Wunn6NpkocybaHGw/viewform) | Jan 10, 2027 | April | Rocks, marbles and rolling protagonists | Borderline: a ball game, but the ball isn't a rolling protagonist. The fest is in April, after the page opens |
| [Endix Expo Spring](https://docs.google.com/forms/d/e/1FAIpQLSc9OkOTLws8PknxpWfIR06DdLzEL6nVkE2HeLyGmygzK8BmMg/viewform) | Jan 12, 2027 | May (awards) | A playable expo inside a free multiplayer game | Possible; *unverified* what it asks of a game |
| [MGN Indie Game Carnival](https://docs.google.com/forms/d/e/1FAIpQLSfFYnsc-6XCdjHePjMDrB2p6vDXcofhlorSTQYo7oOfUMJ6NA/viewform) | Feb 28, 2027 | May | General indie | Good |
| [Monochropoly](https://forms.gle/D7VbUbqawBXSSbAT7) | Mar 2, 2027 | July | Limited colour palettes | Good: about 11 lit colours from Endesga 64 on a dark background |

Open but not a fit: Hidden Gems Showcase (Dec 18; for released games), Infinite Run Celebration (Jan 5) and Rogue Bots (Jan 20) (roguelikes), London Games Festival (Jan 29; UK games), Capital Creative Showcase (Apr 14; $35 and in person), and the themed ones (music, spies, the US, LGBTQ+ stories, Minesweeper, tidying).

### Closed, to watch for their 2027 editions

These closed in 2026 and fit well; each is likely to run again.

| Festival | 2026 deadline | 2026 festival | Theme |
|---|---|---|---|
| An Event About Incrementals | Jul 20 | October | Incremental and numbers-go-up games. The best fit of all |
| Short Games Showcase | Jun 2 | August | Complete games under 5 hours |
| Tiny Teams (Yogscast) | Apr 30 | August | Teams under 5; needs a demo |
| Psychodelic Festival | Feb 26 | May | Intense visual effects and shaders (bloom and CRT) |
| Out-of-the-box | Apr 30 | June | Unconventional aesthetics and mechanics |
| Forward Thinking Showcase | Oct 31 | January | Puzzle and think-ahead games (picked for placement, which the redesign removed: likely no fit now) |
| Demospree | Oct 5 | January | 20-minute demos |
| Debut Festival | Jul 20 | August | A developer's first game |

## 5. Name

**This is a preliminary knockout check, not a clearance search, and not legal advice.** It looks only for obvious conflicts: identical or near-identical live marks at the USPTO, Steam games with the same or a close name, and the first page of a web search. It misses phonetic and visual similarity, design marks, state registrations, common-law use, and every register outside the US (EUIPO, UK IPO, WIPO). `docs/business/release-and-marketing.md` already says the name needs a clearance search and a trademark attorney's opinion before the Steam page opens; whichever name is picked goes to that search.

How it was checked, on December 3, 2026: USPTO's trademark search ([tmsearch.uspto.gov](https://tmsearch.uspto.gov/)), live marks whose word mark or pseudo-mark contains the name, read for classes 9 (game software), 28 (games and toys) and 41 (online game services); Steam's store search; a web search for the name with "game".

Every candidate keeps "Breakout" out. "cremental" is the menu's name today (`src/menu/main_menu.tscn`).

**Current frontrunner: Wallop** (picked December 3, 2026). It's a real word with "wall" inside it, and it means the hit the ball makes. No mark covers it for games, but two small games already use it (see its row below), so before it's final:
- Settle on a full title that sets it apart in store search, such as a subtitle or a second word.
- Search Steam and the app stores for "wallop" and note how many reviews each match has.
- Think about filing a US mark in class 9. It's optional: using the name gives rights where the game is known. A filing adds nationwide priority from the filing date over anyone who starts later, but not over the games already using the name. It costs $350 per class at the USPTO, more for an intent-to-use filing made before launch, plus an attorney if you use one.

| Candidate | USPTO, classes 9 / 28 / 41 | Steam | Web | Knockout |
|---|---|---|---|---|
| **CREMENTAL** | No live mark for "cremental". INCREMENTAL is registered in class 28 (AMZN Consulting), INCREMENTAL GOLF in 41 | Crowded: Bit-Cremental: Fishistry, GemCremental, Egg-cremental, FinCrementalOS | Reads as a clipped "incremental" | Weak. No conflict found, but it is a genre word other incrementals already use, so it is hard to find in search and hard to protect |
| **Bricknomics** | None | None | None found | Clear on this check |
| **Paddle Theory** | None | None; several "Paddle" games (Paddle Paddle Paddle, Paddle Up) | None found; "The Paddle Game" on itch.io | Clear on this check |
| **Bounce Capital** | None | None | None found | Clear on this check |
| **Paddlewright** | None | None | None found | Clear on this check; easy to misspell |
| **Chainbrick** | None | None | "Chain of Blocks" (itch.io) | Clear on this check; may read as blockchain |
| **Combo Wall** | None | None | "Combo Break", a peg-bouncer roguelite deckbuilder on Steam (Q4 2026) | Caution: a near name in the same niche |
| **Coinbrick** | None | None by name | "CoinBlock Clicker" (on Steam), "Coiny Block" (iOS clicker) | Caution: close to a clicker on Steam |
| **Shatterwork** | None | None | "Shatter" (2009), a brick-breaker; "SHATTERWAKE", a roguelike brawler | Caution: "Shatter" is a known brick-breaker |
| **Rebounty** | None; nearest are REBOUND marks (toys, a racquet game) and RE-BOUNCE (Serial 99876140, class 27, turf underlay) | None | None found; "Rebounce", a tabletop foam-ball game | Clear on this check |
| **Ricochain** | None; RICOCHET marks cover video game programs (Serials 78769880, 76104441) | None | "RicoChain", a Godot ricochet puzzle from a solo-dev jam on itch.io | Caution: a jam game with the same name, and close to RICOCHET |
| **Brickflation** | None; near only on "BRICK", e.g. BRICKADIA (video game software) | None; crowded "Brick" neighbours: Brick by Brick (two), BrickBounce, Bricks Frenzy, Brickfest, Brick Layer | None found; on itch.io, Brickfall (a Breakout clone), BrickFlip, Brickflow | Clear on this check; it explains itself (prices rise as bricks fall) but sits in the crowded "Brick" prefix |
| **Paddle & Ledger** | None | None; "Paddle Legends", an arcade roguelite (Sep 2026) | None as a name; Paddle is a payments company that sells software, Ledger a crypto-wallet brand | Caution: both halves are known finance brands |
| **Wallop** | None for games; VOLLEY WALLOP abandoned | WALLOP, a Pizza Hero Gaming bullet-heaven roguelike (Jul 2026, also on Google Play) | WALLOP on iOS and Google Play (Reboot), a colour puzzle where balls break a wall brick by brick; a *Wallop!* board game and itch.io jam games | Caution: no registered mark, but small games already use it, one in the same genre; a subtitle or a filing helps |
| **Wallop the Wall** | None | None | None found; "Wallops" are wall-shaped enemies in *Super Mario 3D Land* | Clear on this check; it also sets Wallop apart from the two WALLOP games |
| **Bust the Bricks** | None; nearest is BRICK BUSTERZ (Reg. 4578368, computer game software) | None; Brick Busters (NPC AT WORK, coming soon) and Brick Buster Blast are near | None as a title; *Buster!*, a brick-breaker on itch.io; several Brick Buster games | Caution: no exact match, but it shares "bust" and "brick" with BRICK BUSTERZ and a crowd of Brick Buster games |
| **Bust a Brick** | None; BUST-A-MOVE (Taito, Reg. 3373500, class 9, renewed 2017) has the same "Bust-a-" pattern; BRICK BUSTERZ as above | None | None as a title; *Buster!* on itch.io uses "Bust a brick (or 50)" as its tagline; *Brick Bust* and *Bust-A-Block* on itch.io | Caution: it echoes Taito's live BUST-A-MOVE for video games, and sits in the Brick Buster crowd |
| **Break or Bust** | None; nearest are BUCK OR BUST (cancelled 2018) and many live BREAK marks | None; *Buster Breaks Out*, a brick-breaker roguelite in Early Access (94% of 47 reviews), shares both words | None as a title; *Boom or Bust* (an itch.io jam game), *Bridge or Bust* (a puzzle game), *Break Or Die* (itch.io) | Caution: no exact match, but it starts with "Break", and "X or Bust" is a common idiom, so it's hard to own |
| **Bust or Break** | None | None; *Buster Breaks Out* as above | None as a title; *Strike or Break* (an itch.io bowling game) | Clear on this check; it reads less naturally than Break or Bust, but it doesn't start with "Break" |
| **Bust Bash Break** | None; nearest are BUSTER BASH (cancelled 2020) and BASH (Bitrhymes, Serial 86976760, registered and renewed for gaming software) | None; *Buster Breaks Out* as above | None as a title; *Brick Bash Saga* (CrazyGames); *Busty Balls Brick Breaker* (an adult brick-breaker, "BBBB") comes up in the same searches | Clear on this check; BASH alone is a live game mark, but the three-word title is far from it |

Checked and dropped: **Brickfall** (BRICKFALL is on Steam), **Brickwork** (BrickWorks on Steam; BRICKWORK FINANCE ACADEMY, a live application, lists classes 9 and 41), **Break Even** (four Steam games, among them BreakEven - Idle), **Break the Bank** (BREAK DA BANK marks registered in class 41 for gambling games), **Bricksmith** (BRICKSMITH registered in class 28), **Squareball** (SQUAREBALL, Serial 99613729, filed January 2026 by Twin Moons Games LLC in class 38; "Squareball (3x0ng)" on itch.io and a 2009 iPhone game; *The Square Ball* is a football fanzine), **Ball Street** (BALL STREET, Serial 99593694, filed January 2026 in class 9, and Ball Street Technologies' software application, Serial 90793565), **Breakin Cremental** and **Break In Cremental** (MGM's BREAKIN', Reg. 5253648; Sony's BREAK IN, Serial 99836522, filed May 20, 2026 in classes 9 and 41 and at the EUIPO; C4 Studios' BREAK IN, Serial 99604183; *The Break-In* and *Break_In* on Steam), **Brickbuster** (BRICK BUSTERZ, Reg. 4578368, registered in 2014 for goods including computer game software, its Section 8 and 15 declarations accepted; about ten brick-breakers already use the name, among them Brick Buster Blast on Steam, BrickBuster on Flathub and itch.io, Brick Buster on Google Play and the App Store, and a Windows 3.x Brickbuster), **Break the Bricks** (no mark, but a plain description of the genre and already the name of at least five brick-breakers: a Playgama browser game from May 2026, two on Google Play, one on the App Store since 2016, one on itch.io, and a Chrome Web Store extension), **Break Incremental** (no mark, but descriptive and hard to protect, beside Byte Breaker Incremental, Incremental Epic Breakers, Breakball Incremental and Incremental Breakout).

The second batch (Rebounty to Bust Bash Break, and the dropped names after Bricksmith) was checked on the same day through web searches of USPTO aggregators (Justia, Markinton, trademarkdir), Steam and itch.io, not tmsearch.uspto.gov itself; confirm any status in TSDR.

A rename also touches `project.godot` (`config/name`, and `config/custom_user_dir_name`, which is where saves live: changing it leaves existing saves behind), the menu's title, the window title and the privacy policy's folder names.
