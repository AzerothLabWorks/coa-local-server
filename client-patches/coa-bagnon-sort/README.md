# Bagnon vendor-trash-first inventory sort

Applies to the reviewed Bagnon 2.13.4 (interface 30300) sort button used by the CoA reference client.
The original sorter compares weapon/item categories and subtype before rarity. It already obtains vendor
value from `GetItemInfo`, but does not use it. This patch groups quality-zero items with a positive known
vendor price before the ordinary inventory categories. It keeps grey items with zero or unknown vendor
value in the usual order, and preserves the regular class/subclass/quality/name ordering of other items.
The front of the default Bagnon layout is the beginning of the ordinary bag group. Existing specialty-bag
family boundaries are retained. Bank and guild-bank sorting keeps its existing ordering.

The inventory sort treats equal item IDs as ties and breaks same-name ties by item ID. This avoids deliberate
same-item stack swaps that could trigger merging during the existing queued-move algorithm. The inventory
button waits if a prior sort is active, a cursor payload is held, or required item metadata/locks are unready.
The patch only moves items using Bagnon's existing sorting entry point. The player still decides what to sell.

## Version-aware preservation

The [manifest](manifest.json) pins the original and patched Lua source hashes and the test fixture. Keep a
verified backup of the installed original. The patch uses LF-normalized source text, while this client uses
CRLF files. Apply the patch to an LF-normalized disposable copy of `components/sortBtn.lua`, then restore
CRLF and verify the recorded patched SHA-256 before replacing the installed file. For a different source hash,
review the actual new sorter and port the small change. Preserve any newer addon features and settings.

The local reference update replaces only this Lua file using a verified staged copy and retains the original.
A `/reload` or the next client login activates the change. No server rebuild is needed.

## Qualification

The prepared source passed Lua 5.1 syntax checking and 2,198 offline assertions through the actual Sort button
and mocked item movement APIs. The fixture exercises sorting across ordinary bags, specialty bag containment,
zero/unknown vendor price, repeated sorting, full bags, same-ID stacks, unready item information, a held cursor,
and comparison with the original bank and guild-bank sort results. It uses synthetic items and no live account
or inventory data. Actual in-game sorting and display remain pending player acceptance.

To repeat on the exact reviewed files:

```bash
luac5.1 -p /path/to/patched/sortBtn.lua
lua5.1 cases.lua /path/to/original/sortBtn.lua /path/to/patched/sortBtn.lua
```

Only the local patch, test fixture and hashes are preserved here. Supply your own compatible Bagnon installation.
