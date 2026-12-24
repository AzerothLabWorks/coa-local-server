# G1 December 24 source snapshot

**Warpdagger and Warp share one action button.** The server used to announce Warp as a newly learned
spell before swapping it onto Warpdagger. The client could put that extra spell on an empty button
each time you threw the dagger. The server now sends the swap alone. Echo Rune and Echo Return use
the same fix.

This snapshot retains the [December 20 changes](../g1-20261220/README.md), including the World PvP
pilot, profession restoration and live Book of Artisans refresh. The [November 18 installer](../../releases/g1-20261118/manifest.json)
keeps its original source and defaults. This update requires a server rebuild. It adds no SQL migrations,
client files or configuration changes.

## Check the action bar in game

1. With Warp inactive, keep one copy of Warpdagger on your bar. Drag off any extra copies from earlier casts.
2. Throw Warpdagger. Check that Warp appears in that slot and that the neighboring buttons stay in place.
3. Use the same button to return. Check that Warpdagger comes back, then repeat the throw and let Warp expire.
4. Confirm both paths leave one Warpdagger button. If you use Echo Rune, repeat the check with Echo Return.

The deployment preserves saved action bars, including any duplicates that were already there.

## Update a December 20 source tree

Use the [focused patch](../../source-patches/coa-g1-warpdagger.patch) on a clean core tree reconstructed
from the [December 20 snapshot](../g1-20261220/README.md). The previous Playerbots tree stays the same.
Run these commands from the parent of the reconstructed `g1-source` directory. Set `REPO` to your local copy.

```bash
REPO=/absolute/path/to/coa-local-server
cd g1-source || exit 1
test "$(git write-tree)" = "fb2350dac8683e97f15568377708daca60a0da77" || exit 1
git apply --check --index "$REPO/source-patches/coa-g1-warpdagger.patch"
git apply --index "$REPO/source-patches/coa-g1-warpdagger.patch"
git write-tree
# Expected: a6a950c9f6082d3d5aebbad40577c1bc47253fa2
```

The focused patch contains the server change and both regression scenarios. Choose one reconstruction
method. Applying it again after the cumulative patch would duplicate the change.

## Reconstruct the source

Use a clean directory and the public revisions below. The cumulative core patch includes the Warpdagger
fix and all earlier G1 changes. If you already reconstructed December 20, follow the [incremental instructions](#update-a-december-20-source-tree) instead.

```bash
SNAPSHOT=/absolute/path/to/coa-local-server/snapshots/g1-20261224
git clone https://github.com/Conquest-of-AzerothCore/azerothcore-wotlk-coa.git g1-source
git -C g1-source checkout --detach e49fef4279e96d0de5ea087411461df7e432da7b
git -C g1-source apply --index "$SNAPSHOT/core.patch"
git -C g1-source write-tree
# Expected: a6a950c9f6082d3d5aebbad40577c1bc47253fa2

git clone https://github.com/mod-playerbots/mod-playerbots.git g1-source/modules/mod-playerbots
git -C g1-source/modules/mod-playerbots checkout --detach 619a06fc795a7220fd5c27d5a5aa4a2fbe383b72
git -C g1-source/modules/mod-playerbots apply --index "$SNAPSHOT/playerbots.patch"
git -C g1-source/modules/mod-playerbots write-tree
# Expected: 38597398a5842492f78366165fa4ebfb658b300f
```

Both reconstruction paths produced the deployed core tree. The Playerbots tree matched all 1,563 retained
files and executable modes. The [manifest](manifest.json) records both trees and the focused patch checksum.
See [publication checks](publication-checks.json) for the comparison results.

The readable profession module is already in the core patch. Retain the [Gathering Alerts companion](companion-gathering/)
and set `COA_GATHERING_COMPANION_DIR` to its absolute directory when running the source harness.
The [Artisans refresh companion](../../client-patches/coa-artisans-refresh/README.md) still uses the December 20 protocol.
The [management recovery files](management/README.md) and [reference settings](reference-settings.json)
are unchanged. Merge the reviewed settings into your own configuration.

## Verification

Both updated scenarios reproduced the extra spell notification on the previous binary. On the deployed build,
each showed zero extra notifications. The focused run passed six scenarios with 98 assertions, including
repeated throws, return through the original button, cleanup when Warp Ready ends and preservation of a neighboring button.
Four other checks failed at the same assertions on both builds. See the [test results](deployment-evidence.json)
and [verification guide](../../docs/g1-verification.md#latest-deployed-source-preservation-g1-20261224).

The reference realm reopened with 1,500 bots. Character progress and saved action bars passed preservation
checks. The player has since confirmed that Warp replaced Warpdagger on the same button
without creating a duplicate. Echo Rune still awaits in-game confirmation. Fresh installation requires separate qualification.
Follow the [update guide](../../docs/g1-updates.md) for rebuilds and backups. Review historical SQL against
the current database before any migration.
