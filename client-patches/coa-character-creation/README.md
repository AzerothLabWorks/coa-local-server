# Character creation realm-selection repair

This independent client patch fixes the extra realm-selection step that could occur when clicking
**Create Character** from an existing realm's character list. On December 23, 2026 the player
confirmed character creation opened without being sent through realm selection again.

The previous compatibility guard redirected from the character-creation frame's synchronous `OnShow`
handler when a remembered realm's advertisement had yet to load. Returning to the outer screen
transition could then overwrite the native and Lua screen state. The updated flow checks realm
information while character selection remains visible, requests missing data once, and defers opening
creation until the next frame when the sole eligible realm matches the connected realm. Other realm
choices continue through the picker. Connection, screen or roster changes, an explicit realm change
and the request timeout invalidate pending creation. Nested transitions retain their resulting screen.

The three changed members of the reviewed `Data/patch-B.MPQ` are

- `Interface/GlueXML/CharacterSelect.lua`
- `Interface/GlueXML/GlueParent.lua`
- `Interface/GlueXML/RealmList/RealmList.lua`

The native preview initialization, paid customization flow, explicit realm navigation and existing
twenty-character limit are preserved. Longer repeated create/back testing remains needed to assess
the intermittent native `ResetCharCustomize` access violation.

## Prepare

The [manifest](manifest.json) records exact original and patched member hashes, the deployed
archive fingerprint and protected executable, extension and `CharacterCreate.lua` identities.
Supply your own compatible client and the reviewed Windows `mpqcli.exe` from
[client setup](../../docs/client-setup.md#reviewed-native-client-repair).

This independent post-release repair has a separate preparation procedure from the frozen G1 installer
and baseline client repair. The baseline tool accepts the verified reference post-patch archive
fingerprint and retains its character-creation changes. The standalone recipe accepts the exact
original archive fingerprint. A fresh preparation can regenerate the MPQ `(attributes)` member and
therefore yield a different whole-archive hash, even when every ordinary member matches. Its receipt
records the actual verified candidate hash. Other archive fingerprints require baseline review
before further repairs.

From a matching repository checkout, choose a new artifact directory outside both the client and
repository on the same drive as the client, with an existing parent. Native Windows Python or WSL
Python can prepare using platform-appropriate paths. The procedure copies the original, verifies
source hashes, applies the patch to a separate candidate, and verifies numeric archive identities
and unrelated members' metadata and compressed payloads.

```powershell
python client-patches/coa-character-creation/repair.py prepare --client 'D:\Games\CoA' --artifacts 'D:\CoA-Backups\create-flow-001' --mpq-tool 'D:\Tools\mpqcli.exe'
```

Unknown fingerprints stop preparation for review. The artifact directory holds the verified backup,
candidate, patched member files and exact preparation receipt.

## Install and rollback

Close the Windows game and launcher completely. Install with the same paths and repository revision,
using native Windows Python so the process check covers all game clients and MMgr64:

```powershell
python client-patches/coa-character-creation/repair.py install --client 'D:\Games\CoA' --artifacts 'D:\CoA-Backups\create-flow-001' --mpq-tool 'D:\Tools\mpqcli.exe'
```

The tool verifies the prepared receipt, current archive and protected identities before replacement.
Keep the private artifact directory intact. Reopen the client and check character creation opens
directly, back out, reopen it, and verify explicit realm navigation still works.

If rollback is needed, close the client and launcher again and use the same operation's artifacts.
Rollback compares the current archive to the recorded candidate and original hashes and refuses
to replace subsequent changes.

```powershell
python client-patches/coa-character-creation/repair.py rollback --client 'D:\Games\CoA' --artifacts 'D:\CoA-Backups\create-flow-001' --mpq-tool 'D:\Tools\mpqcli.exe'
```

## Qualification

- All 124 Lua 5.1 offline assertions passed, covering cached and delayed realm data, sole eligible
  realm selection, duplicate events, unavailable/multiple realm cases, timeouts, connection and
  character-list changes, paid customization and nested screen redirects.
- All 1,406 numeric archive identities and 1,401 unrelated ordinary members' metadata and
  compressed payloads were preserved. Only the three intended members and generated metadata
  could differ.
- The installed archive and original backup matched the reviewed digests. The executable, extension
  and native preview source remained identical.
- The player confirmed the extra realm-selection step was resolved on December 23. In-game recurrence
  of the intermittent native crash remains to be assessed.

The reusable wrapper prepared, installed and rolled back the patch against a disposable copy of the
reference client on WSL. The isolated install/rollback fixture substituted the Windows process check;
the shared baseline suite tests that check separately. The original player-tested installation used
a local Windows script with equivalent closed-client and exact-hash checks. The reusable wrapper
still needs native Windows live-client installation and rollback acceptance.

To repeat the Lua checks on the exact prepared sources, use Lua 5.1 and the artifact directory:

```bash
lua5.1 client-patches/coa-character-creation/cases.lua /path/to/artifacts/after-extracted/Interface/GlueXML
```

No game assets, complete client UI files, account data, crash dumps or binaries are distributed here.
