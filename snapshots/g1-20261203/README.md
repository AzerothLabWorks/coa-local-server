# G1 December 3 preservation snapshot

This cumulative snapshot preserves the deployed G1 source after the December upstream refresh, including
all retained local improvements. The update completed on December 4; its frozen release identifier remains
`g1-20261203`. Publication is source and documentation work, without a new build or changes to the running
realm. The packaged fresh installer remains the immutable
[`g1-20261118`](../../releases/g1-20261118/manifest.json) recipe.

## Changes since the previous snapshot

- 146 upstream commits through `168e64e0baa718f3aa03faa748746f4fb62d1599`, plus the retained local integration.
- Named ground-target attack summons, including the player-tested Falcon's Call macro. The command admits
  qualifying temporary offensive summons; movement, utility summons, pets, totems and friendly ground effects
  remain excluded. Normal spell buttons retain manual aiming.
- Repaired native test fixtures, trainer SQL replay, readiness contracts, portable harnesses and owned-data
  conformance guards. Fingerprint variants describe compatible data; game assets are not distributed.
- Local compatibility fixes retain the Felsworn Inner Demon dummy-effect carrier and start newly spawned
  Corla Nether Beams when she is already in combat.
- Reviewed supplemental SQL for retained Worldforged content, UBRS normal health, the known Alenna
  prerequisite and the owned-data gear floor. These are source history, **not a reusable live migration plan**.
- [Management recovery sources](management/README.md), including the WSL lifetime keeper, separately from the
  compiled game source and the public fresh installer.

The snapshot retains 1,500 bots, twenty active character slots, four-point profession gains, the two-second
profession cast cap, bot profiles/chat/mount following, dungeon objectives, quest synchronization, experience
potions, centaur reputation, Worldforged collection, original Blood Elf/Draenei starts, escort jogging,
mineral/herb/tree alerts and the three-zone weather pilot. Existing wardrobe, Venomancer, WeakAuras and graphics
recipes remain independently versioned. See [improvements and acceptance](../../docs/g1-improvements.md).

## Reconstruct source in new directories

Set `SNAPSHOT` to this directory's absolute path. Use new directories with enough space. These commands
prepare source only: they do not build, install, apply SQL, connect to databases or alter a running realm.
Do not layer historical release patches on top of this cumulative snapshot.

```bash
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261203
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach 168e64e0baa718f3aa03faa748746f4fb62d1599
git -C g1-source apply --index "$SNAPSHOT/core.patch"
git -C g1-source write-tree
# Expected: a238aa350c366549b2e6fd50afcc10d3d670c78f

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots write-tree
# Expected: 7d875da10cbd1be4bb94055764457e8c777fe9e3
```

Require both exact tree hashes: they cover paths, contents and executable modes. The qualified local core
commit is `c00cd8fcec2e3d9317115fc4fb8acd65b68a3871`; its private intermediate commit history is not needed.
The separate Playerbots tree covers all 1,559 retained module files and is unchanged from November 28.
The core patch already includes the profession module, Destiny Weaver and Worldforged integration.
The readable `mod-local-profession-tools` copy supplies the three Gathering Alerts 1.1.0 companion files;
do not apply it as a second overlay. Preserve player addon settings and install client files only when closed.

The [manifest](manifest.json) pins all payload hashes and the deployed binary identity. Publication fetched
the exact public revisions into new bare repositories and reconstructed both trees. The complete deployed
Playerbots file set and modes were independently checked. Identical binary hashes are not promised across
different build environments; binaries are not distributed here.

## Configuration, migration and recovery boundaries

[`reference-settings.json`](reference-settings.json) lists 117 reviewed non-secret assignments and the
gathering module's inherited default. All assignments matched the current deployment at publication. Merge
them into the proposed configuration after inspecting actual load paths and environment overrides; do not
replace whole configuration files or reset/reseed bots to force a distribution.

Follow [updates and preservation](../../docs/g1-updates.md), the reconstructed source's `AGENTS.md` and
`tools/verify_all.py`. SQL in the patch is not an ordered migration plan. The deployed realm qualified
391 upstream updates and four local supplements against its particular schema, ledgers and owned data.
Another realm needs its own identity/checksum and preservation review. Never rehash historical ledgers,
blindly replay SQL, restore old character data over later progress, or enable automatic updates as a shortcut.

Private backups, credentials, account/character data, client archives and deployment-bound scripts are
excluded. A fresh installation needs separate bootstrap, build, database and native runtime qualification
before this snapshot can become an installer release. Recovery must consider schema compatibility and
player writes after a backup; an older binary alone is not a safe rollback plan.

## Evidence and remaining checks

The deployed worldserver SHA-256 is
`84d8979bcdb4aa31bfc6cf9f920eee5d256f4e6e504bdd3e151221a682fe2bfe`.
The [deployment evidence summary](deployment-evidence.json) and
[verification guide](../../docs/g1-verification.md#latest-deployed-source-preservation-g1-20261203)
separate source, build, focused/native, migration and startup evidence. They retain original failures and
unavailable checks rather than describing every case as an original pass. Publication checks are recorded
in [publication-checks.json](publication-checks.json); they do not rerun the deployment or prove rendered gameplay.

Player acceptance covers escort jogging and the named Falcon's Call macro. On December 4 the player
observed a Tanaris sandstorm and confirmed its immersive appearance. Stranglethorn rain, Winterspring
snow, weather audio/performance and complete cycle checks remain separate follow-ups, alongside tree
alerts and broader new upstream gameplay. The report of forty minutes in Stranglethorn without a heavy
storm remains open; this refresh did not change its cadence. The old binary's aura-cleanup assertion
during shutdown also remains unresolved and is not claimed fixed by this release.
