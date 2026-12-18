# Escort jogging and tree gathering alerts

November 28, 2026: deployed and healthy on G1 after the player exited. The server and
CoAGatheringAlerts 1.1.0 addon are installed. Client/gameplay acceptance remains separate from automated checks.

Subsequent player feedback confirmed an escort quest's NPC jogged as intended. This accepts the observed
escort behavior; tree-alert rendering, sound and harvesting eligibility remain separate gameplay follow-ups.

## Escort travel

`CoA.EscortJog.Enable = 1` selects the NPC's normal run gait during eligible outdoor escort travel.
The source default is `0`. This does not multiply creature speed rates: different creatures retain their
authored run speeds. For example, Torek and Gilthares run at approximately eight yards per second.

Both scripted escort AI and SmartAI paths are covered. The escort must be player-bound, outside a dungeon
or raid, not flight-capable, not a vehicle, and not using the excluded return/repeat behavior. Quest pauses,
waypoints, dialogue, combat handling and completion logic remain unchanged. Movement uses the path's
forced run gait, so combat speeds and other creatures' walking are not globally changed.
Timed SmartAI scripts use their remembered player for jogging eligibility when the immediate callback has
no invoker. The original callback and NPC-flag handling remain unchanged.

Dungeon scenes and their existing walk/run controls retain their previous behavior. This is not a blanket
speed change for every NPC movement implementation or a guarantee for every custom escort script.

## Tree alerts

The updated CoAGatheringAlerts addon adds trees to the existing private minimap pulse/sound system.
Turn on **Find Trees** in the native tracking menu. A tree qualifies only when the character has:

- Woodcutting skill 732 at the object's required effective skill, including active bonuses.
- A learned Woodcutting gathering ability.
- A compatible axe carried in equipment or bags.

Woodworking skill 757 alone and a banked axe do not qualify. Requirements are read from each object's
native lock data, not guessed from names. Existing active-node, visibility, phase, distance and nearest-node
limits apply. Harvestability filtering runs before the nearest-node limit. This does not guarantee bag space,
physical reachability or exclusive access when another player is gathering the node.

The server and addon use protocol version 2 for trees. Version 1 still returns herbs/minerals only, including
correct snapshot counts, so older addons remain compatible. The new addon tries version 2 first and can
fall back to version 1 on an older server. Login or `/gatherping on` retries negotiation. Once a complete
version 2 response has been received, later dropped responses do not permanently downgrade that session.
Existing saved preferences, pulse styling, repeat suppression and sound cooldown remain unchanged.

## Source recipe and update preservation

The [December 17 cumulative snapshot](../snapshots/g1-20261217/README.md) now provides the complete source
and [current companion addon](../snapshots/g1-20261217/companion-gathering/addon/CoAGatheringAlerts) from public upstream pins. The
incremental patch below records the feature's original integration; do not apply it over the cumulative snapshot.

The [patch](../source-patches/coa-g1-travel-gathering.patch) and
[hash record](../source-patches/coa-g1-travel-gathering.json) apply to local source baseline
`15acbfe2a2f21e48055373c3ce195b75fd51596b`, based on upstream
`6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa`. The module baseline is the byte-verified
`releases/g1-20261118/mod-local-profession-tools` overlay. Apply the patch after that overlay is present.
This is a separate post-release recipe; immutable installer manifests and their historical files are unchanged.
It is not an upstream refresh and does not add database migrations.
This is a delta requiring the retained customized baseline checkout, not a standalone rebuild recipe:
the upstream revision plus the November 18 module overlay alone cannot reconstruct that local baseline.

The patch contains the core movement/configuration changes, updated gathering module/addon, parser/Lua
tests and native gameplay scenarios. Its package check reconstructs the touched baseline files in a temporary
directory, applies the patch and compares all resulting files with the candidate source. Do not apply it
blindly over a different upstream revision or a newer module; review overlaps first.

Future updates must preserve both the opted-in escort setting and its implementation. Carry the updated
server module and addon together when tree alerts are wanted. Review changes to escort path starts/resumes,
SmartAI invokers, lock/skill definitions, visibility filtering and addon protocol handling. Keep the existing
weather pilot, 1,500 bots, twenty-character settings, profession gains/cast cap, ground-target casting,
Worldforged tracking and all other current local customizations.

## Qualification

The qualified source revision is `2b3fd610810a3e87eff32ee76ebcfec7935186ef`. The rebuilt worldserver SHA-256 is
`779ea925f0d7b938507b4cac3c676201a0d6e3343d809692b55b1576920635e5`.
Final verification through `tools/verify_all.py` passed nine selected source suites, the build, both focused
standalone harnesses (including 78 Lua checks), and ten native scenarios with **211 gameplay assertions**.
The enabled-feature run passed eight scenarios / 178 assertions; the setting-off controls passed two / 33.
Neither native run needed an automatic isolated rerun. The unit stage was not selected.

The initial native run exposed the timed SmartAI invoker issue and two fixture defects: Wizzlecrank's missing
prerequisite quest and a missing axe obscured by an all-items counter. These were corrected before the final
passing runs. An intervening incremental build also caught an invoker object-type mismatch; that was corrected
before the qualified build. The optional `wisdomball-q10-khadgar-runs` control could not enter custom map 4418
because its terrain is unavailable in this environment. It remains **unavailable, not passed**. This feature
does not require that custom map; the available dungeon and outdoor movement controls passed.

Private reports are under `/home/ryan/coa-g1-travel-gathering-20261128-work/verify-build-003/report.json`,
`native-enabled-002/results/report.json` and `native-disabled-001/results/report.json` within the same work
directory. The isolated database was stopped after qualification. The deployed runtime is
`/home/ryan/coa-g1-travel-gathering-20261128-runtime`.

The local repository's fast checks passed; two optional external WeakAuras integration fixtures were absent
and skipped. The wardrobe audit recognizes the existing repaired state. Active and candidate character-slot
audits pass. Candidate configuration retains 1,500 bots, four-point crafting/gathering gains, the 2,000ms
profession cast cap, twenty active character slots, ground-target casting and the weather pilot. No client
file or live realm state was changed by qualification. These November 28 automated checks did not establish
native client rendering/sound or player acceptance. The later escort observation is recorded separately above.

Deployment completed at `2026-11-28T21:41:29.012012+00:00`. G1 stopped cleanly after the real-player check,
and final character saves were verified before the fresh four-database backup. The previous binaries,
configuration, routing and gathering-addon directory are retained with recovery copies at:

- `/home/ryan/coa-g1-travel-gathering-20261128-work/predeploy-backup`
- `E:\CoA-Recovery\g1-travel-gathering-20261128`

Backup integrity, external-copy hashes and progression digests passed. Only the three qualified addon files
were installed, with before/after checksums and an installation receipt; saved variables and archives were
not replaced. No database migration or restoration was performed.

Post-start verification passed for the actual executable, database identity/connectivity, unchanged migration
ledgers and human progression digests, active marker/management routing, protected configuration, installed
addon hashes and all 1,500 bots online. World, authentication and database services have zero container restarts
and no OOM events. The character-slot audit passed again after startup. The previous world runtime remains
stopped and available; authentication and database containers were retained.

Focused standalone harnesses are `g1_gathering_server` and `g1_gathering_addon`. They cover request validation,
version separation, complete snapshots, native tracking choices, tree-only alerts, old-server fallback and
recovery after a dropped version 2 response.

Native qualification uses disposable database copies with automatic migrations and bot autologin disabled:

- Enable the candidate setting for `g1-escort-jog-gilthares`, `g1-escort-jog-torek` and
  `g1-escort-jog-wizzlecrank`: normal run gait, followers, combat recovery and authored waypoint pause.
- Keep the setting disabled for `escort-return-chained-pulls-11474` and `torek-raiders-walking-5431`
  to verify existing walking behavior using the same candidate binary.
- Retain `wailing-caverns-disciple-fast-escort-11468` as an existing explicit-movement control.
  Repeat `wisdomball-q10-khadgar-runs` when its custom terrain is available; its current unavailable result
  must not be counted as successful coverage.
- Run `g1-gathering-tree-filter`, `g1-gathering-live-nodes`, `g1-gathering-skill-filter` and
  `gathering-tracking-stacks-8915` for tree ability/skill/tool/tracking boundaries, skill bonuses, actual
  native gathering and unchanged herb/mineral behavior.

Run applicable stages through the source checkout's `tools/verify_all.py`. Keep failures, unavailable stages,
skips, test-fixture corrections and successful reruns explicit. Native packets and movement assertions do not
prove minimap rendering, sound, every escort's completion or arbitrary future client versions.

## Deployment and recovery boundary

Wait for the player to exit before deployment. Re-resolve G1 through its management routing and active
marker, check for other maintenance and real player sessions, and follow [the update procedure](g1-updates.md).
Back up final saved progression, configuration, deployed binaries and routing after a clean shutdown.
Deploy a separate qualified runtime with `CoA.EscortJog.Enable = 1`; preserve all other settings.

With the game closed, back up the existing `Interface/AddOns/CoAGatheringAlerts` directory and install only
the three updated addon files from the patched module's `client/CoAGatheringAlerts` directory. Do not replace
the WTF directory, saved variables, client catalogue or MPQ archives. Verify installed file hashes. Preserve
the accepted wardrobe repair and fog/water setup; this feature requires no client archive patch.

After startup, verify the actual binary, database connectivity, protected settings and management routing.
For gameplay acceptance, try an outdoor escort including a pause and combat, then enable Find Trees near
eligible and above-skill trees. Test with the axe carried and absent, and with herb/mineral tracking also on.

Disabling the escort flag and restarting cleanly restores its prior behavior. The older addon can still use
version 1 on the new server. Keep the old binary and fresh backup for recovery, but never restore an old
character database over subsequent progression merely to revert this feature. No database migration is needed.
