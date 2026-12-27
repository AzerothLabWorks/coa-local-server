# G1 source snapshot for December 26

G1 deployed this build on December 26, 2026 (Phoenix time). It includes 146 upstream commits since the
[December 24 build](../g1-20261224/README.md), the retained Playerbots module and the local changes below.
The [manifest](manifest.json) pins both source trees. The [installer](../../releases/g1-20261118/manifest.json)
still targets the November 18 release. A fresh install of this build has yet to be qualified.

## Check in game

| Feature | What to try | Expected result |
| --- | --- | --- |
| Prospecting | Log in on a CoA character at level 5 or higher with at least 20 base Jewelcrafting. Check your profession spellbook. | Prospecting (spell `31252`) appears if missing. Your existing skill, profession ranks and slots stay intact. A new Jewelcrafter can also cross the thresholds while playing. |
| Stones of Retreat | Check the spellbook on first login, then log back in and compare the action bar. | You learn shared destinations and your faction's destinations. Existing players receive a one-time catch-up. Known spells and saved buttons stay in place. Bots skip this grant. |
| Dragon Leap | Select a visible, living enemy within range and run the macro below. Try it again during cooldown. | You land at the selected enemy's position. The spell keeps its normal cast restrictions and cooldown. Other movement spells still use manual targeting. |

```text
#showtooltip Dragon Leap
/s .casttarget Dragon Leap
```

The command also accepts the spell ID. The server tests exercised all six ranks directly.
The complete client macro and the two login checks still need player confirmation. The earlier
[Warpdagger action bar fix](../g1-20261224/README.md#check-the-action-bar-in-game) remains included and
was confirmed in game before this refresh.

## Reconstruct the source

Use a clean directory with Git and the repositories below. Set `SNAPSHOT` to the absolute path of this
directory in your copy of `coa-local-server`. Stop if a pin is unavailable or a tree comparison fails.
The cumulative [core patch](core.patch) includes the profession module, gameplay scenarios and Prospecting.
The [Playerbots patch](playerbots.patch) stays on the reviewed December 24 module pin.

```bash
set -eu
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261226
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach 76b79e2f65f17607a70eb545a22bc74f2eadddb3
git -C g1-source apply --check --index "$SNAPSHOT/core.patch"
git -C g1-source apply --index "$SNAPSHOT/core.patch"
test "$(git -C g1-source write-tree)" = "e0eed68a63ced089cf4fcd257f2d584914f71393"

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --check --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
test "$(git -C g1-source/modules/mod-playerbots write-tree)" = "38597398a5842492f78366165fa4ebfb658b300f"
```

This reconstructs the core and module source. Use the [reference settings](reference-settings.json)
and [update guide](../../docs/g1-updates.md) to qualify your own build. The local revision in the
manifest identifies the deployment. Both base revisions in the commands above are upstream commits.

## Apply only the Prospecting fix

Use this path only if your core already contains the December 26 refresh **before** the Jewelcrafting
repair. The December 24 tree uses an older base. Start from the cumulative patch above if your tree
differs. The [focused patch](../../source-patches/coa-g1-prospecting.patch) includes the spell grant and native test scenario.
It requires a worldserver rebuild. The focused change alone needs no database update.

```bash
set -eu
REPO=/absolute/path/to/coa-local-server
cd g1-source
test -z "$(git status --porcelain)"
test "$(git write-tree)" = "82db53c3f1bdd67720002ac44eeccbf2cda7d14b"
git apply --check --index "$REPO/source-patches/coa-g1-prospecting.patch"
git apply --index "$REPO/source-patches/coa-g1-prospecting.patch"
test "$(git write-tree)" = "e0eed68a63ced089cf4fcd257f2d584914f71393"
```

## Reference settings

Merge these options from [reference-settings.json](reference-settings.json) into your own `coa.conf`.

| G1 setting | Effect |
| --- | --- |
| `CoA.Professions.AllowJewelcraftingAndInscription = 1` | Enables profession restoration and the Prospecting check for eligible CoA classes. |
| `CoA.AutoLearnRetreatStones = 1` | Grants canonical shared and faction spells before the character enters the world. A complete grant sets a per-character marker. |
| `CoA.GroundTargetCast.Enable = 1` | Enables selected-target ground attacks, including the Dragon Leap exception. |

Keep the [Gathering Alerts companion](companion-gathering/) and point `COA_GATHERING_COMPANION_DIR` at
that directory when running the source harness. The [profession module](mod-local-profession-tools/)
is a readable copy of the files in the core patch. The [Book of Artisans addon](../../client-patches/coa-artisans-refresh/README.md)
continues to refresh the open trainer window. The [management recovery files](management/README.md)
are separate from the server build. This refresh required no client changes.

## Database upgrade

**Do not start this build against an existing character database until you have reviewed its migration history.**
The [migration review](migration-review.json) records the selection for this particular G1 upgrade.
It lists 1 auth, 1 character and 205 world migrations with SHA-256 hashes. The 22 excluded files
and the zero Playerbots updates reflect this realm's prior state and module choices.

The [G1 world supplement](../../sql/zzzzzz_20261226_01_g1_retain_ubrs_and_worldforged.sql) depends on the preceding upstream changes.
It preserves the reference realm's seven Upper Blackrock Spire health coefficients with creature
scaling disabled and moves the existing Worldforged pickup to the updated location while retaining
its identity for prior claims. The supplement is separate from the core tree. Review its guards,
spawn identities and order on an isolated restore before including it in a database import.
Replaying that file manually will violate its expected starting conditions.

On G1 we restored a fresh backup of all four schemas, verified the reviewed changes twice on the copy,
and compared the live import with the rehearsal. The repeat import kept all 678 table checksums and
the update ledgers unchanged. Recovery to the previous build requires a compatible database and a plan
to preserve any progress since deployment. See [backup and recovery](../../docs/g1-updates.md#backup-and-recovery).

## Verification

The two reconstruction paths produced the same core tree. The retained Playerbots patch matched all
1,563 module files, including their executable bits. On the final build, 14 focused cases and
two disabled-setting checks passed. A private login saw the expected realm and character count.
G1 held 1,500 bots for two minutes before opening logins. The realm flag, listeners and population then
passed the readiness check. The broader refresh run had intermittent Reaper results, and the seasonal
Warsong Gulch and standalone Windows Ranger checks remain open.

See [publication checks](publication-checks.json), [deployment evidence](deployment-evidence.json)
and the [verification guide](../../docs/g1-verification.md#latest-deployed-source-preservation-g1-20261226)
for the exact scope and prior-build comparisons.
