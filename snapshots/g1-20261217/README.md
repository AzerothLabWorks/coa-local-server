# G1 December 17 preservation snapshot

The December 17 refresh was deployed late on December 17 Phoenix time. The December 18 configuration
correction aligns the same qualified binaries with local MST. This cumulative source-preservation snapshot
includes both refreshes since December 3 (181 upstream commits through December 11 and 133 more through
December 17), the retained local source and Playerbots integration, and the matching client companion.
The immutable [`g1-20261118`](../../releases/g1-20261118/manifest.json) remains the packaged fresh installer.

## What is preserved

- The existing 1,500 bots and authored profiles, social and travel behavior, twenty active characters,
  four-point profession gains, two-second profession cast cap, Dungeon Finder, quest and talent fixes,
  Worldforged collection tracking, original Blood Elf and Draenei starts, ground-target attack macros,
  outdoor escort jogging, skill-aware herb/mineral/tree alerts and three-zone weather pilot.
- December 11 local integration retains explicit talent choice ownership during upstream progression
  synchronization, adapts Playerbots database lifecycle hooks, recognizes modern and legacy experience-potion
  eligibility markers, keeps Chronomancer Slipstream manually aimed, teaches owned bank-summon abilities
  through their dedicated acquisition path, and preserves Witch Hunter Stake compatibility with legacy data.
- December 11/17 Worldforged compatibility preserves collection identity and authored loot through reviewed
  position and migration adaptations. December 17 also prevents taught temporary abilities from falsely
  counting as their own replacements, retaining legitimate ranked replacement behavior. Regression tooling
  covers the preserved client-data fingerprints, native fixtures, SQL identity and exact database precision.
- Phoenix time on both game services (`TZ=America/Phoenix`), with the database continuing to use UTC.
  The player confirmed daylight after login. See [server time](../../docs/server-time.md).
- The separate wardrobe, Venomancer, WeakAuras, graphics and management recovery recipes remain preserved.
  The old personal bank-tab expansion request remains deferred. The bank summon repair is independent.

See [improvements and acceptance](../../docs/g1-improvements.md) for upstream player-facing changes and
[verification](../../docs/g1-verification.md) for the actual qualification scope and remaining checks.

## Reconstruct the source

Use separate new directories. These commands prepare source. They require Git and access to the public
pins, and leave the running realm and client alone. The cumulative patches include the earlier local
changes, so additional historical overlays would duplicate them.

```bash
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261217
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach e49fef4279e96d0de5ea087411461df7e432da7b
git -C g1-source apply --index "$SNAPSHOT/core.patch"
git -C g1-source write-tree
# Expected: d044a905f0d649253a7815ba9bbbeb397046ca9d

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots write-tree
# Expected: bb1b7a6b5661fe6ea9eb1cde2f1a8c9c92746b09
```

Both exact tree hashes were independently reproduced from fetched public pins. The core tree corresponds
to qualified local commit `f5e31d87ccb829d645e8817ddb1ff74e859d8934`. All 1,559 Playerbots files and
executable modes were verified against the retained build source. The module has one changed file since
December 3, adapting its database lifecycle to the upstream API. Native source and build checks were completed
before the reference deployment. Reproducing the tree does not promise identical compiler output on a different host.

The readable `mod-local-profession-tools` module copy is already included in `core.patch`. The server source
now keeps addon-owned files separately from its own tree. The exact [Gathering Alerts 1.1.0 companion](companion-gathering/)
contains three unchanged addon files, its Lua regression fixture and documentation. For the source harness, set
`COA_GATHERING_COMPANION_DIR` to the absolute path of `companion-gathering`. Install the addon from its
`addon/CoAGatheringAlerts` directory on a closed compatible client, retaining existing addon settings.
The companion manifest records its historical source and payload hashes.

The [management recovery bundle](management/README.md) retains the identical manager and lifetime keeper
logic from December 3. Bind the templates to the actual installation and review the routing. Keep the
existing active marker and runtime profile current when recreating containers. These are recovery sources.

## Reference settings and qualification boundaries

The [manifest](manifest.json) records public pins, payload hashes and the deployed world binary identity.
The [reference settings](reference-settings.json) include the 117 previously reviewed assignments, all verified
against the current runtime, the gathering module's inherited default, and Phoenix game-service environment.
Merge the settings into the appropriate qualified runtime. The snapshot's installers and migration history have
separate scope. Do not enable deferred features by copying new upstream defaults wholesale.

The December 11 refresh applied 207 qualified migrations; December 17 applied 188. The final December 17
qualification included 105 source checks, 78 focused harness checks, 304 focused native scenarios with 4,560
assertions, an exact final-save restore across 667 tables including 142 FLOAT-bearing tables, successful repeat
import without changes, and startup with all 1,500 bots. See [deployment evidence](deployment-evidence.json)
for limitations including scoped mechanical coverage and metadata display exceptions. The December 18 clock
restart preserved the same binaries, schema, character progression and bot identities. The player confirmed
normal afternoon daylight. General class/dungeon coverage and the remaining weather checks are still open.

Historical SQL in the cumulative patch documents source changes. Each existing realm needs its own qualified
ordered migration plan, including current ledger identities, checksums, data preservation and a safe recovery
path. Thirteen optional Azzar migrations were deferred. Preserve the original backup and later progression;
never replay historical SQL blindly or restore older player data over current progress. The live reference's
private account data, database/terrain/client archives, credentials and operational control records are excluded.
Follow the [G1 update process](../../docs/g1-updates.md), including the fresh credit check before rebuilt
candidate cutover. A fresh installer of this snapshot still needs independent qualification.
