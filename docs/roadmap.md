# Roadmap

G1 is the public source baseline. Work is prioritized by observed gameplay problems and reproducibility,
not by a promise to implement every idea before a release. There are no delivery-date commitments here.
The current packaged installer recipe is **`g1-20261118`**. It incorporates the reference realm's November 18 baseline,
experience-potion and centaur-reputation repairs, skill-aware gathering alerts, and native Worldforged pickups.
The earlier `g1-20261029` release stays frozen. New work still requires recorded source, migration handling
and qualification before it becomes part of another installer recipe. The newer
[December 30 snapshot](../snapshots/g1-20261230/README.md) includes the December 26 refresh and the
Shadowglen gathering, Beetle Form, World chat and weather changes. Fresh installation from that source still needs qualification.
Optional client tools can have separate versions: the
[WeakAuras 5.21.2-alw.1 package](https://github.com/AzerothLabWorks/addons/blob/main/docs/weakauras-coa.md)
and its matching client-tool compatibility update do not advance the frozen server baseline.

| Status | Work | Acceptance target |
| --- | --- | --- |
| Packaged installer | CoA bot integration, dungeon fixes, professions, potion reuse, character-specific centaur choices, skill-aware gathering alerts and Worldforged pickups | See [observed results](g1-improvements.md) and [verification](g1-verification.md). |
| Deployed reference | 1,500 bots, twenty active characters, restored Blood Elf/Draenei starts, spell-name ground attacks and retained client repairs | The December 30 snapshot preserves the current source and settings. Broader performance, character-list and class/race acceptance remain separate from automated checks. |
| Deployed; partial player acceptance | [15-zone weather pilot](weather-pilot.md) | A player saw Tanaris sand and Stranglethorn rain. Check the new zones, Winterspring snow, sound, timing and performance. |
| Deployed; awaiting playtest | [Night Elf gathering, Beetle Form and World chat](../snapshots/g1-20261230/README.md#playtest-checklist) | Gather both resource types, attack in form and watch for repeated World lines or replies arriving out of context. |
| Deployed; partial player acceptance | Outdoor escort jogging and tree alerts | Escort jogging confirmed during gameplay. Tree alerts, escort pauses/combat and broader completion coverage remain follow-ups. Final native checks passed 211 assertions; the optional custom-map control remains unavailable. |
| Deployed; player accepted | Phoenix server time | Preserve America/Phoenix in world and auth services through updates and recovery. Player confirmed daytime scene after restart. |
| Deployed; creation flow player accepted | Character creation realm-selection repair | Direct entry confirmed. Continue observing repeated creation/back transitions for recurrence of the native customization reset crash. |
| Client addon packaged; initial tooltip accepted | [CoA Gear Advisor 1.0.1](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1) | Confirm movable launcher in game, test gear comparisons across classes and review stat profiles whenever the native specialization data changes. 760 mock assertions passed. |
| Deployed; Warpdagger confirmed in game | [Runemaster action bars](../snapshots/g1-20261224/README.md#check-the-action-bar-in-game) | The player confirmed that Warp used the original Warpdagger button without adding a duplicate. Check Echo Rune and Echo Return in game. |
| Deployed; player acceptance pending | World PvP pilot | Observe natural War Mode enrollment, safe-town behavior, repeat attack limits and open-world encounters. |
| Deployed; live refresh confirmed in game | Profession restoration and Book of Artisans | The player saw new recipes appear as skill increased with the Book open. Check Jewelcrafting and Inscription ranks separately. |
| Deployed; player acceptance pending | [December 26 gameplay checks](g1-improvements.md#december-26-jewelcrafting-travel-and-dragon-leap) | Check Prospecting on a returning Jewelcrafter, both factions' Stones of Retreat and the Dragon Leap macro against a selected enemy. |
| Client patch installed; player acceptance pending | Bagnon inventory ordering | Verify grey vendor-trash grouping, specialty bags and normal sorting in-game. |
| Active | Community onboarding and fresh-install acceptance | A clean build and complete new-user walkthrough from compatible client/data through account creation, login and a bot dungeon. The current recipe's isolated empty-database/native startup probe passed using qualified binaries; full installer and client acceptance remain separate. |
| Active | Playerbot reliability and dungeon feedback | More level ranges, classes, tank/healer/DPS combinations, deaths, reconnects and full dungeon completion; review authored talent coverage beyond level 60. |
| Active | Reviewed upstream updates | Weekly review, frozen revisions, local-fix overlap/migration checks, isolated qualification, then a versioned release. |
| Next | Existing-server update and restore workflow | Latest-data backup, migration identity checks, rehearsal, preservation of accounts/characters/bot profiles, rollback proof. |
| Next | Portable client-data preparation | Qualify matching DBC and terrain extraction from the user's own client, including modified-town geometry. |
| Next | Gathering alert acceptance | Herb/mineral filtering and the new skill/tool-aware trees are deployed; collect feedback on skill bonuses, sound, visual alignment, tracking changes and different minimap settings. |
| Next | Worldforged edge cases | Expand beyond accepted sparkle/collection behavior to full bags, process restarts, prestige resets and group-roll pickups. |
| Next | Package CoAVanityTools | Publish the separately developed consumable-delivery and lighter-preview addon with provenance, portable installation and tests; current local feedback is not a public addon release. |
| Active | Continued 1,500-bot observation | Measure resource use and gameplay timing after the additive expansion while retaining existing bots, reliable parties and role availability. |
| Planned | Profession-service polish | Investigate Book of Artisans duplicate development entries and recipe requirements against effective data. |
| Deferred | Additional convenience/vanity delivery polish | Reproduce unsupported entries and distinguish missing data, entitlement and UI issues. |
| Deferred | Personal bank tab expansion | Provide a usable way to unlock additional tabs; see the December 12 follow-up below. |
| Deferred | Additional gatherable targets | Herbs, minerals and trees are covered; beasts/skinnable corpses need separate semantics and testing. |
| Deferred | LLM bot conversations | Consider only after gameplay reliability and population goals; no LLM dependency in G1. |

General feature expansion remains secondary to gameplay maintenance and bots. Upstream fixes are preferred
where they meet the need; local patches should be removed when a qualified upstream equivalent supersedes them.

## Personal bank tab expansion — deferred December 12, 2026

The player cannot find a Personal Bank Tab Voucher in Vanity and reports no option to buy tabs in the
bank window. They explicitly deferred this improvement. No server, client, inventory or bank changes
were made for this report.

Read-only checks of the running December 3 build found personal voucher items `110002` and `134986`
and their redemption handler, but neither item is in the loaded server Vanity catalogue. The realm-bank
voucher `1180485` is also absent and must not be confused with personal storage. The deployed source has
a gold-purchase handler, but its presence does not establish a usable client purchase control; the earlier
suggestion to buy through the bank window was not confirmed by the player's client.

When revisited, identify the actual bank type and inspect the client catalogue, tab controls and matching
server protocol before choosing a voucher or purchase flow. Verify successful unlocking, the current
six-tab limit, relog persistence and preservation of stored items. Keep personal and realm storage distinct,
and require an actual client check before describing either acquisition route as available.

## Feedback that helps

Include the release ID, character level/class/spec, quest/spell/NPC/dungeon name or ID, expected result,
actual result and steps to reproduce. Screenshots and a short relevant log excerpt are useful. Record whether
a relog changes the behavior. Avoid posting account identifiers, credentials, entire saved-variable files or databases.

Historical design and test notes remain in [gameplay-roadmap.md](gameplay-roadmap.md) and
[playerbots-roadmap.md](playerbots-roadmap.md). Their dated build states are historical; this page defines current priorities.
