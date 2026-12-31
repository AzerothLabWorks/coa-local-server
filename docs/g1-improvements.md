# G1 improvements and acceptance

This records the maintained reference realm and published preservation recipes, not a claim that all
upstream CoA content is complete. The reference realm and community installer have separate verification records.

## December 30 gathering, Beetle Form, weather and World chat

| Change | What to verify on the deployed build |
| --- | --- |
| Night Elf gathering | Check the paths from Aldrassil toward Dolanaar for herbs and the hills near Shadowthread Cave for copper. The [five pools](../snapshots/g1-20261230/README.md#night-elf-gathering) add at most ten active nodes. |
| Venomancer Beetle Form | Attack after shifting. The server now tells the client to hide weapons for the beetle model. Check the weapon again after leaving the form. |
| Weather | [Twelve new zones](weather-pilot.md#where-to-look) share the original rain, snow and sandstorm profiles. Watch how storms start and fade. |
| World chat | [Bot dialogue](playerbots.md#world-chat) varies by speaker, activity and weather. Check repetition and whether replies make sense when you read them in sequence. |

The [deployment checks](g1-verification.md#december-30-deployment) passed. Player feedback on the
new behavior is pending. The player saw a Stranglethorn rainstorm before the expansion.

## December 26 Jewelcrafting, travel and Dragon Leap

- **Prospecting.** CoA Jewelcrafters learn Prospecting at character level 5 or higher with at least
  20 base Jewelcrafting. If you already qualify and the spell is missing, log back in and check your
  spellbook. You keep your skill, ranks and profession slots.
- **Stones of Retreat.** New characters learn their faction's destinations and shared hubs on first
  login. Existing characters get a one-time catch-up for missing destinations. Previously learned
  spells and action buttons stay in place. Bots skip this grant.
- **Dragon Leap.** Select a visible, living enemy within range and use `/s .casttarget Dragon Leap`.
  The leap aims at the enemy's position and keeps the usual cooldown. The command still rejects other
  movement spells.

These changes are live on G1. The [December 26 snapshot](../snapshots/g1-20261226/README.md) includes
the server source and settings. The [server checks](g1-verification.md#latest-deployed-source-preservation-g1-20261226)
passed for these features. In-game checks of all three, including the complete macro, are pending.

## December 24 Runemaster action bars

Throwing Warpdagger could leave a second Warp button in the next empty slot. The server now grants
Warp silently and sends a single replacement. Warpdagger returns to its original slot when you warp
back or the effect expires. Echo Rune uses the same path for Echo Return.

The [focused patch](../source-patches/coa-g1-warpdagger.patch) includes a level-10 Warpdagger scenario
and an Echo Rune scenario. Both reproduced the extra notification on the previous build and passed on
the deployed build. The player confirmed in game that Warp used the original Warpdagger button
without creating a duplicate. See the [server results](g1-verification.md#latest-deployed-source-preservation-g1-20261224)
and the [remaining Echo Rune check](../snapshots/g1-20261224/README.md#check-the-action-bar-in-game).

## December 23 CoA Gear Advisor 1.0.1

The [standalone addon](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1) covers 21 custom classes and 70 native specialization IDs,
including the alternate IDs 95–101. The player can inspect primary attributes, ordinal stat priorities,
weapon and armor guidance and item-tooltip comparisons with equipped slots. The summary supports planning
a specialization before selecting it in game, and the tooltips mark the planned specialization. Version
1.0.1 replaces the original character-sheet entry with a movable, per-character launcher next to the CoA GM
default position. Click to open, left-drag to move and right-click to reset. The slash commands remain available.

The retained December 20 G1 data establishes the Runemaster profiles. Engravement (61) and Riftblade (63)
prioritize Agility, with dual one-handed and two-handed weapon guidance respectively. Glyphic (62) uses
Intellect and Spirit with caster weapons. Primary attributes follow the mounted `ChrSpecs.dbc`, and readable
priority tiers build on the authored CoA specialization gear profiles. Comparisons use listed stats and comparable
weapon DPS, with examples of base AP/SP scaling for three Runemaster abilities. Actual damage and healing
also depend on talents, stat conversions, caps, target conditions and procs.

The original advisor worked in the reference client and the player confirmed the Riftblade planning tooltip.
Version 1.0.1 passed 760 offline Lua 5.1 assertions (88 scoring and 672 integration), including the launcher
click, drag, reset and reload-restoration fixtures. Rendered-client acceptance of the movable launcher
remains open. The [reference source and tests](../client-addons/CoAGearAdvisor/README.md) are preserved here,
and [AzerothLabWorks/addons](https://github.com/AzerothLabWorks/addons) is the canonical distribution.
The addon requires no server change.

## December 23 character creation flow repair

On a remembered realm the previous client GlueXML compatibility guard opened the creation screen,
then redirected to the realm list when its realm advertisement was missing. The outer screen
transition could subsequently mark character creation as active while the character list was visible.

The [client repair](../client-patches/coa-character-creation/README.md) requests the advertisement
before opening creation and resumes on the connected realm if it is the sole eligible realm.
Normal realm selection, incomplete or mismatched advertisements, explicit realm changes, paid
customization, and the character-slot boundary retain guarded behavior. Overlapping transitions
cannot overwrite the newer screen state.

The prepared archive preserved all 1,406 member identities and 1,401 unrelated compressed payloads.
All 124 Lua 5.1 flow assertions passed. On December 23 the player confirmed that Create Character
opens directly without choosing the realm again. The earlier intermittent native customization reset
crash remains a separate validation item. The repair shipped independently of the server source and settings.

## December 20 focused profession and World PvP deployment

G1 restored Jewelcrafting and Inscription for custom CoA classes through the native trainer and recipe rules.
The Book of Artisans now requests a fresh trainer list after skill or level changes while the Book is visible,
using the matching CoAArtisansRefresh companion addon. The server validates ownership and limits requests.

A stable cohort of 25% of eligible autonomous random bots at level 20 and above adopts native War Mode when
rested. Existing PvE and safe-town protection remain in force, with a maximum four-level initiation difference,
five-minute repeat-attack cooldown, natural questing and normal self-defense. Enrollment occurs gradually.

The combined rebuild passed 527 native gameplay assertions, 102 client Lua checks, the World PvP policy harness,
and an isolated 32-random-bot startup test. Five of six cohort-selected test bots adopted and saved genuine War Mode;
no nonparticipant did. The deployed realm passed a fresh backup, human progression and bot identity checks,
realm readiness and all 1,500 bots online. There were no schema migrations in that deployment.
The player later confirmed that new recipes appeared as skill increased with the Book open.
Profession rank coverage and natural World PvP encounters still need in-game checks. Preserve the
focused patches and settings in the [update guide](g1-updates.md#prepare-the-next-release) and
the [December 20 cumulative snapshot](../snapshots/g1-20261220/README.md).
See [verification](g1-verification.md#latest-deployed-source-preservation-g1-20261220) for the test scope.

## December 18 Bagnon inventory sorting

The [Bagnon sort patch](../client-patches/coa-bagnon-sort/README.md) groups grey-quality items with a
known positive vendor value at the front of the ordinary inventory group. Other items retain the usual
category order. Specialty bags, bank and guild-bank sorting retain their existing behavior. The reviewed
Bagnon 2.13.4 patch passed 2,198 offline Lua 5.1 assertions and its installed source matches the published
SHA-256. In-game acceptance remains pending.

## December 18 Phoenix server time

G1's game containers previously used UTC while the host used Phoenix time. Both game services now use
`TZ=America/Phoenix`, so the standard server day/night check follows MST year-round. The existing build,
configuration and database were preserved. Character progression and bot identities were verified before
login access reopened, and all 1,500 bots returned online. The player confirmed daylight in Revantusk Village
at about 4 PM local time. See [server time and preservation](server-time.md).

## December 17 upstream refresh

The [December 17 cumulative snapshot](../snapshots/g1-20261217/README.md) preserves the qualified source over
public upstream `e49fef4279e96d0de5ea087411461df7e432da7b`, incorporating 133 upstream commits after the
December 11 refresh. Both upgrades retain the same local improvement set and the matching gathering addon.
The packaged November 18 installer remains separately versioned.

Reviewed upstream changes include learned-spell action bar retention on login, specialization and rank changes;
stronger buff protection; cross-faction summon friendliness, leashing and dismissal; and class fixes for Pyromancer,
Ranger, Cultist, Witch Hunter, Runemaster and Stormbringer. Dungeon changes include Princess Theradras's leash,
Marduk Blackpool melee behavior, Spire Spider death summons and higher-difficulty quest loot. Worldforged
placement, item effects, cosmetic display and vanity cache entries also received corrections.

The local taught-ability repair prevents a taught child from counting as its own active replacement. Eternal
Curse acquisition obeys prerequisite cleanup while genuine original-spell and higher-rank redirects remain
eligible. Local database adaptations guard optional Bazaar operations when that module's table is absent, and
apply the upstream Spitelash pickup height correction to G1's retained visible pickup without changing its
collection identity. The updated harnesses cover shared acquisition ownership, native API changes, exact database
precision and bot preparation prerequisites. Preserve these repairs and their fixture contracts in future updates.

Azzar Faire remains deferred because its module, client and terrain prerequisites are unavailable. Greench
mechanics are present in source, but natural activation remains off in the preserved local configuration.
The source's seasonal defaults and disabled optional modules are not automatically adopted by G1.

Deployment passed the reviewed gate, including the fresh final-save lossless recovery rehearsal, 188 qualified
migrations and repeat-import checks. The retained local source changes and client compatibility were preserved. The player's
December 18 login and daylight report confirm the clock correction; broader class and dungeon acceptance
continues through ordinary gameplay. See [verification](g1-verification.md#latest-deployed-source-preservation-g1-20261217).

## December 11 upstream refresh (deployed December 13)

The preceding build incorporates 181 upstream commits through `ac45af898ec52dfd626dccd35b1002f2eb35c221`.
Reviewed upstream changes cover dungeon boss behavior, resets and loot (including Mutanus after the Fanglords,
shared Sneed/Shredder loot, Blackrock Depths Giant Doors and higher-difficulty quest items), class and combat
fixes, reduced ranged-cast delay, Worldforged placements and effects, vanity and cache corrections, and bank
partial-stack deposits and account-bound item handling. The new battlegrounds Akhen City Ruins and winter Warsong
Gulch/Arathi Basin have matching assets in the reference installation. Asset presence is one prerequisite; their
rendered gameplay is not certified. Existing disabled optional modules and group pings remain disabled.

Local repairs recognize current and legacy Resilient Constitution for XP potion eligibility, preserve manual
Chronomancer Slipstream placement, teach owned bank summons when collecting their vanity items, and recognize
the compatible legacy Witch Hunter Stake spell data without broadening the unrelated-spell guards. Source and
SQL adaptations carry forward Worldforged collection identities, match stored floating-point placement values,
and restore intended Forgotten Sack loot. Tests preserve the corresponding client-data and gameplay contracts.
The qualified 207 migrations, startup and progression checks completed on December 13. The user reported
successful gameplay and customizations after that update. The personal bank tab expansion remains a separate
[deferred follow-up](roadmap.md#personal-bank-tab-expansion--deferred-december-12-2026).

## December 3 cumulative source preservation and upstream refresh

The [December 3 snapshot](../snapshots/g1-20261203/README.md) preserves the deployed source over public upstream
`168e64e0baa718f3aa03faa748746f4fb62d1599`, including retained local patches and the matching gathering addon.
The refresh incorporates 146 upstream commits since the November 25 base and retains the 1,500-bot profile,
twenty-character settings, spell-name ground attacks and eligible attack summons, weather pilot, escort jogging
and tree alerts. Its cumulative patch reconstructs the source without requiring private intermediate commits.
It is a source-preservation snapshot, not a newly qualified fresh-install release. The packaged installer
remains on the immutable `g1-20261118` recipe, and the November 28 snapshot remains a historical checkpoint.

Upstream changes include dungeon loot and lingering-combat handling, Wailing Caverns/Naralex and Zul'Farrak
event corrections, Worldforged fixes, and safer bank saving. Focused class changes include Ranger Neurotoxin
Advantage silence, Starcaller Moonlit Slumber breaking, Cultist N'Zoth tentacle melee and Necromancer Bone
Deconstruct handling. Upstream intentionally changes Totemic Smash to a five-target cap and Seismic Wave to
a 25-yard radius. These are upstream changes, not claims that this project authored them.

Local integration retains the Felsworn Inner Demon dummy-effect carrier and starts newly spawned Corla
Nether Beams immediately when she is already in combat. Test-tool repairs cover portable fixtures,
trainer SQL replay, passive/readiness contracts and
owned-data boundaries. The reviewed database supplements preserve Worldforged content, UBRS normal health,
the known Alenna prerequisite and the owned-data gear floor. They require a qualified migration plan;
their presence in the source is not an instruction to run them on another database.

The update is deployed and passed its reviewed automated gate, with 1,500 bots online and progression,
configuration and client compatibility preserved. No client/addon update was needed. See
[verification](g1-verification.md#latest-deployed-source-preservation-g1-20261203) for exact counts,
fixture corrections, unavailable checks and remaining gameplay acceptance.

The original [weather pilot](weather-pilot.md) covered Stranglethorn Vale, Winterspring and Tanaris.
The player confirmed a Tanaris sandstorm on December 4 and later saw a Stranglethorn rainstorm.
A previous forty-minute visit without heavy rain illustrates why one visit cannot establish storm timing.

## November 29 ground-target attack summons

`.casttarget` now accepts qualifying hostile ground-area attacks that create temporary attack summons.
Falcon's Call (`804715`) was the reported case, and the player confirmed its named macro working after
deployment. The command requires a learned eligible attack and retains the normal range, line-of-sight,
resource and cooldown checks. An attack's triggered effects are inspected; a summon name alone does not
make it eligible. Movement, utility summons, persistent pets, slotted summons and friendly ground effects
remain outside this extension.

```text
#showtooltip Falcon's Call
/startattack
/s .casttarget Falcon's Call
```

This uses the same opt-in setting and spell-name/ID command as Meteor. Ordinary `/cast` and action-bar spell
buttons still use their normal aiming behavior. It is not a universal conversion of every CoA area spell.

## November 28 escort and gathering improvement

Normal outdoor escort jogging and skill/tool-aware tree minimap alerts are deployed and healthy on G1.
The player selected normal jogging; scripted pauses and combat behavior are retained.
Tree alerts use Find Trees, Woodcutting skill and a carried compatible axe. The updated gathering addon is
installed. The final native checks passed 211 assertions; one optional custom-map control remains unavailable
because its terrain is missing. Startup, progression preservation and all 1,500 bots online were verified.
The player subsequently completed an escort quest and confirmed the NPC jogged. Tree-alert acceptance
remains a separate follow-up. See the [deployment and preservation record](travel-gathering.md).

## November 25 upstream and targeting improvements

The upstream refresh advances the reference base to `6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa` while retaining
local bot profiles, progression, profession settings, appearance compatibility and other improvements.
Worldforged compatibility retains existing collection identities and supplies the reviewed Kodo Egg fixes.
Historical SQL in the source snapshot is evidence of those changes, not a script to replay against a live realm.

The optional `CoA.GroundTargetCast.Enable = 1` command accepts a learned spell's full name or numeric ID and
casts an eligible hostile ground attack at the selected living enemy's position. It chooses the highest active
learned rank and uses ordinary mana, cooldown, range, line-of-sight and casting checks. The player confirmed
Meteor working. Use the spell name on both macro lines for an automatic icon and tooltip:

```text
#showtooltip Meteor
/s .casttarget Meteor
```

Each press requests one cast at a fixed position; the effect does not follow a moving target. Normal `/cast`
and its manual aiming circle remain unchanged. This does not add client `[@target]` parsing or cover every AoE.
The original version excluded summons; the November 29 extension above admits qualifying temporary attack
summons. Movement spells, utility summons, friendly ground effects and spells with item/special-target
requirements remain excluded. WeakAuras range estimates are independent of the command.

The [Venomancer compatibility recipe](../client-patches/coa-venomancer/README.md) preserves the reviewed
AppearanceCategories eligibility changes used by the matching server and client. It retains the existing
catalogue and strings; it does not claim to rename the incarnation labels. Archive identity and byte-preservation
checks were completed, while rendered Venomancer form acceptance remains a separate follow-up.

## November 24 population expansion

The reference realm increased from 1,000 to **1,500 online bots** through an additive population expansion.
Existing bots and their progression were retained. The checked online distribution contained 71–72 bots for
each of the 21 CoA classes, with approximately balanced races and a wider spread of levels; it does not promise
equal race/level counts at every login. See the [population settings and preservation guidance](playerbots.md#population-and-preservation).

## Restored racial starting zones

Blood Elf and Draenei characters again start in their original racial zones, with their matching intro paths,
instead of being redirected into the Undead and Night Elf starting areas. The focused server regression passed
42 assertions, and the player confirmed the Blood Elf Witch Hunter intro working. Draenei visual acceptance
remains separate. The cumulative snapshot retains this restoration through subsequent upstream refreshes.

## November 22 twenty-character selection

The reference realm now permits **20 active characters on one account/realm**, using the compatible client's
existing scrolling character list. Its server advertised only ten active characters even though the core
and client already had support for larger lists. The update sets `CoA.CharacterSelectionMaxActive = 20` and
`CharactersPerRealm = 20`; `CharactersPerAccount = 128` and `CoA.CharacterSelectionEnable = 1` remain unchanged.
No character activation/deactivation workaround, additional account, client patch, rebuild or database
migration was used.

An isolated native server test created twenty characters on one disposable account and passed eleven
assertions, including advertised maximum/total/active/inactive counts of **20/20/20/0**. The Blood Elf/Draenei
starting-zone regression also passed its 42 assertions. Tests using the installed character-selection Lua
with mocked native APIs passed 170 assertions for list counts, ordering, selection and creation/deletion
mapping. These mocks do not establish native client rendering, event timing or actual selection beyond ten;
explicit in-client creation, scrolling and selection acceptance remains pending.

Deployment verified startup, unchanged binary identity, preserved configuration outside the two assignments,
and unchanged character/account progression checks. The [20-character guide](character-slots.md) records the
configuration, qualification limits and required update audit. This is a separate post-release configuration
recipe: the immutable `g1-20261029` and `g1-20261118` manifests retain their original defaults.

## November 21 wardrobe client repair

Wardrobe set paging could crash the Blood Elf female client when it loaded the Scribe armor family, even
without selecting a set. Two lower-arm models in the client lacked the material and texture lookup data
required by their paired skins. The repair restores the complete models already present in the compatible
client. It preserves the full 3D set grid and normal click-to-try-on behavior.

Both replacement model/skin pairs passed 36 structural checks each. The local installation verified that
38,200 unrelated ordinary archive members were unchanged and that all 38,204 numeric archive identities
were preserved. On November 21 the player confirmed working previews and scrolling through dozens of pages
without another crash. This is acceptance for the reported Blood Elf female failure, not every appearance,
race or unrelated client crash.

The [wardrobe repair guide](../client-patches/coa-wardrobe/README.md) records the diagnosis, exact repair
scope, audit and rollback workflow, and update-preservation requirements. The tool and manifest are separate
from the immutable server release recipes. They use the user's own client assets; no model files, client
archives or crash dumps are published. No server rebuild or database change is involved.

## November 18 source sync

The `g1-20261118` recipe follows the reference realm's upstream base
`437cf5c65bbb003ae180e9239ed89756e3385579`, retaining the previously published bot integration, authored
profiles, dungeon fixes, profession settings and client protocols. Its additions since `g1-20261029` are:

- **Potion of Experience:** item `8180460` uses the same one-second item/category cooldown as the other
  supported potion variants. Repeated use extends the remaining duration at a 25% bonus; it does not increase
  the percentage. Alternate-character eligibility remains enforced. The player reported the repair working.
- **Centaur reputation:** Gelkis and Magram standings remain the individual character's earned values when
  account reputation is shared. A sibling's higher reputation no longer changes the opposing clan choice.
  Legitimate characters friendly with both clans keep that state; this is not a global reputation reset.
  Focused native scenarios cover both choices; follow-up player testing of the affected quest remains pending.
- **Gathering skill filter:** herb/mineral alerts require the learned profession and sufficient effective skill,
  including applicable bonuses, before selecting the nearest eligible nodes. Matching tracking, live-node,
  visibility and privacy checks remain. Ordinary node visibility and harvesting rules are unchanged.
  The existing Gathering Alerts addon and protocol version 1 work without an addon update.
- **Worldforged pickups:** the native pickup module is compiled into the build. An uncollected pickup sparkles
  in the world. Successfully receiving its item records the character's claim, removes its sparkle and makes
  it non-interactable for that character; the object remains as scenery. Opening the loot window alone does
  not consume the claim, and another character has an independent claim.

On November 18 the player confirmed the Worldforged sparkle before collecting Arakor Mace and the lack of
sparkle or interaction afterward. Focused native checks also cover repeat-collection refusal, retained claims
across logout/login, and unrelated ordinary loot. Historical pickups cannot be reconstructed from an empty
claim ledger, so tracking begins when the module is enabled. Prestige resets, full bags, full process-restart
persistence and Worldforged group-roll awards have not been qualified by that focused scenario.

After recovery, the player tanked a dungeon with bots and confirmed objective completion and loot.
That November 18 recipe retains **1,000 bots**, four-point crafting/gathering gains and the two-second cap for
crafting, smelting, mining and skinning. The later reference population expansion does not rewrite this
historical recipe's settings.
See [verification](g1-verification.md) for the exact separation of local gameplay and public recipe checks.

## Server and bots

- CoA classes and specialization-aware bot builds reuse the Zyth CoA bot implementation and authored profiles,
  alongside the upstream Playerbots engine. Personal bot selections and strategies are preserved.
- Role recruitment uses `.playerbots coa tank`, `.playerbots coa heal`, and `.playerbots coa dps`.
  A damage player normally adds one tank, one healer and two damage bots, or uses available LFG matchmaking.
- Tank pulling/aggro, healing, damage, looting, drinking, travel and resurrection have been observed in play.
  The player reported full Wailing Caverns and Stockades clears, including normal LFG completion in Stockades.
- Followers attempt the player's selected mount, including eligible flying mounts such as Blossomback Arboon.
  Ground-mounted bots can switch when the leader takes off, subject to safe mount-change conditions. The player
  confirmed sustained flight and landing/dismounting in the tested scenario. See [playerbot mount matching](playerbots.md#mount-matching-and-flight).
- The reference realm runs 1,500 bots following the additive November 24 expansion. Later startup checks
  confirmed all 1,500 online. Resource use and broad class/dungeon acceptance still need ongoing observation;
  historical gameplay reports from the 1,000-bot configuration are not a new performance guarantee.
- Non-LLM social behavior adds contextual replies and party recovery/status messages with shared pacing limits.
  It does not use an external AI account or language-model service.

## Dungeons and progression

- Burning Crusade and Wrath Dungeon Finder access is enabled. Entrance requirements still apply; a client
  listing alone does not override a dungeon's actual level restrictions.
- Final-encounter lookup, repeat random rewards and status reporting have focused native checks. The LFG
  companion addon displays server-authoritative completion and supports reload/re-entry without guessing from loot.
- Auchenai Crypts testing established successful matchmaking, teleport, combat, recovery and boss completion.
  The initial unknown objective prompted the later tracker repair. A subsequent player run confirmed an accurate
  objective and the expected completion/exit prompt. Every mapped dungeon has not been cleared manually.
- Native talent persistence includes the Defiance/Hellfire Imp correction. The player confirmed saving and
  retaining those selections across logout/login.
- Upstream updates resolved reported Tinker pet-health and turret-display behavior in local play. These are
  observed results, not a claim that AzerothLabWorks authored every underlying upstream fix.
- Book of Artisans filtering respects the primary-profession limit and offers appropriate profession upgrades.
  Duplicate development-profession entries and recipe-list oddities remain known observations.

## Profession and client quality of life

- Crafting and gathering skill gains are configured to four points. Mining, Engineering and later Blacksmith
  crafting were confirmed by the player. Skill-up chances and profession rank caps remain separate rules.
- Crafting, smelting, mining and skinning have a maximum two-second cast time; naturally faster casts stay faster.
  Combat spells, ordinary item use and fishing's channel are outside this cap.
- Native wardrobe/vanity application and logout/login persistence were confirmed after the compatibility repairs.
  Some unsupported catalogue entries can still fail; the repair does not bypass ownership or invent missing assets.
- Generic range support preserves existing WeakAuras. The retired spell-specific helper is not installed.
- Gathering Alerts use actual nearby spawned nodes, the player's active tracking and effective gathering skill.
  The player confirmed visual minimap pings on nodes before the later skill filter. Sound uses the familiar
  MapPing cue; universal sound-device/zoom/client testing is not claimed.
- Optional CoA GM tools and Resource Monitor improve local administration and multi-resource visibility.
- Optional CoAVolFog adds fog/water rendering. It is a separate credited project with a narrow local rendering fix;
  the player reported successful outdoor/flying/water use without an observed FPS problem on their hardware.

## Boundaries

Character databases, credentials, personal action bars and WeakAuras profiles are never release artifacts.
The release is a reproducible source integration. Fresh installer verification does not establish compatibility
with every existing private-server database, client archive or addon combination.
