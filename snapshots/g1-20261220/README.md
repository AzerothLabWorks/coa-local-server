# G1 December 20 preservation snapshot

This snapshot preserves the focused December 20 server deployment on the same upstream revision as the
[December 17 snapshot](../g1-20261217/README.md). It includes the restored professions, live Book of Artisans refresh,
World PvP pilot and their regression fixtures. The cumulative patches also retain the earlier source and Playerbots
improvements. The immutable [`g1-20261118`](../../releases/g1-20261118/manifest.json) remains the packaged fresh
installer.

## What's included

- Jewelcrafting and Inscription are available again for CoA custom classes with
  `CoA.Professions.AllowJewelcraftingAndInscription = 1`. Training through the Book of Artisans, Scroll and
  eligible trainers follows normal profession, expansion, rank and recipe requirements. Existing profession
  advancement and reusable starter-tool delivery are preserved.
- The open Book of Artisans refreshes its native trainer list when profession skills or character level change.
  The [CoAArtisansRefresh 1.0.0 companion](../../client-patches/coa-artisans-refresh/README.md) and the server's
  `COA_ARTISANS` protocol are required together. Replies are limited to the player's own living, interactable Book
  and requests are throttled. Normal trainers retain their original behavior.
- The opt-in World PvP pilot selects a stable 25% cohort of eligible autonomous random bots at level 20 or above.
  War Mode changes happen while safely rested. Open-world attack initiation observes native PvP legality, opposing
  factions, protected locations, a four-level difference limit and a five-minute per-target repeat-initiation
  cooldown. Manually selected modes, player-led parties and ordinary defensive and instanced PvP remain supported.
  Disabling the pilot or reducing participation returns pilot-managed bots to PvE as they become safely rested.
- The previous G1 reference settings remain in effect, including the 1,500-bot population, twenty active character
  slots, four-point profession skill gains, two-second profession cast cap and Phoenix game-service time. The
  [December 17 snapshot](../g1-20261217/README.md) records the earlier source, migration and gameplay improvements.
- The independent [Bagnon sorting package](../../client-patches/coa-bagnon-sort/) is available for the compatible
  client. Its installation and verification are documented separately from the server patches.

## Reconstruct the source

Use separate new directories and keep the current realm playable during source preparation. The cumulative patches
include the historical and December 20 focused changes. Applying the individual overlays as well would duplicate
those changes.

```bash
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261220
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach e49fef4279e96d0de5ea087411461df7e432da7b
git -C g1-source apply --index "$SNAPSHOT/core.patch"
git -C g1-source write-tree
# Expected: fb2350dac8683e97f15568377708daca60a0da77

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots write-tree
# Expected: 38597398a5842492f78366165fa4ebfb658b300f
```

Publication reproduced both trees using the public pin objects fetched on December 18. The core matches local
qualified revision `6eeac317cf1d9d304c77ad3624eae99cbd9b0f43`. The Playerbots tree matches the content and executable
modes of all 1,563 files of the retained module, with no extra files. The previous core snapshot plus the three
focused core patches reconstructs the same cumulative tree. Compiler output can differ across hosts.

The readable `mod-local-profession-tools` copy is part of `core.patch`. The matching
[Gathering Alerts 1.1.0 companion](companion-gathering/) and its fixture remain preserved. For its source harness,
set `COA_GATHERING_COMPANION_DIR` to the absolute path of `companion-gathering`. Install that addon's directory and
the separate `CoAArtisansRefresh` directory on a closed compatible client, preserving existing addon settings.
Review each companion's manifest before installing.

The [management recovery bundle](management/README.md) retains the previous manager and lifetime keeper sources.
Bind the templates to the actual installation and retain the active management routing.

## Reference settings and qualification

The [manifest](manifest.json) records the exact public pins, payload hashes and world binary identity.
The [reference settings](reference-settings.json) include 121 reviewed assignments verified against the retained
runtime. Merge these settings into the appropriate qualified configuration. Keep the previous listed defaults and
Phoenix game-service time; the database continues to use UTC.

The December 20 focused deployment completed 9 source checks, the incremental build, a CTest entry, the isolated
Playerbots policy harness, 17 native cases with 527 assertions across enabled and disabled profiles, and 102 Lua
companion assertions. The isolated startup smoke observed 32 random bots, six cohort members, five managed War Mode
states saved and zero nonparticipant War Mode states. Startup with all 1,500 bots and normal realm readiness passed
after the authorized cutover. The combined update applied no database migrations. See
[deployment evidence](deployment-evidence.json) for corrected fixture scope and preservation checks and
[publication checks](publication-checks.json) for the exact reconstructed trees and file comparisons.

The December 17 snapshot retains the broader prior qualification and its limitations. In-game profession training,
the live trainer window, actual world PvP encounters and the safety boundaries remain player acceptance checks.
The final automated results include scoped native fixtures and simulated Lua events. A fresh install remains unqualified.

Historical SQL in the cumulative patch documents source changes. Qualify each realm's migration plan against its
current schema, ledger and data before applying migrations. Preserve current character and bot state, including
progress earned after earlier backups. Private accounts, game archives, credentials and raw operational records
are excluded. Follow the [G1 update process](../../docs/g1-updates.md) for future builds and recoveries.
