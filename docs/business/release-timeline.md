# Release timeline

A rough sketch of the road from today to the full release on Steam, gathered here so it can be filled in while phase 1 runs. Only phase 1 is planned; everything after it is an outline to be changed. The item numbers refer to [demo-release.md](demo-release.md), which stays the checklist; this doc gives the order and the dates.

**Platform:** Steam only for now. itch.io stays open as a side channel: an unlisted, password-protected web build for private playtests, made public as the browser version (with the wishlist button pointing to Steam) once the Steam page is live. It is not public before the name is picked, and the web build's weaker bloom (18) may keep it private.

## Steam's fixed waits

Gathered 2026-12-21. Check each on Steamworks again before planning a date on it.

| Wait | Length | Source |
|---|---|---|
| Onboarding | the paperwork, then bank, tax and identity; tax verification "may take up to 30 days", and no game releases before it is done | [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding) |
| App fee to first release | $100 a product, then 21 days before the first titles can release | [Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding), [App fee](https://partner.steamgames.com/doc/gettingstarted/appfee) |
| Store page review | submit at least 7 business days before the page should be live; it comes before the build review | [Coming Soon](https://partner.steamgames.com/doc/store/coming_soon), [Review process](https://partner.steamgames.com/doc/store/review_process) |
| Build review | usually 3 to 5 business days; since Valve's post of 3 Nov 2026 "up to 12 business days", with developers reporting 20 to 23 days. Plan to fail it once. | [Make Tech Easier, updated 2 Dec 2026](https://maketecheasier.com/steam-build-review-backlog-delays/) |
| Coming Soon to release | the page must be public at least 2 weeks before release; within 14 days of the date it can't be moved without asking Valve | [Coming Soon](https://partner.steamgames.com/doc/store/coming_soon), [Store types](https://partner.steamgames.com/doc/store/types) |
| Demo | its own app ID, release checklist and review; it can go live while the game is Coming Soon | [Demos](https://partner.steamgames.com/doc/store/application/demos) |
| Steam Playtest | a simplified review (capsules and icons only); it shows as a section on the game's page | [Playtest](https://partner.steamgames.com/doc/features/playtest) |
| Next Fest | February 2027 is cancelled. June 14 to 21, 2027: register by April 25, submit for review by May 10 to be in the Press Preview (June 3) and by May 24 at the latest. The page must be public, and the demo playable when the festival starts. **Once per game, ever.** Next is October 2027. | [Next Fest](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest), [June 2027](https://partner.steamgames.com/doc/marketing/upcoming_events/nextfest/june_2027) |
| Discounts | a launch discount of 7 to 14 days and at most 40%; a 30-day cooldown after release and after each discount; seasonal sales skip the discount cooldown but not the release cooldown | [Discounts](https://partner.steamgames.com/doc/marketing/discounts), [Seasonal sales](https://partner.steamgames.com/doc/marketing/discounts/seasonalsales) |

The 40-day review wait heard earlier has no source; the longest reports found are 20 to 23 days. Plan on about 4 weeks of reviews (page, then build, failed once) until the queue is back to normal.

## Phase 1: Private

Everything that can be set up before anything is public. It starts with getting into Steam's review queue, since that is the longest wait, and fills the wait with the page, the media and the build.

**Started:**

| Date | What | Earliest end |
|---|---|---|
| 2026-12-21 | Steamworks onboarding submitted as Cheddule LLC (W-9 as a disregarded single-member LLC); identity verification pending | about 2027-01-20 (tax verification, up to 30 days) |
| 2026-12-21 | App fee paid | 2027-01-11 (the 21-day wait before release) |

**The timers that start in private.** Everything Steam reviews can be done before the page is public; start each as early as it can go. Steps 1 and 2 don't need the name.

1. Steamworks onboarding: the digital paperwork, then bank and tax details and identity verification. Tax verification "may take up to 30 days" ([Onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding)), and no game releases without it.
2. The app fee ($100). The 21-day wait before the game can release starts at the payment. Valve ties it to release; whether it also holds back a Coming Soon page is not said.
3. Pick the name (17). The store page, the capsules, the trailer end cards and the cover all carry it, so the page can't go into review without it.
4. Store page review (17): the description, tags, screenshots and capsules, submitted at least 7 business days before the page should be live. Once it is approved, the page stays private until we publish it.
5. Build review: after the page review; up to 12 business days now, and plan to fail it once. Before it, pre-check the build here (25) and on a real Windows machine (12), since that is the build Steam's reviewers run. Whether a build can be reviewed while the page is private, and which build goes first (the game or the demo), is to confirm in Steamworks.
6. The demo's own review: a separate app with its own checklist, which can go live while the game is Coming Soon.
7. A Steam Playtest app, if we want private playtests on Steam: its review checks only the capsules and icons.

**The timers that wait for the public page:** the two weeks of Coming Soon before release, wishlists, and Next Fest (which needs the page public).

### Onboarding as the LLC

The game is published by Cheddule LLC, the California single-member LLC set up for Cheddule; its records (formation, EIN letter, operating agreement, bank, addresses) are in `../cheddule/notes/business-setup-handoff.md`, the documents in the company Google Drive and the EIN in the password manager. Never put the EIN or the home address in this repo.

- Register as a **Company**, so the LLC signs the Steam Distribution Agreement and takes the payouts; that is what keeps the game's business inside the LLC.
- Valve's form says the legal name must match three records: the entity that owns the game, the bank payee and the name tied to the tax ID. A mismatch blocks release, and fixing it means another verification wait (up to 30 days). Copy each name from its document, character for character: the legal name from the stamped Articles, the bank payee from the Chase account.
- The LLC must own the rights to the game. Today they are its author's; sign them over to the LLC in writing before onboarding, and keep the page with the LLC's papers.
- Tax: Valve's form allows a US single-member LLC's tax legal name to be the owner's own name. Answer the interview as a disregarded entity, and use a name and tax ID pair exactly as the IRS has them.
- The studio name players see is set separately on the store page, so the LLC's name need not show there.
- Steam's revenue is the LLC's income: it goes on the LLC's yearly California return (Form 568, see the handoff doc).

**While the reviews run:**

- The demo itself: the checklist's "Waiting on a human" (play it, tune level 3 (13), the music (15), the other machines (12), the bugs).
- Private playtests (11): a Steam Playtest or an unlisted itch.io web build.
- Store media, re-recorded on a GPU (27): the screenshots, the capsules, the announcement trailer and the demo trailer.
- Paperwork: a privacy policy (17), the credits (19), the feedback link (24).
- Plans for the later phases: the press and creator list, the socials, the full game's scope and price.

**Exit:** the page and the build have passed review, the name is picked, and the demo is ready for strangers.

## Later phases (outline)

The milestones in a likely order, to be placed on dates during phase 1.

**Phase 2: Announcement.**
- Publish the store page (the game's announcement), with the announcement trailer.
- Start collecting wishlists. This is the longest lead time after phase 1, so the page should go up as soon as it is ready.

**Phase 3: Demo.**
- Release the demo, with the demo trailer.
- Shortly after: creators and press playing the demo, short-form clips and socials, and public playtests (perhaps a public web build on itch.io).
- Next Fest, if it falls here. Decide which edition: it happens once per game, so it is worth most a few months before the full release, with the demo at its best.

**Phase 4: Run-up.**
- Announce the release date. Pick a window in the Steam calendar clear of the big releases and of the seasonal sales.
- Feature freeze some time before release, and after that only short-form content, bundle outreach and creator outreach.
- Send creators and press keys before release.
- The release trailer.

**Phase 5: Release.**
- Release, with the launch discount if we want one, set up beforehand.

**Phase 6: After release.**
- Schedule discounts around the seasonal sales, keeping to the 30-day cooldowns.
- Patches without breaking saves (16).

## Bottlenecks

Besides the review queue:

- **The name.** It blocks the store page, which blocks everything public.
- **Steam's paperwork.** Onboarding (tax verification up to 30 days), then the 21-day wait after the fee. Neither needs the name, so both can start now.
- **A GPU and a Windows machine.** All the media was rendered in software (27), and no build has run on Windows (12). Neither can be done on this machine.
- **Time spent wishlisted.** Wishlists build only while the page is public. A short gap between the announcement and the release costs more than anything in this list can save.
- **One Next Fest.** Choosing the edition commits the demo's quality and the release's timing. June 2027 needs a public page and the demo in review by May.
- **Lead times outside our control.** Creators book weeks ahead and press want keys early, so outreach starts well before the date it is for.
- **The full game.** The demo has 3 levels and nothing has been scoped beyond it. Its size sets the release date more than anything above.
- **What only you can do.** Playing it by hand, tuning, listening and the playtests (11 to 13, 15) can't be handed to an agent.
