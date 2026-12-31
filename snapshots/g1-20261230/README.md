# G1 source snapshot for December 30, 2026

This is the server build deployed to the reference realm. The core and Playerbots changes work together.
The [November 18 installer](../../releases/g1-20261118/manifest.json) remains pinned to its own build.
An empty-database install of this snapshot has yet to be qualified.

## Playtest checklist

| Where to look | What to try |
| --- | --- |
| Shadowglen | Enable Find Herbs near Aldrassil and along the Dolanaar road. Switch to Find Minerals near Shadowthread Cave and the hills toward Dolanaar. Gather a node and revisit the area after it respawns. |
| Venomancer | Enter Beetle Form with a weapon equipped. Attack, finish combat and stay in form. The weapon should stay hidden. Leave the form and draw the weapon again to check that it returns. |
| [Weather](../../docs/weather-pilot.md#where-to-look) | Look for rain in Darkshore, snow in Dun Morogh or a sandstorm in Badlands. A newly loaded zone starts clear. Watch for a gradual change in intensity. |
| [World chat](../../docs/playerbots.md#world-chat) | While questing, look for comments about the area or weather and the occasional reply from a different bot. Record the zone and time if lines repeat too often. |

All four checks are open for this build. The player previously saw rain in Stranglethorn Vale and
a sandstorm in Tanaris. The update requires no new client files.

## Night Elf gathering

Each of five independent pools selects two possible spawns. A harvested spot can move within its pool.
These caps apply to the added nodes only. Existing herbs, trees and gatherable objects stay in place.

| Area | Resource | Possible sites | Active cap | Respawn setting |
| --- | --- | ---: | ---: | ---: |
| Aldrassil, the Shadowglen quest path and the Dolanaar road | Silverleaf and Peacebloom | 18 | 6 | 120 seconds |
| Shadowthread Cave approaches and the Dolanaar hillside | Copper Veins | 16 | 4 | 180 seconds |

The pilot uses the existing gathering templates, skill checks and loot. The server checks covered
ground height, water and a usable display at all 34 sites.

## Reconstruct the source

Set `SNAPSHOT` to this directory's absolute path. Start in a clean workspace. Both
[core.patch](core.patch) and [playerbots.patch](playerbots.patch) include earlier G1 changes.
The [manifest](manifest.json) lists the public pins, file digests and expected Git trees.

```bash
set -eu
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261230
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach 76b79e2f65f17607a70eb545a22bc74f2eadddb3
git -C g1-source apply --check --index "$SNAPSHOT/core.patch"
git -C g1-source apply --index "$SNAPSHOT/core.patch"
test "$(git -C g1-source write-tree)" = "2803349ffb2015e2a1c67456210337937519bf19"

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --check --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
test "$(git -C g1-source/modules/mod-playerbots write-tree)" = "f587c76e16fda02b3ced3acc20affecaed5e2505"
```

### Update December 26 trees

If both source indexes already match the [December 26 manifest](../g1-20261226/manifest.json),
use the [core changes](../../source-patches/coa-g1-shadowglen-core.patch) and [Playerbots changes](../../source-patches/coa-g1-shadowglen-playerbots.patch)
**instead of** the cumulative patches. Check for local edits and untracked files first. Run these
commands from the directory containing `g1-source` with `SNAPSHOT` set as above. Rebuild both together.

```bash
set -eu
CORE=g1-source
BOTS="$CORE/modules/mod-playerbots"
PATCHES="$SNAPSHOT/../../source-patches"
git -C "$CORE" diff --quiet
git -C "$BOTS" diff --quiet
test "$(git -C "$CORE" write-tree)" = "e0eed68a63ced089cf4fcd257f2d584914f71393"
test "$(git -C "$BOTS" write-tree)" = "38597398a5842492f78366165fa4ebfb658b300f"
git -C "$CORE" apply --check --index "$PATCHES/coa-g1-shadowglen-core.patch"
git -C "$BOTS" apply --check --index "$PATCHES/coa-g1-shadowglen-playerbots.patch"
git -C "$CORE" apply --index "$PATCHES/coa-g1-shadowglen-core.patch"
git -C "$BOTS" apply --index "$PATCHES/coa-g1-shadowglen-playerbots.patch"
test "$(git -C "$CORE" write-tree)" = "2803349ffb2015e2a1c67456210337937519bf19"
test "$(git -C "$BOTS" write-tree)" = "f587c76e16fda02b3ced3acc20affecaed5e2505"
```

## Reference settings

Merge the [reviewed values](reference-settings.json) into your own configuration. Both new
feature switches default to off in source. G1 enables them alongside the prior guards.

| File | G1 values | Effect |
| --- | --- | --- |
| `worldserver.conf` | `ActivateWeather = 1` | Enables world weather. |
| `modules/coa.conf` | `CoA.WeatherPilot.Enable = 1`, `CoA.WeatherPilot.Expansion = 1` | Enables the original three profiles and 12 regional additions. |
| `modules/playerbots.conf` | `AiPlayerbot.SocialChat.Enabled = 1`, `AiPlayerbot.SocialChat.AmbientPacing = 1`, `AiPlayerbot.SocialChat.WorldBanter = 1` | Enables scripted World lines under the existing chat limits. |
| `modules/playerbots.conf` | `AiPlayerbot.SocialChat.TemplateMinutes = 45`, `AiPlayerbot.SocialChat.BanterReplyPercent = 18` | Limits repeats and gives eligible openers a chance to queue one reply. |

The World PvP pilot remains at **25%** for eligible level 20+ autonomous bots. See the
[December 26 settings](../g1-20261226/README.md#reference-settings) for the retained profession
and travel options. The [gathering companion](companion-gathering/manifest.json) and
[management files](management/README.md) are separate from the patched core tree.

## Database upgrade

This upgrade adds **one world update** to the [December 26 baseline](../g1-20261226/README.md#database-upgrade).
Both core patch routes contain `data/sql/updates/pending_db_world/zzzzzz_20261230_01_g1_shadowglen_gathering.sql`.
The [readable SQL copy](../../sql/zzzzzz_20261230_01_g1_shadowglen_gathering.sql) is the same file. **Apply it once through a reviewed migration plan.**
The raw inserts expect unused IDs. Running the file again can cause duplicate entries.

1. Restore a current backup in isolation. Compare the update name, SHA-1 and state against the
   world update ledger. Check that the spawn GUIDs `8950101–8950134` and pool IDs `8950101–8950105`
   have no existing owners, event links or respawns. Stop for any partial installation or conflicting use.
2. Rehearse on that restore with the world offline. G1 recorded the migration as `PENDING` in the same
   transaction as the inserts. Verify 34 objects, 34 links, five pools of two and one matching ledger entry.
   All other tables must still match the backup before startup. The [evidence](deployment-evidence.json)
   describes this particular upgrade.
3. Verify rollback on the copy before scheduling downtime. Keep the prior runtime and a verified backup.
   After players return, reconcile newer progress and respawns before recovery. See the
   [update guide](../../docs/g1-updates.md#maintenance-and-rollback).

## Verification

The [publication checks](publication-checks.json) cover both source paths and the standalone harnesses.
The [server record](deployment-evidence.json) lists all 16 native scenarios and their 285 assertions.
To rerun the two focused C++20 harnesses from the reconstructed core directory:

```bash
python3 -B apps/coa-tests/g1_weather_pilot/run.py
python3 -B apps/coa-tests/g1_world_banter/run.py
```

Use the [verification guide](../../docs/g1-verification.md#december-30-deployment) for the
difference between the isolated tests, the deployment and the pending playtest.
