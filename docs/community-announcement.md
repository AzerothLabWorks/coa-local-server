# Community announcement

The text below covers the frozen `g1-20261118` installer, December 30 source snapshot
and separately versioned client packages. The verification guide identifies the scope of each release.

---

I've published the source and setup tools for my local Conquest of Azeroth project, **AzerothLabWorks G1**, for
others who want to build and enjoy their own local realm.

The build combines the upstream CoA server with integrated CoA-aware playerbots and the improvements we've
been testing through ordinary questing and dungeon runs:

- Tank, healer and DPS recruitment, plus Dungeon Finder support for Classic, Burning Crusade and Wrath.
- Bots that fight, recover, drink and resurrect where their abilities permit, with contextual World and party
  messages that do not require an LLM.
- Followers that try your active mount, including tested Blossomback Arboon flight in Azeroth, subject to riding
  and location requirements.
- Four-point profession skill gains and a two-second maximum for crafting, smelting, mining and skinning,
  while preserving faster casts.
- Tracked herb/mineral/tree minimap pings and sound, filtered by gathering skill and relevant tool requirements.
- Restored Jewelcrafting and Inscription for CoA classes. I confirmed that the Book of Artisans shows new
  recipes while I craft with it open.
- CoA characters learn Prospecting at level 5 or higher with at least 20 base Jewelcrafting. If you already
  meet both requirements and lack the spell, log back in to learn it.
- New characters learn their faction's Stones of Retreat and shared destinations on first login.
  Existing characters get a one-time catch-up.
- Target an enemy and use `/s .casttarget Dragon Leap`. The usual cooldown still applies.
- An opt-in World PvP pilot with autonomous bots using native War Mode, level balancing and repeat-attack limits.
- I confirmed in game that Warp replaces Warpdagger on the same button without adding a duplicate. Echo Rune and Echo Return passed server tests and still need an in-game check.
- A separate Bagnon sorting patch that groups sellable grey items first.
- A client character creation flow repair, confirmed in game to open creation without asking the player to choose the same realm twice.
- CoA Gear Advisor, a client-only addon with primary stat, armor and weapon guidance covering 21 custom classes and all 70 reviewed native specializations. It includes specialization planning, gear comparison tooltips and a movable button.
- Native Worldforged sparkles that disappear after collection, a reusable duration-stacking experience potion,
  and character-specific Gelkis/Magram choices, alongside the talent, appearance and dungeon fixes.
- Companion GM tools, resource display and dungeon tracker addons; a separate Ascension WeakAuras compatibility
  package; and instructions for optional CoAVolFog environmental graphics.

My reference realm runs 1,500 bots and supports twenty active characters on one account. The population
is an observed result on my system. More dungeon/class testing remains active, including authored bot talent
coverage beyond level 60. The December 26 server update passed focused checks for Prospecting, Stones of
Retreat and Dragon Leap. I still need to try all three in game.

The December 30 build adds herbs and copper around Shadowglen, brings storms to 12 more zones and
gives bots more varied scripted World chat. It also fixes the weapon that sticks out of Beetle Form
when a Venomancer attacks. All four passed server checks. I still need to try them in game.
The packaged installer still uses November 18.

This is a **source release with setup tools** for local play. You'll need Ubuntu/Linux or WSL2, Docker, and
your own compatible CoA client and matching extracted data. Data preparation still requires a separate
workflow; the release does not include a client, game-data download or automatic upgrade of an existing realm.
WeakAuras and environmental graphics have their own setup instructions.

- [Current server source and installation guide](https://github.com/AzerothLabWorks/coa-local-server)
- [Pinned November 18 source recipe](https://github.com/AzerothLabWorks/coa-local-server/blob/main/releases/g1-20261118/manifest.json)
- [Latest maintained source snapshot](https://github.com/AzerothLabWorks/coa-local-server/blob/main/snapshots/g1-20261230/README.md)
- [Four companion addon downloads](https://github.com/AzerothLabWorks/addons/releases/tag/g1-20261029)
- [CoA Gear Advisor 1.0.1 download](https://github.com/AzerothLabWorks/addons/releases/download/gear-advisor-1.0.1/CoAGearAdvisor-1.0.1.zip) and [release notes](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1)
- [WeakAuras for CoA download and setup](https://github.com/AzerothLabWorks/addons/blob/main/docs/weakauras-coa.md)
- [Playerbot guide, roles and mount behavior](https://github.com/AzerothLabWorks/coa-local-server/blob/main/docs/playerbots.md)
- [Test scope](https://github.com/AzerothLabWorks/coa-local-server/blob/main/docs/g1-verification.md) and [roadmap](https://github.com/AzerothLabWorks/coa-local-server/blob/main/docs/roadmap.md)

Credit goes to the upstream CoA/AzerothCore developers, mod-playerbots, Zyth's CoA Bots, Ascension
Sidekick for the authored gear-stat ordering that informs Gear Advisor, the WeakAuras and
Ascension addon contributors, and the graphics/community contributors whose work makes this possible.
This project focuses on integrating, testing and sharing the local setup and its improvements. We developed
and tested these integrations in collaboration with OpenAI Codex, using automated checks and ordinary gameplay
feedback. I'm sharing the work for anyone interested in using it for their own local project.

Feedback on installation and gameplay is welcome. Please include your release version and enough steps to
reproduce a problem so we can keep improving the shared build.
