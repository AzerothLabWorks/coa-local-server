# Updates and preservation

G1 installs a frozen source recipe. Updating a repository checkout or discovering newer upstream commits does
not upgrade an installed realm. The current tooling provides a fresh installer and backups, not an
automatic live migration tool. `g1-20261118` is a new source recipe; `g1-20261029` remains immutable.

The [December 24 snapshot](../snapshots/g1-20261224/README.md) reconstructs the deployed core and
Playerbots source from public pins. It includes the Runemaster Warpdagger fix, the World PvP pilot,
profession restoration, live Book of Artisans refresh, earlier local improvements and reviewed settings.
Fresh installation needs separate qualification. The November 18 installer recipe stays frozen.
The December 17 snapshot and associated migration evidence remain available for historical comparisons.

## Check for upstream work

```bash
python3 scripts/g1.py update-check --dir ~/coa-g1
```

This read-only command compares the installed core commit with upstream `main` and prints both identities.
It does not fetch into the installed source tree, merge changes, build, modify databases, or restart anything.
A different commit means there is work to assess, not that every upstream change is compatible or that a
reported gameplay issue has been fixed. Playerbots, client patches, and local overlays also need review; the
command is not a complete compatibility assessment.

Our maintenance cadence is a weekly review, with focused fixes when needed. An external scheduler may run the
read-only check, but deployment is a separate maintenance decision. There is no unattended pull-and-restart job
in this repository.

## Prepare the next release

Preserve the current reference profile: 1,500 bots with existing identities and levels retained, twenty active
character slots, four-point profession gains, the 2,000ms cap, spell-name/ID ground-target casting, original
Blood Elf/Draenei starts, and all earlier gameplay/client compatibility improvements. The snapshot's
`reference-settings.json` is a comparison aid, not a complete replacement configuration. Gathering alerts
also depend on their module's enabled setting; weather requires global weather enabled as well as the pilot flag.

For a core tree matching the December 20 snapshot, apply the
[Warpdagger patch](../source-patches/coa-g1-warpdagger.patch) once using the
[tree checks](../snapshots/g1-20261224/README.md#update-a-december-20-source-tree). The December 24
cumulative core patch already includes it. The change requires a worldserver rebuild and preserves
the existing Playerbots tree, database schema and client. Carry both Runemaster regression scenarios
forward when merging later upstream changes.

The December 20 and 24 cumulative patches include the following earlier changes. The separate patches
document an incremental porting path from the December 17 source. Apply either the cumulative or the
incremental recipe.

The December 19 focused profession restoration is preserved as
[`coa-g1-restore-professions.patch`](../source-patches/coa-g1-restore-professions.patch). Apply or port it after
the December 17 cumulative core changes. The patch introduces `CoA.Professions.AllowJewelcraftingAndInscription`
(default `0`); the December 20 deployed G1 runtime explicitly sets it to `1` in `coa.conf`. It restores ordinary training and
recipe/Tradesman's Scroll access for CoA classes through the shared profession policy while keeping
expansion, skill, rank and primary-profession slot rules. There are no schema or client changes.
Preserve the G1 setting and the enabled scenario alongside the implementation. Check the actual active
runtime for the deployed revision and setting.

The December 20 deployed update adds the
[`Book of Artisans live refresh`](../client-patches/coa-artisans-refresh/README.md) and retains the December 19
profession restoration. Preserve [`coa-g1-artisans-live-refresh.patch`](../source-patches/coa-g1-artisans-live-refresh.patch)
after the earlier profession patch and preserve the matching installed `CoAArtisansRefresh` addon. It requests native trainer lists on skill and level changes while the book is visible,
with server-side owned companion validation and request throttling. These patches require no schema changes.
Check the current runtime and installed addon identities before subsequent refreshes.

The same December 20 deployment adds the World PvP pilot. Preserve
[`playerbots-world-pvp-pilot.patch`](../source-patches/playerbots-world-pvp-pilot.patch) in the retained Playerbots
source and [`coa-g1-world-pvp-tests.patch`](../source-patches/coa-g1-world-pvp-tests.patch) in the core source.
The pilot defaults off. G1 opts in with `AiPlayerbot.WorldPvPPilot.Enable = 1`,
`AiPlayerbot.WorldPvPPilot.ParticipationPercent = 25` and `AiPlayerbot.WorldPvPPilot.MinimumLevel = 20`.
Eligible autonomous random bots adopt real War Mode while rested and keep their persistent cohort.
An owned ruleset assignment can safely roll back at a rested point. Initiations honor existing native
PvE, settlement and faction restrictions, cap level differences at four and allow a five-minute target
respite, with self-defense and ordinary team battles preserved. Keep the realm type PvE. Mode changes
are intentionally bot-only; preserve current human progress and include bot pilot assignment state
when rehearsing or recovering a deployment.

The independent [Bagnon inventory sorting patch](../client-patches/coa-bagnon-sort/README.md) preserves
the December 18 client improvement. Follow its source fingerprints and Lua test fixture when porting
the change to another Bagnon version.

The [escort jogging and tree-alert improvement](travel-gathering.md) was deployed to G1 on November 28.
Preserve its opted-in `CoA.EscortJog.Enable = 1` setting, core patch, module/addon protocol changes and focused
tests together. It is separate from the immutable installer recipes; those historical defaults remain unchanged.

The [three-zone weather pilot](weather-pilot.md) was deployed to G1 on November 28 after passing its rebuild,
isolated native-server qualification and startup checks. Preserve G1's opted-in `CoA.WeatherPilot.Enable = 1`
setting and implementation together with its standalone and native regression checks. Fresh installations
still default to `0`, and historical release recipes remain unchanged. Rendered weather and performance
acceptance are separate from automated qualification; do not silently enable the pilot for other realms.

The November 29 ground-target extension permits qualifying temporary attack summons, including the
player-tested Falcon's Call macro. Preserve its classification and negative controls: this is not permission
to turn movement abilities, utility summons, pets, totems or friendly effects into hostile target casts.

The December 3, 11 and 17 refreshes retained historical migration records while qualifying and applying 395,
207 and 188 updates respectively, against the realm's state at each cutover. These are historical migration
plans. Local supplements preserve Worldforged collection identities and content, UBRS normal health, the known
Alenna quest prerequisite, the owned-data gear floor, Forgotten Sack loot and retained Spitelash pickup height.
The optional Bazaar operations use database-local table guards. Review current migration identity and checksum
history, schema prerequisites and affected data before preparing a new plan; source presence alone does not
qualify replay. Keep repaired test tooling, scenario contracts and original failure evidence alongside any later
comparison. The December 17 actual cold restore required exact database values and typed constraints (including
floating-point values that plain text dumps may round), with finite redundant charset-display exceptions
reviewed explicitly. Repeat-import checks must preserve existing ledger entries and leave no changes.

The December 18 [server-time correction](server-time.md) aligns the reference G1 realm with Phoenix/MST.
Preserve `TZ=America/Phoenix` in both game-service containers when replacing them; the database stays on
its existing UTC/system-time configuration. Resolve the current container IDs from the management profile
and private timezone override, since immutable historical deployment records retain the earlier IDs.

For each proposed update:

1. Record the running binary hash, installed release manifest, source pins, patch hashes, configuration, and
   database migration ledgers. A Git `HEAD` alone does not describe a patched build.
2. Freeze one upstream revision. Review substantive source changes, local patch overlap, migration names and
   checksums, and genuine client/DBC/terrain requirements. Preserve Playerbots integration and authored profiles.
   Preserve the opted-in twenty-character settings and run the character-selection audit below.
   Apply the client preservation check below when reviewing the installed client or proposing client changes.
3. Integrate in a separate checkout and runtime. Follow that checkout's `AGENTS.md` and run
   `tools/verify_all.py`. Record failed, skipped, unavailable, and passing checks distinctly.
4. For an upgrade, prove the migration against a recent private copy of the current realm's data, including
   character/account counts, talent persistence, professions, appearances, Playerbots, LFG completion and rewards.
   A separate fresh-install release also needs an empty-database bootstrap, build, native startup and client
   acceptance procedure appropriate to that release.
5. Preserve the frozen source, settings and qualification record in a new snapshot or, once fresh-install
   qualification is complete, a new immutable installer recipe. Document changed requirements and the reviewed
   upgrade procedure before asking users to apply it.

Keep new feature work out of maintenance unless it is explicitly part of the release. Do not change bot counts
while comparing an upstream refresh. Keep source/module revisions, world-content baseline, and SQL overlays
together; do not mix patches from the historical installer with the G1 recipe.

## Character-selection preservation check

The November 22 reference-realm update enables [twenty active characters](character-slots.md) through existing
server and client support. Preserve `CharactersPerRealm = 20` and `CoA.CharacterSelectionMaxActive = 20`, with
`CharactersPerAccount = 128` and `CoA.CharacterSelectionEnable = 1`. The public October 29 and November 18
release manifests still advertise ten active characters; copying their configuration over an opted-in realm
would undo this improvement. Do not rewrite those historical manifests to conceal the difference.

Resolve the current runtime through its management routing and active marker, then identify the actual
worldserver configuration and loaded module directory from its command and mounts. Run the read-only audit
against the current files, the prepared candidate files before cutover, and the installed files after startup:

```bash
python3 scripts/character-slots.py audit \
  --world-config /path/to/runtime/etc/worldserver.conf \
  --coa-config /path/to/runtime/etc/modules/coa.conf
```

A failed or unavailable audit is not a preservation pass. Investigate it before deploying a candidate that
claims to retain the twenty-character feature. The audit reads files only: inspect environment overrides and
effective load paths separately, verify startup, and keep rendered client acceptance distinct from file checks.
If upstream changes the count protocol, enumeration, creation or selection logic, repeat focused native
qualification and the client checks in the guide.

Never hide, deactivate or delete existing characters to make a lower limit fit. After characters beyond ten
have been created, restoring an old ten-character advertisement can hide access to them. Preserve the current
roster and progression while diagnosing; do not restore an old character database or automatically lower limits.

## Client preservation check

Preserve [CoA Gear Advisor 1.0.1](../client-addons/CoAGearAdvisor/README.md) as an independent
client addon. The [canonical release](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1) pairs the four addon files with its manifest
and checksums. Verify the retained specialization data after upstream class, talent or item-scaling changes,
review the ordinal gear priorities, rerun the Lua fixtures and retain per-character settings when updating.
The original advisor and Riftblade planning tooltip received player acceptance, with movable-launcher
interaction still awaiting rendered-client confirmation.

Preserve the [December 23 character creation flow repair](../client-patches/coa-character-creation/README.md)
when reviewing compatible client archives or character-selection changes. Match all three GlueXML member
identities and the reviewed archive fingerprint, keep the realm-card protocol and twenty-slot settings,
and repeat the mock and manual creation checks. Review changed upstream GlueXML instead of copying an
old archive over a new client. The player accepted direct creation entry; native crash recurrence remains
an open observation item.

Preserve the separately qualified [Venomancer incarnation appearance data](../client-patches/coa-venomancer/README.md)
on both server and client. Its prepare-only recipe checks a recognized base and changes only the reviewed
eligibility/form fields. Unknown newer data must be reviewed; do not overwrite a newer catalogue with this
older payload. The recipe does not install archives, rename form labels or prove rendered form acceptance.

Server builds and deployments must leave existing client files, addons, appearance catalogues and player
settings intact. The November 21 [wardrobe model repair](../client-patches/coa-wardrobe/README.md) is a
separate client change: it replaces only the two incomplete Blood Elf female Scribe lower-arm models and
preserves full 3D set previews. Do not lose it by restoring an older complete client archive during maintenance.

Record the wardrobe tool's read-only audit with the maintenance evidence. Repeat it after any client updater,
archive replacement or recovery, before declaring client compatibility preserved:

- Recognized repaired models and matching skin dependencies need no replacement.
- Recognized broken models indicate that the repair was lost. Prepare a new qualified repair and private
  backup for the current client, then install only with the game and launcher closed.
- Unknown model, skin or executable identities, extra providers, or an unrecognized archive needing repair
  require inspection. They may contain a newer upstream
  fix; do not silently add their hashes to an allowlist or replace them with the older donor geometry.

Retain the repair manifest, tooling and tests when integrating new upstream source. Keep exact archive/member
identities and rollback records with the private client backup, not public release assets. MPQ locale names
alone are insufficient: the reviewed utility labels both neutral locale `0` and US English `0x409` as `enUS`.
The wardrobe tool checks numeric identities so a repair cannot silently create a second locale variant.

After a new client version is reviewed, test repeated set paging and try-on with the Scribe family on a Blood
Elf female. The November 21 player confirmation covers the repaired reference client, not future client
builds. General server qualification or a successful addon load does not replace this rendering check.

## Database boundaries

Fresh bootstrap runs only against a new isolated database with no non-system tables. It verifies the core world
baseline, applies the allowed modules through the core importer, initializes the empty Playerbots schema, and
records the reviewed Playerbots migration checksums. Vendor custom SQL is excluded. Runtime core and Playerbots
database updaters are disabled after this deterministic initialization.

The core unconditionally prepares a query against `character_worldforged_loot`. Fresh bootstrap imports the
complete canonical character base, then the one pinned Worldforged character-ledger schema and its migration
checksum before preparing database statements. Its obsolete-cache cleanup is allowed only within the
proven-new schema; this bootstrap must never be used on a player's existing character database.

Core revision `437cf5c65bbb003ae180e9239ed89756e3385579` also accesses `coa_character_challenge` during
startup even when the optional Challenges module is disabled. For that exact revision, fresh bootstrap
additionally imports the hash-checked canonical challenge character schema and records its migration identity.
This supplies the required empty tables and schema definitions; it does not enable challenge gameplay or
import challenge world definitions or seed data. The October 29 revision keeps its original bootstrap
requirements. Unknown core revisions require a reviewed dependency list instead of guessing which SQL to run.

The November 18 recipe compiles **`mod-worldforged-pickups`** for native sparkles and per-character collection.
Compiled modules and modules allowed to run SQL are separate lists: Worldforged's historical world-placement
SQL remains excluded. The reference realm already had the required ledger and needed no new migration to
enable the module. Do not replay old Worldforged placement migrations or clear an existing claim ledger.
The older October 29 recipe imports the required ledger but leaves the pickup module disabled.

The runtime database user has ordinary data-access permissions and table-scoped `DROP` on only
`acore_characters.guild_member_withdraw` and `acore_characters.gm_ticket`. The core's daily guild allowance reset
and GM ticket reset use `TRUNCATE`, which requires that permission in MySQL. Database-wide schema modification
privileges and runtime migration auto-updaters remain disabled.

The empty-database bootstrap is not a live-upgrade mechanism. Do not enable runtime auto-updates or manually
replay every SQL file to make an existing installation resemble a fresh one. Migration filename reuse or a
changed checksum requires investigation; silently rehashing the ledger can hide an incompatible history.

Existing player state belongs to the running realm. Preserve accounts, characters, inventories, progress,
talents, appearances, professions, and Playerbots state. Do not replace these with an old development snapshot,
reseed profiles over live data, reset characters, or overwrite a user's client catalogue during an update.

## Maintenance and rollback

### Credit checkpoint before live deployment

Effective December 13, 2026, each rebuilt G1 deployment requires a fresh manual credit check by the user.
Prepare and qualify the candidate separately while leaving the working realm playable.
Once the candidate is ready, summarize the checks completed and the remaining deployment work, then ask the
user to check their available credits/usage and explicitly confirm proceeding with that update.

Do not stop the live realm, apply live migrations, change management routing or restart services for cutover
until that confirmation arrives. Standing permission to rebuild/deploy, the weekly maintenance window,
being logged out, and a credit reset reported before lengthy preparation are not substitutes. If preparation
continues substantially after a credit confirmation, obtain a current check before beginning disruption.
Record the confirmation and its timing with the private maintenance evidence; do not commit account details.

Plan for the entire remaining operation: a fresh verified backup, migration and repeat-import checks, full
1,500-bot startup, authentication, the configured realm heartbeat and cache refresh, final verification and
schema-aware recovery. The December 13 update used a ten-minute world heartbeat and a twenty-second auth
cache refresh; inspect the actual source and configuration for each future update rather than assuming an
immediate online flag. Give estimates with uncertainty, not a fixed credit-percentage threshold or a guarantee
that usage will last. An early usage check can help plan lengthy builds; it does not authorize later cutover.

If credit availability, reset timing or the user's confirmation is uncertain, retain the candidate, build
outputs and honest qualification evidence, leave the current working G1 available, and resume after a new
check. Do not begin live maintenance in anticipation of credits resetting partway through. Apply the same
checkpoint to scheduled G1 rebuilds without enabling or changing any paused schedule. A separately authorized
configuration-only restart on the same binary and schema follows the normal maintenance authorization, current
session check, backup and readiness procedure.

### Backup and recovery

An upgrade also requires a player-free maintenance window and a backup of the **latest** realm data before the
switch. Standing maintenance authorization governs restarts; rebuilt deployments also require the credit checkpoint above.
Check actual non-bot sessions immediately before disruption and defer if a real player is online.
Keep the existing binary, configuration, release recipe, and database backup until acceptance completes.
Backups must be restored and checked in isolation before being described as rollback-tested.

Switching an older binary back is safe only if it understands the current database schema and data. Restoring an
older database after more gameplay would discard that progress. Rollback planning must state whether schema
changes are reversible and what happens to progress since the backup. If the answer is unknown, do not promise
an automatic rollback.

See [installation and backups](g1-installation.md) for the current commands and limitations, and
[verification](g1-verification.md) for this release's actual evidence.
