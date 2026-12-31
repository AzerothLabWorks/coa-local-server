# G1 release verification

Verification describes a particular source release and test scope. A passing source check, a successful
build, and a completed in-game dungeon are different evidence. None certifies every class or dungeon.

## December 23 CoA Gear Advisor 1.0.1

The [reference addon](../client-addons/CoAGearAdvisor/README.md) is independently released through
[AzerothLabWorks/addons](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1). Its reviewed native specialization data derives from the
December 20 G1 realm (core `6eeac317cf1d9d304c77ad3624eae99cbd9b0f43`). The source
[manifest](../client-addons/CoAGearAdvisor/manifest.json) records the retained ChrSpecs DBC fingerprint
and the four installed addon file hashes.

- Lua 5.1 syntax checks passed for the three source modules.
- 88 scoring and 672 integration assertions passed, including the 21 class and 70 specialization profiles,
  item and slot comparisons, specialization planning, launcher creation, click handling, saved drag
  position, reset and simulated reload.
- The reference player confirmed the original advisor and Riftblade planning tooltip in the client.
  Rendered launcher interaction and wider gameplay validation of priority guidance remain open.

The comparisons are based on listed item stats and comparable weapon DPS. Runemaster base-coefficient
examples use verified direct AP/SP terms, with complete combat damage or healing outside the test scope.
There is no server deployment or schema migration associated with the addon.

## December 23 client creation flow repair

The [version-pinned client recipe](../client-patches/coa-character-creation/README.md) passed three Lua 5.1
syntax checks and 124 mock assertions covering a remembered realm, empty advertisement, sole eligible
realm, explicit selection, changed connections, insufficient roster state, slot limits, duplicate clicks,
timeouts, and nested transitions. The prepared archive retained all 1,406 numeric member identities,
including the byte-identical compressed payloads and metadata of 1,401 unrelated members; the three
replacement members were read back and checked by SHA-256. The original archive was backed up and
the installed hash was verified. The reusable recipe also passed preparation, installation and rollback
on a disposable archive with the Windows process inventory mocked for the WSL fixture.

The player reported successful direct character creation entry without choosing the realm again on
December 23. Earlier native customization reset crashes shared an access violation below Lua in
the client's customization extension. The Lua patch addresses the realm detour and screen-state defect.
Whether the intermittent native crash recurs during repeated use remains an in-game verification item.

## December 30 deployment

The [published snapshot](../snapshots/g1-20261230/README.md) includes the two cumulative patches,
paired updates for December 26 trees, and the world migration. The [publication checks](../snapshots/g1-20261230/publication-checks.json)
and [deployment evidence](../snapshots/g1-20261230/deployment-evidence.json) cover different stages.

| Check | Result |
| --- | --- |
| Reconstruct from source | Both public pins plus their cumulative patches produced the expected trees. Applying the paired changes to the December 26 trees produced the same results. All 1,567 Playerbots files matched the staged module in content and executable bits. |
| Gathering | 102 assertions verified height, dry terrain and display availability at 34 possible locations. Startup loaded five additional pools and 34 more pooled objects. Actual gathering and respawns await a player check. |
| Beetle Form | 12 assertions covered the outgoing weapon-hiding flag, weapon draw, attack and equipment preservation. Compare the drawn weapon on the client in and out of form. |
| Weather and chat | The C++20 weather harness passed 2,124 checks. The World chat harness passed 10,289 checks with simulated speakers and timing. The existing chat, party and World PvP harnesses passed too. |
| Native gameplay | 16 scenarios passed 285 assertions in total, including gathering and Beetle Form. Seven weather scenarios covered three original zones and four additions. |
| Backup and rehearsal | We decrypted the backup copy and verified its contents. An isolated restore of four schemas matched all 678 tables after correcting floating-point round trips on the copy and checking equivalent character set declarations. Applying, reversing and reapplying the pilot in isolation reproduced the expected state. |
| Before startup | The comparison found only 34 gameobjects, 34 pool links, five pool templates and one world ledger row added. The three spawn and pool tables matched the trial exactly. |
| Before login | All 15 active player characters retained progress. The 90 progression and profile comparisons passed. Bot identities and prior Worldforged claims were preserved. |
| Realm | 1,500 bots were stable for two minutes. The realm was online with both listeners ready for 30 seconds. Startup retained seven existing spell-proc warnings. Startup showed no errors for the four new changes. |

[Player checks](../snapshots/g1-20261230/README.md#playtest-checklist) remain open. The playtest covers weapon
visibility and how often players encounter nodes, storms and bot exchanges.
The packaged installer remains pinned to November 18.

<a id="latest-deployed-source-preservation-g1-20261226"></a>

## Historical source preservation: g1-20261226

*Historical checkpoint.* The [December 30 snapshot](../snapshots/g1-20261230/README.md) supersedes this build.

The [December 26 snapshot](../snapshots/g1-20261226/README.md) preserves deployed core `4773305c555258130637bf6a260ec03c3d8d2e3b`.
The refresh incorporated 146 upstream commits and retained the existing Playerbots revision and local
changes. The [manifest](../snapshots/g1-20261226/manifest.json) records the revisions and file hashes.
The [deployment evidence](../snapshots/g1-20261226/deployment-evidence.json) covers the final build and cutover.

| Check | Result |
| --- | --- |
| Prospecting | Native checks covered the level 5 and base skill 20 thresholds, login repair, skill and rank preservation, unlearning and disabled settings. The live trainer data matched both thresholds. |
| Stones of Retreat | Both faction lists and the one-time catch-up passed server checks. The tests covered shared hubs, existing spells, saved action buttons, repeat logins and bot exclusion. |
| Dragon Leap | All six ranks passed selected-enemy jump, landing and cooldown checks. The test sent the server command directly. The client macro remains untested. |
| Recovery and SQL | A private restore matched all 671 original tables. The reviewed import applied 207 updates. A repeat import left all 678 resulting tables unchanged. The migration list is specific to the reference database. |
| Before opening logins | All active characters kept their progress. Bot identities and profiles matched the backup, and every existing Worldforged claim was preserved. |
| Readiness | The isolated login test saw the realm and expected character count. All 1,500 bots stayed online for two minutes on G1. After authentication started, the realm flag, both listeners and bot count remained healthy for 30 seconds. |

The final build passed 871 assertions across 14 focused cases and two disabled-setting checks.
Two additional legacy trainer fixtures could not start. The earlier refresh build passed 138 of 145
accelerated scenarios. Five failures also reproduced on the prior build, including four older travel
checks and the battleground setup. The Runemaster scaling check passed with PvE Power enabled
in isolation. G1 keeps it disabled. The remaining intermittent case is described below.

**In-game acceptance is pending** for the [three new features](g1-improvements.md#december-26-jewelcrafting-travel-and-dragon-leap).
The Reaper cast check passed on one normal-speed run and failed on another. The cause remains open.
The battleground climb check passed on the standard Warsong Gulch map. The winter variant and the
standalone Windows Ranger harness still need coverage. The packaged installer remains `g1-20261118`.

<a id="latest-deployed-source-preservation-g1-20261224"></a>

## Historical deployed source preservation: g1-20261224

The [December 24 snapshot](../snapshots/g1-20261224/README.md) reproduces core `c6076df3a534ab30c9fd124e9b0da850863dea7b`.
The [standalone patch](../source-patches/coa-g1-warpdagger.patch) changes how the server grants
temporary Runemaster spells. Warp and Echo Return reach the client through the spell replacement alone.
The [deployment evidence](../snapshots/g1-20261224/deployment-evidence.json) lists each result and the
[publication checks](../snapshots/g1-20261224/publication-checks.json) record both reconstruction paths.

| Check | Result |
| --- | --- |
| Build | 13 source checks, incremental build and one unit test passed. |
| Before and after | Replaying the same two regression scenarios on the December 20 binary produced one extra learned-spell notification per grant. Both saw zero on the new binary. |
| Native gameplay | The initial run passed six cases and failed four. The focused rerun passed all six selected cases with 98 assertions. It covered repeated swaps, return, aura removal, stealth interactions and saved button assignments. |
| Four other scenarios | The same four assertions failed on the December 20 binary. They concern Warp Ready during a specialization change, Sun Ray setup, a button after relog and a specialization slot round trip. They remain open. |
| Deployment | The deployed worldserver matched the tested binary. Backup verification, character progress, bot identities, profiles, schema and migration ledgers passed checks. The realm reopened with 1,500 bots, twenty character slots and Phoenix time. |

After deployment, the player confirmed that Warp appeared in Warpdagger's original slot without
adding another button. The [Echo Rune check](../snapshots/g1-20261224/README.md#check-the-action-bar-in-game)
is still pending. The server change requires no database migration or client update. Fresh installation remains unqualified.

<a id="latest-deployed-source-preservation-g1-20261220"></a>

## Historical deployed source preservation: g1-20261220

The [December 20 snapshot](../snapshots/g1-20261220/README.md) retains upstream
`e49fef4279e96d0de5ea087411461df7e432da7b` and the focused core revision
`6eeac317cf1d9d304c77ad3624eae99cbd9b0f43`, with the cumulative Playerbots patch.
Deployed worldserver SHA-256:
`5bfcff42f7e574e8263f0e3d62a7fbe5029f4ee25fc0d1249d43aa1ff6429af8`.

| Scope | December 20 evidence |
| --- | --- |
| Source/build | Nine source checks, incremental build (132 targets), unit test and standalone World PvP policy harness passed. |
| Native gameplay, pilot enabled | 14 cases and 409 assertions passed, including an exploratory level-scaling control adjusted to G1's actual offset of three. Earlier fixture failures remain recorded. |
| Native gameplay, pilot disabled | Three cases and 118 assertions passed, including an adapted upstream default-off profession control using the real Artisans summon. |
| Actual random bots | Isolated 32-bot startup; six selected cohort members, five saved native War Mode assignments, zero nonparticipant assignments and clean shutdown. |
| Client companion | Artisans Lua 5.1 mock fixture passed 102 assertions; installed addon files match the package. Bagnon's independent offline fixture passed 2,198 assertions and its installed source matches the patch. |
| Live cutover | Fresh verified backup, binary identity and database ledger/preservation checks, normal startup and login readiness, all 1,500 bots online. Phoenix time and twenty active character slots retained. Zero schema migrations. |

These are focused tests and deployment checks. Corrected level-scaling and default-off profession controls
retain their exploratory scope. The actual bot smoke check verifies enrollment and persistence.
World combat behavior, the live trainer window, restored professions and Bagnon inventory sorting await
player acceptance. A fresh install of the December 20 snapshot needs separate qualification.

<a id="latest-deployed-source-preservation-g1-20261217"></a>

## Historical deployed source preservation: g1-20261217

The [December 17 snapshot](../snapshots/g1-20261217/README.md) preserves upstream
`e49fef4279e96d0de5ea087411461df7e432da7b` and compiled local revision
`f5e31d87ccb829d645e8817ddb1ff74e859d8934`. The deployed worldserver SHA-256 is
`c3de401bd8b996008582d4589dadde020c4a30a24d6a19f5e59204134425abf2`.
The final deployment late on December 17 MST passed all 15 required qualification categories. This snapshot retains
source and reviewed settings for recovery; a fresh installation from this snapshot needs its own qualification.

| Scope | December 17/18 deployment evidence |
| --- | --- |
| Source, build and focused harnesses | 105 source checks and 78 focused harness checks passed; source and binaries were frozen and verified. |
| Focused native gameplay | 304 selected scenarios and 4,560 assertions; scoped short mechanical models retain incomplete, review and unconfirmed families outside their accepted coverage. |
| Migration | 188 qualified migrations applied; the repeat import across all four schemas was a no-op. Thirteen optional Azzar migrations remain deferred due to unavailable module/client/terrain prerequisites. |
| Backup and recovery | The fresh final-save backup and external copy passed; the actual isolated cold restore verified all 667 tables, including 142 floating-point tables, exact row counts, checksums, IEEE values, typed constraints and allocators. Eighteen finite charset-display metadata exceptions are documented; raw DDL byte equality is not claimed. |
| Startup and preservation | 1,500 bots stable for 120 seconds; normal realm-online flag and both listeners stable; binary identities, configuration, human progress and existing Worldforged claims preserved before login opened. Authentication protocol and population tests passed. |
| Diagnostics | No new strong fatal SQL/assertion signatures. Nonfatal baseline warnings and new quest autorepair/loot-reference messages are retained in the evidence. |
| Client compatibility | No new client or addon changes. Fresh hashes of 13 critical files and three MPQs, with prior audited identities plus metadata/provider continuity for the remaining archives; a new full-archive rehash was not performed. |

The original failed, unavailable and incomplete reports, fixture corrections and the final qualification remain
separate in maintenance evidence. The focused results do not imply all classes, mechanics, terrain or optional
content were screened. Recovery planning takes current schema compatibility and later player writes into account.

### December 18 clock correction

The game-service container environment was changed to `TZ=America/Phoenix` with the existing binary and database
schema. The database kept its UTC configuration. The fresh quiescent account/character/Playerbots dump and runtime
archive were verified and copied to the recovery drive; this separate configuration-only backup received integrity
checks, without a new cold-restore rehearsal. The reviewed restart retained identical binary and configuration hashes,
migration ledgers, human progression and bot identities. Both actual game processes reported MST, all 1,500 bots
were online and the normal login heartbeat completed. The player logged in and confirmed daytime appearance in
Revantusk Village. This is a direct client observation of the clock correction; full new dungeon and class acceptance
remains open. See [server time](server-time.md).

## December 11 refresh — deployed December 13

The prior deployed core used upstream `ac45af898ec52dfd626dccd35b1002f2eb35c221` and local revision
`a312945dd438a85d28bb77619c86ca54ba1fec20`, with worldserver SHA-256
`69f545b3f5bd706a01610351056ebae4d2bef643d50ed88d2f597fae5e637596`.
The completed gate recorded passing source/build/unit checks, 46 selected focused harness checks at the preceding
qualified revision (including a supplementary Clang run), and 248 selected native scenarios/3,774 assertions with
reviewed evidence reuse. Seven unavailable Worldforged controls and a removed predecessor were kept outside the
selected passing counts. Potion eligibility and the current Witch Hunter Stake change were checked separately;
the reviewed class evidence uses a historical Tier 2 foundation and current Witch Hunter Tier 1 coverage.

All 207 migrations qualified and were applied, with a repeat import check. The active realm resumed with 1,500 bots,
preserved human progression, existing Worldforged claims and client/settings preservation. The post-startup review
accounted for newly created legitimate bot claims and normal realm heartbeat, without replaying migrations or
restoring stale data. The user subsequently reported successful gameplay and customizations. This evidence is specific
to the earlier build and does not replace the December 17 qualification.

<a id="latest-deployed-source-preservation-g1-20261203"></a>

## Historical deployed source preservation: g1-20261203

The [December 3 snapshot](../snapshots/g1-20261203/README.md) records the deployed reference source and
settings separately from the packaged installer. Its frozen upstream is
`168e64e0baa718f3aa03faa748746f4fb62d1599`; the compiled local source is
`c00cd8fcec2e3d9317115fc4fb8acd65b68a3871`. The deployed worldserver SHA-256 is
`84d8979bcdb4aa31bfc6cf9f920eee5d256f4e6e504bdd3e151221a682fe2bfe`.
Public source reconstruction and package checks are recorded with the snapshot. Publishing source does
not repeat the server build or qualify a fresh installation.

| Scope | December deployment evidence |
| --- | --- |
| Source and build | The build completed and 87 source-stage checks passed. |
| Focused native checks | 554 cases with documented resolutions; 13 unavailable focused profiles remain unavailable. |
| Old/new comparisons | 21 comparisons; this is not certification against an authentic reference captured with the same runner. |
| Long native run | 37,038 original passes and six original failures across 37,044 cases. Five invalid rage fixtures were corrected narrowly and all five reruns passed, with their expectations unchanged (124 rerun assertions). One optional WarGames case remains unavailable and receives no qualification credit. |
| Migration qualification | 391 upstream updates plus four local supplements were qualified against an isolated restored copy, including first apply, ledger preservation, a late-failure transaction rollback and a final no-op. |
| Live migration | All 395 reviewed updates applied; historical migration records, progression, Worldforged claims and Playerbots tables were preserved through migration. |
| Startup and configuration | Actual executable identities, startup revision, database connectivity, listeners, 1,500 online bots and retained settings were verified. |
| Login protocol | Standard build-12340 authentication/realm-list checks passed; this does not establish an actual Ascension client login or post-update gameplay. |
| Idle service health | Process start times remained unchanged through a Windows-only idle interval after the temporary maintenance anchor was released. |
| Backup | Fresh final-save archives and the external copy passed completeness and checksum checks. An earlier isolated restoration qualified migrations; the final backup itself has not had a separate restore rehearsal. |

The reviewed global release gate accepted the documented resolutions. Original failed, incomplete and
exploratory reports remain retained. Statistical sampling gaps, missing authentic reference recordings and
model/fixture timing limitations remain unqualified; they are not silently counted as passes. This evidence
does not qualify the snapshot as a fresh community installer. New upstream gameplay acceptance remains pending.

During maintenance, the old world process hit an aura-cleanup assertion on shutdown before the new binary
or migrations ran. A controlled restart of the old binary then saved and stopped cleanly; no old character
snapshot was restored. **The underlying shutdown assertion remains unresolved.** This update does not
claim to fix it. Recovery must account for current schema compatibility and any later player writes.

Operational checks also required narrow repairs for quoted MySQL option values, Docker's observed
`OomKillDisable` transition from `false` before startup to `null` afterward, and legitimate new Worldforged
claims by existing bots after startup. These were separately qualified without relaxing the offline
migration requirement to preserve every original row or replaying completed migrations. They are private
deployment evidence, not a claim that the public installer now supports arbitrary live upgrades.

The [escort/tree record](travel-gathering.md#qualification) and [weather record](weather-pilot.md#build-and-native-qualification--november-28)
retain their earlier focused qualification. The player subsequently confirmed escort jogging and Falcon's
Call casting through the named macro. On December 4 the player observed a Tanaris sandstorm and accepted
its appearance. No audio or performance measurements were reported, and this does not certify a complete
weather cycle. A player later observed a Stranglethorn rainstorm. Tree alerts, Winterspring snow and
rendered Venomancer forms remain separate follow-ups. See the [weather guide](weather-pilot.md) for timing.

## Historical source preservation: g1-20261128

Publication of the [November 28 snapshot](../snapshots/g1-20261128/README.md) reconstructed the exact core
tree from public upstream `6d8ceba` plus its cumulative patch, and verified the separate Playerbots pin and
patch against all 1,559 retained module files and their executable modes. Its build qualified 211 native
escort/tree assertions. The optional custom-map control remained unavailable. Those retained results belong
to that snapshot and do not substitute for the December evidence above.

## Packaged installer source recipe: g1-20261118

This recipe synchronizes the published source with the maintained reference realm's upstream base
`437cf5c65bbb003ae180e9239ed89756e3385579` and local overlays. Its public reconstruction and repository-check
results are recorded in the [recipe qualification summary](../releases/g1-20261118/qualification.json).
The October 29 clean public build and empty-database startup evidence below belongs to that earlier recipe;
it does not establish an uninterrupted fresh installation of the November source recipe.

At the November 18 publication, the repository suite ran **141 checks: 139 passed and two optional external WeakAuras fixture checks
were skipped**. This includes 59 installer checks; command-line help also passed. These tests use fixtures and
do not establish server startup.
The first new empty-database trial exposed a missing canonical challenge character table used unconditionally
by the new core. The fresh bootstrap now imports that hash-checked schema for this exact core revision while
leaving challenge gameplay disabled; the earlier recipe is unchanged. The failed trial was isolated and did
not modify the playable realm. The corrected empty-database bootstrap passed. A separate startup probe then
exposed a race when auth and world started together: auth could mark the realm offline while world was still
initializing. The installer now waits for the world listener and readiness marker before starting auth,
then checks realm-online flags through the native world heartbeat and auth refresh without overwriting them.
The final isolated probe passed the corrected bootstrap and ordered startup with the realm-online check.

Fresh initialization verified all 318 canonical world base tables, the required challenge and Worldforged
character schemas and their migration identities, and the exclusion of Worldforged placement SQL. No player
snapshot was imported: account and character tables began empty. Native pool creation then produced 201 bot
accounts and 2,010 bot characters with automatic login disabled and zero online characters. The experience
potion's one-second cooldown was also verified.

Auth and world internal listeners remained healthy without restarts or OOM termination. The realm's offline
flag cleared through the native heartbeat and stayed online for 25 seconds to cover auth's refresh. That
combined wait took 622.6 seconds, within its 650-second bound; total startup took 654.2 seconds. All test services and the
database stopped cleanly with exit code 0 afterward. Existing spell/DBC and disabled-command validation
warnings remained; no missing-table, prepared-statement, unknown-column or database-connection failure was
found in the final startup.

This probe reused the exact previously qualified binaries and supplied compatible data in an isolated
network namespace. Startup retries used the same newly initialized database. It exercised fresh database
bootstrap and the equivalent ordered startup/read-only realm checks,
not a new C++ build, a fresh Docker toolchain build or an uninterrupted public `install`/`start` invocation.
It did not exercise public ownership labels or published host ports; those guards were covered by repository
fixtures. In-game login and a dungeon on this fresh community installation remain separate acceptance work.

The reference realm's Worldforged deployment reused the unchanged binary that had passed its focused native
source/build qualification. Its SHA-256 is
`4e696a58cb7301d76c639c9329f861aa5186fbf02501a585fd8570dd8b93f46d`.
A source audit matched all 20,781 in-source inventory files to the prepared build record. This is evidence for
the maintained local build, not a promise of identical compiler output on another machine.

On November 18, `tools/verify_all.py` ran the focused `g1-worldforged-arakor-collection` gameplay scenario
against a fresh isolated restoration of the final-save database backup: **VERIFY ALL: PASSED**, 56 assertions,
with a simulated clock. Original table checksums remained unchanged, disposable schemas were removed, and
no migration was applied to the playable realm. That invocation intentionally skipped source, build, unit and
harness stages for the unchanged previously qualified artifact; it was not a new full-suite run.

The scenario covers per-character sparkle/update flags, awarding and claiming the item, repeat-loot refusal,
logout/login persistence, independent party-member claims, and an ordinary-loot control. The player then
confirmed the visible sparkle before collecting Arakor Mace and its removal and interaction lockout afterward.
Client logout/login after that specific pickup has not been separately reported. Full process restart,
prestige reset, full bags and group-roll Worldforged awards remain outside this focused acceptance.

The gathering skill-filter qualification covered its focused native scenarios, including effective skill
bonuses and filtering before the nearest-node limit. The potion and centaur repairs have their own focused
native scenarios. The player reported the potion repair working; the centaur quest follow-up remains pending.
These checks supplement the earlier dungeon, bot and profession evidence; they do not certify every quest,
class, item or world pickup.

## Historical release: g1-20261029

| Scope | Result |
| --- | --- |
| Public source reconstruction | Exact public core and Playerbots pins fetched; complete patches applied and changed-file hashes/modes matched. |
| Native source checks | 15 checks passed against the public core baseline. |
| Fresh toolchain | Dockerfile built from the pinned Ubuntu image; package dependencies installed successfully. |
| Fresh native build | Clean configure/compile and the native unit suite passed through `tools/verify_all.py`. |
| Empty database initialization | Passed against new isolated storage: all 318 world baseline tables verified, canonical character schema and required ledger imported, native migrations and reviewed Playerbots profiles applied. No player snapshot was used. |
| Game service startup | Actual internal login/world listeners and published ports became ready, with no restarts or OOM termination. Runtime updaters were disabled and intended settings verified. |
| Fresh bot/profile data | 71 CoA rotation names and 2,520 rules verified. With automatic login disabled, initial pool creation produced 201 bot accounts and 2,010 bot characters, with zero online characters. |
| Managed backup | Created from the isolated test database with game services stopped. Compressed-stream integrity, completion footer and receipt hash passed; restore has not been rehearsed. |
| Repository fast checks | 119 passed; one existing optional WeakAuras fixture skipped. This includes 41 installer guard tests. |
| Native client patch tooling | 24 synthetic safety/install/rollback tests passed. All five retained archive variants prepared successfully on copies; unrelated ordinary members were preserved. |
| Companion addon packaging | GM, gathering, resource, LFG, deterministic packaging and disposable-client install/rollback tests passed; see the addon repository for scope. |
| Optional graphics | Complete helper execution from new source/build directories passed on Windows with VS2022 x86 and Windows SDK 10.0.26100.0. Both `vfog_harness` (Direct3D 9 rendering checks) and `comments` passed; five output hashes were recorded. Prerequisite installation on a clean machine and in-game acceptance on other hardware remain pending. No client files were installed. |

Qualification ran in stages. The source was reconstructed from public pins and patches, then compiled in a new
toolchain/build directory. The final empty-database and startup probe reused those exact qualified binaries
while testing the corrected bootstrap and management tooling against a new database. This is not a claim that
the final installer was rerun as one uninterrupted end-to-end command after every tooling correction.

Earlier isolated attempts exposed missing build-network access, a MySQL client option mismatch, a mandatory
character-ledger dependency and startup/permission checks. Those issues were corrected and exercised in the
subsequent targeted checks. Failed installations were retained rather than replaying an ambiguous bootstrap.
The existing playable realm and its data were not changed. The [qualification summary](../releases/g1-20261029/qualification.json)
records the tested inputs and scope without publishing private runtime data.

The native `verify_all.py` source, build and unit stages passed; its additional database harness and gameplay
stages were skipped in that build invocation. The separate fresh-bootstrap/startup probe described above and
historical player acceptance are separate evidence, not a substitute for claiming those skipped stages passed.

## October 30 client-tool compatibility update

The current repository additionally recognizes the exact clean `WeakAuras/Prototypes.lua` from the
separately packaged Ascension WeakAuras source, preserving its original bytes. The old wrapper and already
repaired variants remain supported; unknown/customized variants and unreviewed native client identities
still stop for review. This does not update the server baseline frozen by `g1-20261029`.

All **27 focused client-patch tests passed**, including the exact public upstream file, unchanged-byte
installation/rollback fixtures, and unknown-input rejection. The tests use disposable fixtures, not a live
client. Repeat with `python tests/test-client-patches.py --weak-auras-prototype PATH`, where `PATH` is the
clean file extracted from the [separate WeakAuras package](https://github.com/AzerothLabWorks/addons/blob/main/docs/weakauras-coa.md).
Without that optional file, its external-source test is explicitly skipped. This is not an in-game acceptance
claim for the newly packaged download.

## Gameplay evidence

See [improvements and acceptance](g1-improvements.md) for the player's observations on the existing G1 realm:
1,000 bots in the world, full dungeon runs, role availability, recovery/resurrection, profession improvements,
talent persistence and gathering visual alerts. Those observations concern the maintained local G1 build.
Community installer qualification uses independent storage and does not copy its character database.

## Repeating checks

```bash
bash tests/run.sh
```

The fast repository suite requires Python 3.11+, Bash, Git and Lua 5.1. It uses disposable fixtures and does
not deploy a playable server. The optional real-client tests use privately supplied archives; those archives
are not published.

The fresh installer invokes the pinned native source's `tools/verify_all.py` for source, build and unit stages.
Its report is saved beneath the new runtime's `state/verification/report.json`. Additional native gameplay
harnesses may require explicit isolated-database settings and are not silently treated as passing when absent.
Retained development harnesses can refer to historical fixture names and private qualification guards; those
are not production configuration or account data.

The installer checks all recorded DBC fingerprints. Terrain directories are currently checked for presence
and nonempty contents, not a complete byte fingerprint: the operator must supply matching client terrain.
Do not interpret that check as proof that a different terrain extraction is compatible.

## Remaining acceptance

- A community user's fresh client login, character creation, bot population and full dungeon run.
- Rendered acceptance of the new GM character/realm confirmation UI.
- More minimap sizes/zoom settings and sound preferences for gathering alerts.
- A restore rehearsal of the community installer's generated backup before describing that command's output as restore-qualified.
- Existing-server automatic upgrades; the current tool intentionally does not offer them.

Source packaging and installation checks do not require restarting the established local G1 realm.
