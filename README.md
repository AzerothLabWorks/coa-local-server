# CoA Local Server — G1

Build a local **Conquest of Azeroth** realm with CoA-aware playerbots, Dungeon Finder support,
profession quality-of-life improvements, and companion client addons.

This project builds on [Conquest-of-AzerothCore/azerothcore-wotlk-coa](https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa),
[AzerothCore](https://www.azerothcore.org/), and the Playerbots community. It publishes a pinned,
reviewable version of the integration used by AzerothLabWorks. You supply the compatible game client
and extracted data; this repository does not contain a full client, character database, or game-data download.

## December 30 G1 update

**[Get the deployed source](snapshots/g1-20261230/README.md)** · [What to test in game](snapshots/g1-20261230/README.md#playtest-checklist) · [Server checks](docs/g1-verification.md#december-30-deployment)

- **Night Elf gathering.** Look for Peacebloom and Silverleaf along the path from Aldrassil toward
  Dolanaar. Try the slopes near Shadowthread Cave for Copper Veins. Five pools rotate through 34
  locations, with up to six herbs and four veins active at once.
- **Venomancer Beetle Form.** Your weapon should stay hidden when you attack and reappear in normal
  form. You keep the weapon equipped throughout.
- **[Weather](docs/weather-pilot.md#where-to-look).** Twelve more zones now get storms, bringing the
  total to 15. Look for rain in Darkshore, snow in Dun Morogh and sandstorms in the Badlands.
- **[World chat](docs/playerbots.md#world-chat).** Bots have four speaking styles, can comment on
  local weather and sometimes answer another bot. All lines are scripted.

G1 passed 285 automated gameplay assertions and came back online with 1,500 bots. **In-game testing
of these four changes is pending.** Existing G1 players can log in with the same client.

## December 26 highlights

- **Jewelcrafting.** At level 5 with 20 base Jewelcrafting, CoA characters automatically learn
  **Prospecting**. Already past that point? Log back in to recover the missing spell without
  relearning the profession.
- **Stones of Retreat.** New characters learn their faction's destinations and shared hubs on first
  login. Existing characters learn any missing destinations once. Your saved buttons stay in place.
- **Dragon Leap.** Select a living enemy in view and use `/s .casttarget Dragon Leap` to aim at its
  position. The usual range and cooldown rules apply.

The server checks passed for the December 26 changes. [In-game checks are pending](snapshots/g1-20261226/README.md#check-in-game).
Players have already confirmed the Book of Artisans refresh and [Warpdagger's same-button swap](snapshots/g1-20261224/README.md#check-the-action-bar-in-game).
Echo Rune still awaits in-game confirmation.

The December 26 refresh included 146 upstream commits. G1 still uses Phoenix time,
1,500 bots and twenty active character slots. The December 20 update restored
Jewelcrafting and Inscription, added live Book of Artisans refresh with its companion addon, and
introduced an opt-in World PvP pilot. The separate Bagnon inventory patch groups sellable grey items first.

On December 23 the reference client received a [character creation flow repair](client-patches/coa-character-creation/README.md);
the player confirmed direct entry into creation without selecting the realm again. The reference client also has
[CoA Gear Advisor 1.0.1](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1), a standalone specialization and gear comparison addon.

**Packaged fresh installer:** [`g1-20261118`](releases/g1-20261118/manifest.json), based on upstream
`437cf5c65bbb003ae180e9239ed89756e3385579`. It retains its historical defaults and does not install the newer
snapshot automatically. The [current snapshot](snapshots/g1-20261230/README.md) lets you reconstruct the deployed source
from public pins. A fresh installation of the December 30 source still needs qualification. See [changes and acceptance](docs/g1-improvements.md).

The recipe freezes source and patches rather than following upstream `main` during installation.
[Verification](docs/g1-verification.md) distinguishes source/package checks, the deployed realm's tests,
and fresh-install evidence. The November recipe passed an isolated empty-database and native startup probe
using its qualified binaries. The October 29 clean public build remains a separate historical checkpoint;
the current probe did not repeat a clean build or the complete public install command.
For a reusable introduction with links and scope, see the [community announcement](docs/community-announcement.md).

## Start here

1. Read the [installation prerequisites](docs/g1-installation.md#prepare-the-host-and-data). You need a
   compatible CoA client and matching extracted data before installing; this repository does not acquire them.
   The data-preparation workflow is not yet a complete newcomer setup guide.
2. On Ubuntu/Linux or Ubuntu in WSL2, run the read-only installation check below. Continue only when its
   release, data, Docker and port checks pass. Use a new runtime directory for this fresh-install recipe.
3. Follow [account creation and connection](docs/g1-installation.md#create-your-account-and-connect), then
   choose any [optional client addons and repairs](docs/client-setup.md). They are separate from server installation.

The reference setup is Windows 11 with Ubuntu in WSL2 and a separately supplied compatible Windows client.
See [verification](docs/g1-verification.md) for the difference between automated checks, fresh-server startup,
and gameplay observed on the existing reference realm.

## Improvements

| Area | Included behavior |
| --- | --- |
| CoA playerbots | CoA classes and authored specialization profiles, role-based recruitment, combat, recovery, following and mounted travel. |
| World PvP pilot | A stable 25% cohort of eligible autonomous random bots at level 20 or higher adopts native War Mode while rested, with four-level initiation limits, five-minute repeat-attack protection and existing native PvE/safe-town protections. [Pilot details](docs/playerbots.md#world-pvp-pilot). |
| Bot mount matching | Followers try the player's selected mount, including supported flying mounts such as Blossomback Arboon for Azeroth travel. |
| Dungeon groups | Tank/healer/DPS recruitment and LFG queues; Classic, Burning Crusade and Wrath enabled with entrance-level checks, completion/reward repairs and an optional objective tracker. |
| Bot interaction | Non-LLM ambient replies and party status messages, including recovery and resurrection callouts, with pacing limits. |
| Professions | Four-point crafting/gathering gains; crafting, smelting, mining and skinning capped at two seconds while preserving faster casts. Fishing's channel is unchanged. CoA characters can train Jewelcrafting and Inscription. [Prospecting](source-patches/coa-g1-prospecting.patch) unlocks at level 5 with 20 base Jewelcrafting. The companion Artisans addon refreshes visible trainer recipes and ranks after skill or level changes. |
| Runemaster action bars | Warpdagger and Echo Rune use their original buttons for Warp and Echo Return. [Update from December 20](snapshots/g1-20261224/README.md#update-a-december-20-source-tree) or use the [current cumulative snapshot](snapshots/g1-20261230/README.md). |
| Stones of Retreat | On first login or one-time catch-up, player characters learn their faction's stones and shared destinations. [Eligibility and settings](snapshots/g1-20261226/README.md#reference-settings). |
| Character progression | Native talent persistence, the Defiance/Hellfire Imp correction, improved Book of Artisans profession filtering, quest-display resynchronization, and restored original Blood Elf/Draenei starts. |
| Character selection | The reference realm's November 22 configuration enables 20 active characters on one account/realm using the existing scrolling client list. This is a separate [post-release configuration recipe](docs/character-slots.md), not a change to the frozen installer defaults. |
| Character creation | [Client realm-selection repair](client-patches/coa-character-creation/README.md) resolves missing realm advertisements before opening creation, resumes on the sole eligible connected realm and protects against overlapping screen transitions. Player confirmed direct creation entry. |
| Gear guidance | [CoA Gear Advisor 1.0.1](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1) covers 21 custom classes and 70 native specializations, with primary attributes, stat priority tiers, armor and weapon advice, specialization planning, equipped-item tooltips and a movable launcher. |
| Gathering alerts | Private minimap pings for eligible herbs, minerals and trees. Trees require Find Trees, sufficient Woodcutting, a learned gathering ability and a carried compatible axe. The snapshot includes Gathering Alerts 1.1.0. |
| Ground-target casting | Opt-in `.casttarget` accepts spell names or IDs for eligible learned ground-target attacks, including Falcon's Call and qualifying temporary attack summons. Dragon Leap supports a selected enemy. Other movement spells and utility summons retain manual aiming; ordinary spell buttons and `/cast` are unchanged. |
| Outdoor escorts | Opt-in normal jogging for eligible player-bound escort travel, retaining authored pauses and combat behavior. |
| Weather pilot | [15 zones](docs/weather-pilot.md#where-to-look) with gradual rain, snow or sandstorms. Other zones keep their usual weather. |
| Night Elf gathering | [Shadowglen and the Dolanaar road](snapshots/g1-20261230/README.md#night-elf-gathering) have beginner herbs and copper alongside existing trees. |
| Venomancer Beetle Form | Hides weapon attachments when combat draws the equipped weapon. |
| World chat | [Scripted bot conversations](docs/playerbots.md#world-chat) use local context, limit repeated lines and allow one delayed follow-up. |
| Server time | The reference realm uses [Phoenix/MST](docs/server-time.md) year-round, aligning daytime and nighttime with the player’s local clock. Daylight was confirmed in-game on December 18. |
| Experience potion | The vanity Potion of Experience variant uses a short reuse cooldown; additional potions extend duration while keeping the 25% bonus. Eligibility recognizes current and legacy Resilient Constitution data. |
| Centaur clan choices | Gelkis and Magram reputation remains character-specific instead of being raised by another character's rival clan choice. |
| Worldforged pickups | Native in-world sparkles identify uncollected pickups; receiving the item removes the sparkle and prevents another collection by that character. |
| Client compatibility | Reviewed talent-loader, range-library and wardrobe/vanity recipes; a Blood Elf female Scribe model repair retains full 3D set previews. The separate Venomancer recipe preserves incarnation eligibility in the matching client/server appearance data. |
| Inventory sorting | [Bagnon vendor-trash-first patch](client-patches/coa-bagnon-sort/README.md) groups sellable grey items first while preserving ordinary item ordering, specialty-bag boundaries and bank sorting. |
| Optional client tools | CoA GM Command Center, LFG Tracker, Gathering Alerts, Resource Monitor, a separately packaged Ascension WeakAuras fork, and a separate fog/water graphics setup. |

The reference realm runs **1,500 bots**, expanded additively with 71–72 online bots per CoA class at qualification.
Race and level variety is approximate, and existing bots were preserved. This is not a hardware guarantee.
The table describes the current reference realm; follow each feature's preservation guide when comparing
it with the older fresh installer.
Read the [improvements and acceptance record](docs/g1-improvements.md) for what has actually been tested and
the [roadmap](docs/roadmap.md) for active work and deferred ideas. Not every class, spell or dungeon is certified.
The [playerbots guide](docs/playerbots.md) explains the compiled integration, party commands, mount matching
and flight restrictions.

## Requirements

- Ubuntu/Linux with Python 3.11+, Git and Docker Engine; Windows 11 with Ubuntu in WSL2 is the reference workflow.
- Sufficient disk space for source, a C++ build, compatible map data, and database backups. Keep the runtime on
  the Linux filesystem rather than inside `/mnt/c`.
- The compatible CoA DBC set and matching `maps`, `vmaps`, and `mmaps`. The installer validates the release's
  DBC fingerprints. Stock WotLK data is not a substitute.
- An existing CoA client. The optional Windows client tools use PowerShell 7 and/or Python 3 as documented.

## Install a new server

From Ubuntu/WSL2, choose a **new** runtime directory. `--data-dir` identifies the base game-data directory;
`--dbc-dir` and `--terrain-dir` may identify separately prepared data sets.

```bash
git clone https://github.com/AzerothLabWorks/coa-local-server.git
cd coa-local-server

python3 scripts/g1.py check \
  --dir ~/coa-g1 \
  --data-dir /path/to/compatible/data \
  --dbc-dir /path/to/compatible/dbc \
  --terrain-dir /path/to/matching/terrain \
  --bots 1000
```

Review the check result, then repeat with `install` instead of `check`. The installer verifies the pinned
source and patches, builds the server, initializes a new isolated database, and starts the selected realm.
It refuses an existing runtime directory. Different installations have separate storage and must use available ports.
Initial compilation and bot creation take time; follow the installation output and health checks.

For a step-by-step explanation, account creation and recovery, see [installation and management](docs/g1-installation.md).
The earlier `scripts/install-coa.sh` describes a different, historical build; do not mix its patches or database
bootstrap with this release. See [legacy builds](docs/legacy-builds.md).

## Daily management

```bash
python3 scripts/g1.py status --dir ~/coa-g1
python3 scripts/g1.py logs --dir ~/coa-g1
python3 scripts/g1.py stop --dir ~/coa-g1
python3 scripts/g1.py start --dir ~/coa-g1
python3 scripts/g1.py update-check --dir ~/coa-g1
```

Backups and upgrades are distinct operations. The tooling supports fresh installation and managed backups;
it does not silently migrate an existing server to arbitrary new upstream commits.
See [updates and preservation](docs/g1-updates.md).

The [20-character guide](docs/character-slots.md) explains the two limits that must stay aligned, the
read-only configuration audit, and how to preserve this improvement during future updates. Historical
release manifests retain their original ten-active-character setting.

## Client setup

- [Client compatibility and optional graphics](docs/client-setup.md): version-aware patch preparation, backup and rollback.
- CoA Gear Advisor 1.0.1 ([download ZIP](https://github.com/AzerothLabWorks/addons/releases/download/gear-advisor-1.0.1/CoAGearAdvisor-1.0.1.zip),
  [release and checksums](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1)).
  Open with `/coagear`, `/gearadvisor`, or the movable Gear Advisor button. The
  [reviewed reference source and tests](client-addons/CoAGearAdvisor/README.md) record its G1 data and test scope.
- [Character creation flow repair](client-patches/coa-character-creation/README.md): post-release, version-pinned
  client patch for the unnecessary realm-selection loop, with 124 Lua checks and player acceptance.
- [Wardrobe model repair](client-patches/coa-wardrobe/README.md): the November 21 client fix, successful player testing,
  and a read-only audit for preserving it through client updates and recovery.
- [Venomancer incarnation compatibility](client-patches/coa-venomancer/README.md): a guarded recipe for the
  matching appearance data, using your own compatible client files.
- [Gathering Alerts 1.1.0](snapshots/g1-20261230/companion-gathering/addon/CoAGatheringAlerts): the three
  updated addon files for [tree alerts](docs/travel-gathering.md). The older addon release below remains unchanged.
- [Book of Artisans live refresh](client-patches/coa-artisans-refresh/README.md): companion addon for the December 20 server protocol.
- [Bagnon inventory sorting](client-patches/coa-bagnon-sort/README.md): version-pinned Bagnon 2.13.4 patch and tests.
- [AzerothLabWorks addons](https://github.com/AzerothLabWorks/addons): matching `g1-20261029` CoA addon packages and their installer.
  Ready-made ZIPs and checksums are available on the [addon release page](https://github.com/AzerothLabWorks/addons/releases/tag/g1-20261029).
- [WeakAuras on CoA](https://github.com/AzerothLabWorks/addons/blob/main/docs/weakauras-coa.md): installation,
  source attribution, and testing guidance for the separate
  [5.21.2-alw.1 package](https://github.com/AzerothLabWorks/addons/releases/tag/weakauras-coa-5.21.2-alw.1).
  The addon package and the shared client range-library repair are separate steps. Personal aura definitions
  and account settings are not included.
- Gathering Alerts and LFG Tracker require their matching server components. The GM addon requires server-granted
  GM permissions and explicit character/realm opt-in.

## Development and contributions

The [December 30 snapshot](snapshots/g1-20261230/README.md) includes cumulative patches for both
repositories and smaller patches for developers already on the exact December 26 trees. World chat
requires the matching core and Playerbots versions. Review the [gathering update](snapshots/g1-20261230/README.md#database-upgrade)
on a restored copy before applying it to an existing realm.

The [latest snapshot manifest](snapshots/g1-20261230/manifest.json) records public source pins, cumulative patches,
exact source trees, companion files and reviewed reference settings. The
[installer manifest](releases/g1-20261118/manifest.json) separately freezes its own source and data compatibility.
[Release maintenance](docs/g1-updates.md) explains how new changes become
repeatable releases. Keep fixes small, include relevant tests and report the exact release and reproduction steps.
Do not attach passwords, account dumps, saved variables or a complete client to bug reports.

[Prepare and test G1 updates](docs/g1-updates.md#before-live-deployment) while the realm stays playable.
Wait for the agreed maintenance window and check for active players before taking G1 offline.

Read [verification](docs/g1-verification.md) before claiming a change is tested. Native server checks use
the upstream `tools/verify_all.py` entry point. Installer and addon checks have separate scopes.
The [December 26 deployment](snapshots/g1-20261226/deployment-evidence.json) passed backup restoration, repeat import,
character preservation and realm readiness checks. The December 17 update passed its reviewed deployment gate,
including fresh final-save recovery rehearsal,
188 qualified migrations, 1,500-bot startup and retained progression checks. The December 18 timezone
correction also passed startup and player daylight acceptance. The December 20 focused rebuild passed
527 native gameplay assertions, 102 Artisans Lua assertions, the World PvP policy harness and an isolated
32-bot startup test. The realm resumed with 1,500 bots and preserved progression. The independent Bagnon
patch passed 2,198 offline Lua assertions. The December 23 character creation flow repair passed 124 Lua
assertions and the player confirmed that creation opens without selecting the realm again. The intermittent
native customization crash remains a separate observation item. Gear Advisor 1.0.1 passed 760 simulated
Lua assertions, and the reference player accepted the original advisor and Riftblade planning tooltip. The
movable launcher awaits rendered-client confirmation. The verification guide records pending
player acceptance, unavailable profiles, test-fixture corrections, remaining gameplay checks and the older shutdown assertion separately.

Original release tooling is provided under GPL-2.0-or-later. Existing components retain their own notices and
terms; see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
