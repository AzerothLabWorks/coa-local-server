# CoA Local Server — G1

Build a local **Conquest of Azeroth** realm with CoA-aware playerbots, Dungeon Finder support,
profession quality-of-life improvements, and companion client addons.

This project builds on [Conquest-of-AzerothCore/azerothcore-wotlk-coa](https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa),
[AzerothCore](https://www.azerothcore.org/), and the Playerbots community. It publishes a pinned,
reviewable version of the integration used by AzerothLabWorks. You supply the compatible game client
and extracted data; this repository does not contain a full client, character database, or game-data download.

**Latest deployed reference:** the [December 17 preservation snapshot](snapshots/g1-20261217/README.md),
based on upstream `e49fef4279e96d0de5ea087411461df7e432da7b` and deployed late on December 17 MST (December 18 UTC). It incorporates
314 upstream commits since the December 3 snapshot and retains all earlier local improvements. Recent
local repairs preserve Worldforged pickup identities, potion eligibility, Witch Hunter Stake compatibility,
bank-summon learning, ground-attack classification and taught-ability ownership. The reference realm
has 1,500 bots, 20-character selection and a Phoenix/MST day and night cycle.

**Packaged fresh installer:** [`g1-20261118`](releases/g1-20261118/manifest.json), based on upstream
`437cf5c65bbb003ae180e9239ed89756e3385579`. It retains its historical defaults and does not install the newer
snapshot automatically. The latest snapshot reconstructs the deployed source from public pins; a fresh
installation of that snapshot has not been qualified. See [changes and acceptance](docs/g1-improvements.md).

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
| Bot mount matching | Followers try the player's selected mount, including supported flying mounts such as Blossomback Arboon for Azeroth travel. |
| Dungeon groups | Tank/healer/DPS recruitment and LFG queues; Classic, Burning Crusade and Wrath enabled with entrance-level checks, completion/reward repairs and an optional objective tracker. |
| Bot interaction | Non-LLM ambient replies and party status messages, including recovery and resurrection callouts, with pacing limits. |
| Professions | Four-point crafting/gathering gains; crafting, smelting, mining and skinning capped at two seconds while preserving faster casts. Fishing's channel is unchanged. |
| Character progression | Native talent persistence, the Defiance/Hellfire Imp correction, improved Book of Artisans profession filtering, quest-display resynchronization, and restored original Blood Elf/Draenei starts. |
| Character selection | The reference realm's November 22 configuration enables 20 active characters on one account/realm using the existing scrolling client list. This is a separate [post-release configuration recipe](docs/character-slots.md), not a change to the frozen installer defaults. |
| Gathering alerts | Private minimap pings for eligible herbs, minerals and trees. Trees require Find Trees, sufficient Woodcutting, a learned gathering ability and a carried compatible axe. The snapshot includes Gathering Alerts 1.1.0. |
| Ground-target casting | Opt-in `.casttarget` accepts spell names or IDs for eligible learned ground-target attacks, including Falcon's Call and qualifying temporary attack summons. Movement and utility summons retain manual aiming; ordinary spell buttons and `/cast` are unchanged. |
| Outdoor escorts | Opt-in normal jogging for eligible player-bound escort travel, retaining authored pauses and combat behavior. |
| Weather pilot | Gradual rain in Stranglethorn, snow in Winterspring and sandstorms in Tanaris; other zones keep their normal weather. No new client effects or scripted thunder are added. |
| Server time | The reference realm uses [Phoenix/MST](docs/server-time.md) year-round, aligning daytime and nighttime with the player’s local clock. Daylight was confirmed in-game on December 18. |
| Experience potion | The vanity Potion of Experience variant uses a short reuse cooldown; additional potions extend duration while keeping the 25% bonus. Eligibility recognizes current and legacy Resilient Constitution data. |
| Centaur clan choices | Gelkis and Magram reputation remains character-specific instead of being raised by another character's rival clan choice. |
| Worldforged pickups | Native in-world sparkles identify uncollected pickups; receiving the item removes the sparkle and prevents another collection by that character. |
| Client compatibility | Reviewed talent-loader, range-library and wardrobe/vanity recipes; a Blood Elf female Scribe model repair retains full 3D set previews. The separate Venomancer recipe preserves incarnation eligibility in the matching client/server appearance data. |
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
- [Wardrobe model repair](client-patches/coa-wardrobe/README.md): the November 21 client fix, successful player testing,
  and a read-only audit for preserving it through client updates and recovery.
- [Venomancer incarnation compatibility](client-patches/coa-venomancer/README.md): a guarded recipe for the
  matching appearance data, using your own compatible client files.
- [Gathering Alerts 1.1.0](snapshots/g1-20261217/companion-gathering/addon/CoAGatheringAlerts): the three
  updated addon files for [tree alerts](docs/travel-gathering.md). The older addon release below remains unchanged.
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

The [three-zone weather pilot](docs/weather-pilot.md) was deployed to G1 on November 28 after passing its
rebuild, isolated native-server tests and startup checks. On December 4 the player observed a Tanaris
sandstorm and confirmed its immersive appearance. Stranglethorn rain, Winterspring snow, audio and measured
performance remain separate checks. It stays separate from historical recipes and defaults off for fresh installations.

The [latest snapshot manifest](snapshots/g1-20261217/manifest.json) records public source pins, cumulative patches,
exact source trees, companion files and reviewed reference settings. The
[installer manifest](releases/g1-20261118/manifest.json) separately freezes its own source and data compatibility.
[Release maintenance](docs/g1-updates.md) explains how new changes become
repeatable releases. Keep fixes small, include relevant tests and report the exact release and reproduction steps.
Do not attach passwords, account dumps, saved variables or a complete client to bug reports.

Starting with the next G1 rebuild, [live deployment requires a fresh user credit check](docs/g1-updates.md#credit-checkpoint-before-live-deployment).
Prepare and test separately while G1 remains playable; wait for credit-check confirmation before live shutdown,
migrations or cutover, with reserve for startup, verification and recovery.

Read [verification](docs/g1-verification.md) before claiming a change is tested. Native server checks use
the upstream `tools/verify_all.py` entry point. Installer and addon checks have separate scopes.
The December 17 update passed its reviewed deployment gate, including fresh final-save recovery rehearsal,
188 qualified migrations, 1,500-bot startup and retained progression checks. The December 18 timezone
correction also passed startup and player daylight acceptance. The verification guide records unavailable
profiles, test-fixture corrections, remaining gameplay checks and the older shutdown assertion separately.

Original release tooling is provided under GPL-2.0-or-later. Existing components retain their own notices and
terms; see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
