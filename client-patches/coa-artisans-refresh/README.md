# Book of Artisans live refresh

CoAArtisansRefresh 1.0.0 works with the matching G1 server patch. When the Book of Artisans is visible, profession skill changes and character level-ups request an updated native trainer list. The server checks the player-owned companion and the ordinary trainer rules before responding. Normal trainers and closed windows do not request updates. A refresh is limited to one request every 650 milliseconds on the client and every 500 milliseconds on the server.

Install the `addon/CoAArtisansRefresh` directory under the compatible client's `Interface/AddOns` while the game is closed. The matching core patch is `source-patches/coa-g1-artisans-live-refresh.patch`. Preserve the addon's two files together and compare their hashes with `manifest.json` before installing. The feature requires the server handler and the client addon.

The Lua 5.1 test exercises the actual addon file with simulated trainer, skill and addon-message events, including a late response after closing, ordinary trainers, debounce and realm transition handling.

```sh
lua5.1 tests/cases.lua addon/CoAArtisansRefresh/CoAArtisansRefresh.lua
```

Native server testing verifies the real crafting and trainer packets separately. Rendered client acceptance requires opening the book, crafting past a recipe/rank threshold and observing the trainer list update. The late reply guard correlates the acknowledgement and native trainer events; the simulated test cannot certify arbitrary network latency or client event ordering.
