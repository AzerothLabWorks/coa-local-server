# G1 November 28 preservation snapshot

This cumulative snapshot preserves the source and reviewed settings of the deployed G1 reference realm.
It reconstructs the qualified source from public upstream revisions without private intermediate commits.
It is **not a new fresh-install release**. `scripts/g1.py` still defaults to the immutable
[`g1-20261118`](../../releases/g1-20261118/manifest.json) installer recipe.

## What is preserved

- The November 25 upstream refresh and all retained local bot, dungeon, progression and profession work.
- 1,500 bots, twenty active character slots, four-point profession gains and the two-second profession cap.
- Original Blood Elf/Draenei starting zones, Worldforged collection compatibility and the experience-potion repair.
- Spell-ID/name `.casttarget` support for eligible ground-target spells, with ordinary manual casting retained.
- Opted-in weather cycles in Stranglethorn, Winterspring and Tanaris.
- Eligible outdoor escorts jogging, plus skill/tool-aware tree minimap alerts and Gathering Alerts 1.1.0.
- References to the independently versioned wardrobe and Venomancer client compatibility recipes.

See [improvements and acceptance](../../docs/g1-improvements.md) for the distinction between automated
checks, player observations and remaining gameplay follow-ups. Client graphics and earlier client fixes
remain in their existing `client-patches` directories; no client assets are included here.

## Reconstruct source in new directories

Use a new parent directory with enough space. The commands below prepare source only. They do not build,
install, connect to a database, apply SQL or change a playable realm. Set `SNAPSHOT` to this directory's
absolute path in your repository checkout; do not layer the historical release or incremental patches on top.

```bash
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261128
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach 6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa
git -C g1-source apply --index "$SNAPSHOT/core.patch"
git -C g1-source write-tree
# Expected: 0eab9fd7716e96825d16969ece39af99a3aaa0a6

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots write-tree
# Expected: 7d875da10cbd1be4bb94055764457e8c777fe9e3
```

Require both exact Git tree hashes: they cover paths, source bytes and file modes. The local compiled source
commit was `2b3fd610810a3e87eff32ee76ebcfec7935186ef`; this public reconstruction need not have that private
commit history to reproduce its source tree. The playerbot module has a separate tree. The reconstructed core
source tree already includes `mod-local-profession-tools`, `mod-destiny-weaver` and `mod-worldforged-pickups`. Do not add the
profession overlay a second time. Its copy here is for readable inspection and the three companion addon files.

The [manifest](manifest.json) records payload SHA-256 hashes, expected source trees and binary identity.
`python3 -B tests/test_g1_snapshot.py` from the repository root checks the distributed package; publication
also reconstructed both trees from their public pins and compared the retained module files and modes.
No binary is distributed and an identical binary hash is not promised across different compilers.

## Configuration and data boundary

[`reference-settings.json`](reference-settings.json) contains reviewed, non-secret settings, not complete
configuration files. Merge the relevant assignments into the proposed configuration and audit actual load
paths and environment overrides. It is not a script to overwrite current configuration. Preserve progression,
accounts, bot identities and profiles. Increasing the pool must be additive; never reset existing bots to
force a distribution. Existing bot levels and ongoing play can shift the observed balance.

This source snapshot does not replace compatible DBC/terrain data or any player database. SQL files inside
the core patch preserve source history; they are **not an ordered live migration plan**. Review the actual
migration ledger and checksums, optional schema dependencies, and Worldforged identity/placement compatibility
against a fresh isolated copy of the intended database. Never blindly replay historical placement SQL,
restore an old character database over new progress, or enable automatic database updates as a shortcut.

Follow [updates and preservation](../../docs/g1-updates.md), the reconstructed source's `AGENTS.md`, and
`tools/verify_all.py` before using this source for a new candidate. Fresh installation needs separate schema,
bootstrap, build and native runtime qualification before this snapshot can become an installer release.

The installed Gathering Alerts 1.1.0 companion consists of the three files under
[`mod-local-profession-tools/client/CoAGatheringAlerts`](mod-local-profession-tools/client/CoAGatheringAlerts).
Follow the [tree-alert deployment guide](../../docs/travel-gathering.md) with the client closed and a backup
of the existing addon. Preserve saved variables. The older external addon package remains unchanged.

## Evidence and remaining checks

The latest deployed worldserver SHA-256 is
`779ea925f0d7b938507b4cac3c676201a0d6e3343d809692b55b1576920635e5`.
The latest candidate passed nine selected source suites, the build, standalone harnesses including
78 gathering-addon Lua checks, and 211 native gameplay assertions. Deployment verified startup, retained
data/configuration, installed addon hashes and all 1,500 bots online. The unit stage was not selected.
The optional `wisdomball-q10-khadgar-runs` control remained unavailable because custom-map 4418 terrain
was missing; it is not counted as passed.

These are retained deployment results, not a new build performed by publishing this snapshot. Weather
rendering/performance, new escort/tree gameplay acceptance, and rendered Venomancer forms remain separate
follow-ups. The earlier Blood Elf female wardrobe repair has player acceptance; no universal client-rendering
claim follows from it. Repository test skips and any new qualification results belong in their own records.
