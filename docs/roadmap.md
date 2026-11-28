# Roadmap

G1 is the public source baseline. Work is prioritized by observed gameplay problems and reproducibility,
not by a promise to implement every idea before a release. There are no delivery-date commitments here.
The current packaged installer recipe is **`g1-20261118`**. It incorporates the reference realm's November 18 baseline,
experience-potion and centaur-reputation repairs, skill-aware gathering alerts, and native Worldforged pickups.
The earlier `g1-20261029` release stays frozen. New work still requires recorded source, migration handling
and qualification before it becomes part of another installer recipe. The newer
[November 28 preservation snapshot](../snapshots/g1-20261128/README.md) records the deployed source based on
upstream `6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa` and its retained customizations. It is not qualified as a
fresh-install release and does not change the installer default.
Optional client tools can have separate versions: the
[WeakAuras 5.21.2-alw.1 package](https://github.com/AzerothLabWorks/addons/blob/main/docs/weakauras-coa.md)
and its matching client-tool compatibility update do not advance the frozen server baseline.

| Status | Work | Acceptance target |
| --- | --- | --- |
| Packaged installer | CoA bot integration, dungeon fixes, professions, potion reuse, character-specific centaur choices, skill-aware gathering alerts and Worldforged pickups | See [observed results](g1-improvements.md) and [verification](g1-verification.md). |
| Deployed reference | 1,500 bots, twenty active characters, restored Blood Elf/Draenei starts, spell-name ground attacks and retained client repairs | Source and settings are preserved in the November 28 snapshot. Broader performance, character-list and class/race acceptance remain separate from automated checks. |
| Deployed; player acceptance pending | Three-zone weather pilot | Observe appearance and performance in Stranglethorn, Winterspring and Tanaris after passing build, isolated native checks and startup verification. |
| Deployed; player acceptance pending | Outdoor escort jogging and tree alerts | Verify escort pauses, combat and completion; Find Trees alerts should honor Woodcutting skill, learned ability and carried axe. Final native checks passed 211 assertions; the optional custom-map control remains unavailable. |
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
| Deferred | Additional gatherable targets | Herbs, minerals and trees are covered; beasts/skinnable corpses need separate semantics and testing. |
| Deferred | LLM bot conversations | Consider only after gameplay reliability and population goals; no LLM dependency in G1. |

General feature expansion remains secondary to gameplay maintenance and bots. Upstream fixes are preferred
where they meet the need; local patches should be removed when a qualified upstream equivalent supersedes them.

## Feedback that helps

Include the release ID, character level/class/spec, quest/spell/NPC/dungeon name or ID, expected result,
actual result and steps to reproduce. Screenshots and a short relevant log excerpt are useful. Record whether
a relog changes the behavior. Avoid posting account identifiers, credentials, entire saved-variable files or databases.

Historical design and test notes remain in [gameplay-roadmap.md](gameplay-roadmap.md) and
[playerbots-roadmap.md](playerbots-roadmap.md). Their dated build states are historical; this page defines current priorities.
