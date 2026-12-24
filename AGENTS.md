# Repository maintenance

Follow the user's authorized scope and the update process in `docs/g1-updates.md`.
Repository documentation/tooling work does not require changing a running realm or client.

## G1 deployment requires a credit check

For rebuilt G1 deployments, follow the credit checkpoint in `docs/g1-updates.md`.
After the isolated candidate is qualified and before live shutdown, migration, routing change or restart for
cutover, obtain the user's fresh, explicit confirmation that they checked their available credits/usage and
want to proceed with this deployment. Standing maintenance authorization, a scheduled window, a logout confirmation,
or an earlier credit reset does not satisfy this checkpoint.

Keep the working G1 runtime available during isolated preparation. Present the remaining cutover work and
allow for backup, migrations, full bot startup, realm heartbeat/cache delays, verification and recovery.
If confirmation or sufficient reserve is uncertain, save the candidate and evidence and wait with G1 playable.
Do not invent a minimum credit percentage or guarantee uninterrupted execution. Do not start a disruptive
step expecting a later credit reset to finish it. This rule also applies to scheduled G1 rebuilds. A separately authorized configuration-only restart
using the existing binaries and database schema follows the maintenance authorization and backup requirements.

## Preserve the current G1 snapshot

Read `snapshots/g1-20261224/README.md` and `reference-settings.json` when preparing an update or recovery.
The reference realm now uses 1,500 bots, additive bot population preservation, twenty active character slots,
spell-name/ID ground-target casting including eligible temporary attack summons, original Blood Elf/Draenei
starts, the opted-in three-zone weather pilot,
outdoor escort jogging and skill/tool-aware tree alerts. Retain the earlier profession, dungeon and client work.
Compare the actual active runtime and deployment records; a newer qualified snapshot may supersede this one.
Retain the December 24 silent temporary grants for Warpdagger and Echo Rune, including both native
regression scenarios. Keep the comparison against the prior binary and pending in-game checks in the
[verification guide](docs/g1-verification.md#latest-deployed-source-preservation-g1-20261224).

Preserve the December 19 Jewelcrafting/Inscription restoration patch and opted-in profession setting
documented in `docs/g1-updates.md` when carrying the December 20 deployed runtime forward.
Preserve the Book of Artisans live refresh protocol and matching `CoAArtisansRefresh` addon when
carrying the December 20 combined deployment forward; see `docs/g1-updates.md`.
Preserve the opt-in World PvP pilot, Playerbots source patch and policy harness together when carrying
the December 20 deployed source forward; retain the native PvE and safe-town rules.
Preserve the version-aware Bagnon inventory-sort patch and its tests during client updates; see
`client-patches/coa-bagnon-sort/README.md`. Check the installed source fingerprint before replacement.
Keep the gathering module and its version 2 tree protocol/addon together. Preserve the Venomancer client/server
appearance compatibility recipe alongside the wardrobe repair. Never replay historical SQL blindly or reset
bot/character data. The snapshot is a source-preservation bundle, not a qualified fresh installer release.
Keep the December source/test-tool repairs and reviewed supplemental SQL with the cumulative source.
Preserve current and legacy potion eligibility, the Witch Hunter Stake data guard, bank-vanity summon learning,
Chronomancer Slipstream manual placement, shared taught-ability ownership cleanup, optional Bazaar SQL guards
and retained Worldforged pickup identities. The companion gathering directory contains the tested addon and
support files used by the source harness; use the matching companion with the module and preserve its integrity.
Those SQL files are not a reusable live migration plan: qualify their identities, checksums, prerequisites
and data preservation against the actual current database before applying anything. Preserve raw failed,
unavailable and incomplete test reports; a corrected fixture or unavailable control is not an original pass.

## Preserve twenty active character slots

Read `docs/character-slots.md` when preparing a server update, release, recovery, or character-selection change.
The reference G1 realm uses `CharactersPerRealm = 20`, `CharactersPerAccount = 128`,
`CoA.CharacterSelectionEnable = 1`, and `CoA.CharacterSelectionMaxActive = 20`.

- Audit the resolved active and proposed runtime configuration with `scripts/character-slots.py audit`
  before cutover, and repeat against the deployed files after startup. Require a passing result for this
  profile; treat missing files, duplicate keys and unexpected limits as unresolved checks.
- Identify actual configuration paths from management routing, process arguments and container mounts;
  review environment and other module overrides separately. The file audit does not prove loaded settings,
  existing roster sizes or native client behavior.
- Preserve both the realm creation limit and the maximum advertised to the client. Do not revert the
  advertised limit to ten, hide/deactivate existing characters, reset rosters, or restore stale account data.
  Check current roster counts before any intentional future limit change.
- Keep historical release manifests immutable. The November 22 change is a documented configuration override,
  not a rebuilt historical release or a client patch. Carry it into a newly qualified recipe when applicable.
- Keep automated server/Lua evidence separate from manual client acceptance. Character eleven creation,
  scrolling/selection beyond ten and the twentieth-slot boundary remain explicit client checks.

## Preserve the character creation flow repair

Read `client-patches/coa-character-creation/README.md` and its manifest when updating the client,
recovering archives or changing realm selection. Preserve the three reviewed GlueXML changes together.
Keep the native realm-card protocol and roster settings. Use the actual archive and member fingerprints;
review newer source before porting. The player confirmed direct creation entry on December 23.
Keep intermittent native customization crash recurrence and repeated in-client transitions separate
from Lua regression coverage.

## Preserve Gear Advisor

Read `client-addons/CoAGearAdvisor/README.md` and its manifest when updating client addons or CoA
specialization data. Version 1.0.1 covers the retained 21 custom classes and 70 specialization IDs.
Preserve the versioned launcher, per-character settings and the native-primary-stat/ordinal-priority
source provenance. The canonical distribution is [AzerothLabWorks/addons](https://github.com/AzerothLabWorks/addons/releases/tag/gear-advisor-1.0.1).
Review class data and comparison guidance before porting to newer builds, rerun the Lua scoring and
integration checks, and keep rendered-client observations distinct from mock coverage.

## Preserve Phoenix server time

Read `docs/server-time.md` when replacing G1 containers or recovering the realm. Preserve
`TZ=America/Phoenix` in both world and auth services; keep the existing database timezone.
Resolve current IDs from management routing and the runtime's private timezone override,
rather than assuming historical deployment IDs are still active. Verify the actual process
clock, binary identity and normal realm readiness after startup.

## Preserve the wardrobe model repair

The Blood Elf female Scribe wardrobe crash has a player-accepted client asset repair.
Read `client-patches/coa-wardrobe/README.md` and its `manifest.json` when assessing
an upstream update, client update, archive restoration, or client recovery.

- Include the read-only `scripts/wardrobe-repair.py audit` in client qualification.
  Run it before and after any change to client archives; record its result separately
  from source/build/database checks. Discover the actual client and reviewed MPQ tool
  paths rather than assuming a path from an earlier machine or deployment.
- Preserve the two repaired model members and their matching skins. Server-only
  updates must leave client files alone. Keep full 3D set previews.
- A recognized repaired state needs no reinstallation. A known broken state can be
  prepared using the checked recipe; installation requires the client to be closed
  and a verified current archive backup. Unknown newer models or extra archive
  providers require review, not replacement with an old archive or forced hashes.
- If the client or MPQ tool is unavailable, report the audit as unavailable. Do not
  call that a pass or imply that server tests prove client rendering compatibility.
- Keep game assets, archives, crash dumps, account data and private recovery records
  out of commits. This repository contains the recipe, hashes, tests and documentation.

Run `bash tests/run.sh` for repository tooling changes. Its synthetic tests protect
the repair's version, locale, backup and preservation guards; in-game rendering
acceptance is a separate result. Do not rewrite immutable server release recipes
to add an independently versioned client repair.
