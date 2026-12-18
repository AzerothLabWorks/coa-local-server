# Three-zone weather pilot

Status on November 28, 2026: deployed and healthy on G1 after source, build, standalone and isolated
native-server qualification. Rendered weather, sound and performance were not established by those tests.
G1 has opted in; the source remains default-off, and historical release recipes are unchanged.

Player follow-up on December 4: a sandstorm occurred while playing in Tanaris, and the player confirmed
its immersive appearance. This accepts the observed Tanaris visuals only; no audio or performance
measurements, complete cycle inspection or other-zone acceptance were reported. Stranglethorn rain and
Winterspring snow have not yet been observed. The earlier report of roughly forty minutes in Stranglethorn
without a heavy storm remains open; the subsequent December refreshes retained the pilot and did not diagnose or change its cadence.

## Intended experience

Use the client's existing rain, snow and sandstorm effects in three outdoor zones. Each cycle has a clear
period, gradual buildup, a brief peak and a gradual fade. Duration and peak strength vary within these
deliberately chosen pilot ranges; these are local design choices, not upstream or Blizzard weather values.

| Zone | Map / zone | Effect | Clear period | Buildup | Peak | Fade | Peak grade |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Stranglethorn | 0 / 33 | Rain | 20–35 min | 3–5 min | 2–4 min | 4–6 min | 0.74–0.86 |
| Winterspring | 1 / 618 | Snow | 25–40 min | 3–5 min | 2–4 min | 4–6 min | 0.72–0.80 |
| Tanaris | 1 / 440 | Sandstorm | 35–55 min | 3–5 min | 1–3 min | 4–6 min | 0.70–0.76 |

The native client states become visible at grade 0.27, medium at 0.40 and heavy at 0.70. The grade follows a
smooth curve; native state boundaries still apply. Consequently the visible storm is shorter than the sum
of buildup, peak and fade, and the strongest appearance is not held throughout those phases.

Weather starts clear when its zone weather object is created. Occupied zones retain their cycle; an unloaded
or empty zone may start clear again when recreated. Cycles advance through the existing map weather tick,
not wall-clock catch-up. Delayed updates do not emit a burst of missed packets. Changed values are sent at
most once per ten seconds; steady clear and peak phases do not repeatedly broadcast identical values.

This version does not add lightning, thunder scripting, new audio, extra fog layers, wind-driven water,
new particles or client assets. Beyond the observed Tanaris appearance, other-zone rendering, native sound,
performance and interaction with CoAVolFog still require focused in-game checks. It is a weather-cycle
pilot, not a reproduction of the Forever renderer.

## Source and activation boundary

For complete source recovery, use the [December 17 cumulative snapshot](../snapshots/g1-20261217/README.md).
It preserves this pilot and subsequent local work through the upstream refresh, reconstructible from public pins. The
incremental patch below remains a historical feature delta and must not be applied again over that snapshot.

The [source patch](../source-patches/coa-g1-weather-pilot.patch) includes the implementation and isolated tests.
It was prepared against the locally customized source at
`363451fb056a6c65b2d4ba8b1684b8eeab3a73f7`, based on upstream
`6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa`. It is not added to any frozen installer manifest.
Do not assume it applies to the older public November 18 recipe without review.

The setting in `src/server/coa/conf/coa.conf.dist` is:

```ini
CoA.WeatherPilot.Enable = 0
```

The deployed G1 runtime opts in with `1` in its own CoA configuration, with `ActivateWeather = 1`.
Use a clean restart to change the setting: eligibility is cached when each weather object is created, so a
configuration reload is not a reliable global enable/disable operation. Keep all other world and module settings.

Eligibility requires the exact map/zone pair, a non-instance map, active global weather, and an unscripted
`game_weather` row. Existing rows are used unchanged; there is no SQL migration, schema change or new row.
Other zones and disabled configurations retain the native generator and its configured update interval.

Explicit `Weather::SetWeather` calls and `Map::SetZoneWeather` calls disable the pilot for that weather
object and return it to native handling. Existing non-clear map overrides also prevent activation at
weather-object creation. This prevents the faster pilot cycle from competing with event/GM overrides;
it does not redesign the core's existing native override semantics. The pilot resumes only after that
object is recreated, normally through zone cleanup or a restart.

## Build and native qualification — November 28

The source was integrated on the existing customized baseline without an upstream refresh or SQL migration.
The compiled source revision is `9a0a34084e6bbb69683581f5c75f9e160ad529df`, with worldserver SHA-256
`d8ba6fb2785f18a56071fd46dfbecaca11a2dfe1a3a4283490e438bd0cee15a7`.
The subsequent revision `15acbfe2a2f21e48055373c3ce195b75fd51596b` strengthens only the JSON gameplay scenarios;
it is the qualification fixture revision, not the binary's compiled revision. The upstream base remains
`6d8ceba6b026d148fdfa7f6c5fb9b8068fc73daa`.

`tools/verify_all.py` reported passing results for:

- 59 source checks, the rebuilt server and all 414 standalone C++ assertions.
- Three isolated native gameplay scenarios, one per pilot zone: 51 assertions across 99 completed steps,
  with zero failures, skips or reruns in that selected gameplay invocation.

The native scenarios exercise the actual server Weather implementation and observed weather packets,
including clear/light/medium/heavy/fade states, entry, fresh packets after relog, ordinary map-scheduler
advancement, packet pacing, bounded grades and explicit weather overrides. Accelerated steps operate only
inside the isolated test fixture; the deployed configuration retains the normal timing ranges above.
The native tests used disposable databases and no connection to the playable realm.

The unit stage was not run. Source/build and gameplay were separate verification invocations, not a claim
that every available stage passed in one full-suite run. The standalone harness supplies the broader
eligibility, disable and cleanup coverage described below; server packets do not establish client rendering.
The local repository's `bash tests/run.sh` checks also passed. Two optional external WeakAuras
`Prototypes.lua` integration checks were skipped because their external fixture file was not supplied;
those skips do not establish compatibility with an untested addon version.

Private evidence is retained under `/home/ryan/coa-g1-weather-20261128-work/verify-build-001/report.json` and
`/home/ryan/coa-g1-weather-20261128-work/native-weather-001/results/report.json`. The deployed runtime is
`/home/ryan/coa-g1-weather-20261128-runtime`.

After G1 stopped cleanly and saved characters, a fresh four-database backup and the prior binaries,
configuration and management routing were verified locally and on the recovery drive:

- `/home/ryan/coa-g1-weather-20261128-work/predeploy-backup`
- `E:\CoA-Recovery\g1-weather-20261128`

Deployment completed at `2026-11-28T16:25:16.999698+00:00`. The first start stopped before database connection
because the copied configuration was owned by root. Matching the existing service UID/GID (`1000:1000`)
and checking its read/write access resolved that issue before the successful retry.
Post-start checks verified the running executable's hash, healthy world/auth/database services with zero
container restarts or OOM events, all 1,500 bots online, and the twenty-character configuration audit.
Protected configuration and environment settings were preserved; human progression digests and all four
migration ledgers were unchanged. Management routing now resolves the new runtime; authentication and
database services remain the existing services. The isolated qualification database was stopped afterward.
The previous runtime and fresh backups remain available; no database restoration was performed.

No client file was changed. The read-only wardrobe repair audit passed, and the accepted fog/water settings
were preserved. These November 28 checks did not establish rendered weather, native audio, visibility,
frame rate or memory behavior. Later player observations are recorded separately above.

## Earlier development verification — November 27

The November 27 development run reported `VERIFY ALL: PASSED` for the selected source and harness stages:
two source checks and 414 isolated C++ checks passed with zero failures. C++ style and the local repository's
`bash tests/run.sh` checks also passed. Independent code review found no blocking implementation issue.
The build, unit and gameplay stages were not selected; these results do not qualify a server deployment.
The source checkout retains the run under `.cache/verify-all/weather-pilot-dev-final/report.json`.

Run from the patched source checkout:

```bash
python3 -B tools/verify_all.py --stages source,harness --base 363451fb056a6c65b2d4ba8b1684b8eeab3a73f7 --harness g1_weather_pilot
```

The harness compiles the actual cycle helper and production Weather methods, native weather types/timer,
and selected Map weather methods against small test interfaces. It exercises all three precipitation types,
minimum/maximum cycles, bounded ramps, native state thresholds, clear recovery, packet pacing, current-weather
delivery on entry, excluded maps/instances/scripted zones, global disable, explicit overrides and empty-zone cleanup.
It does not start a server or access a database. Test-interface success is not full-server compilation or
network/rendering qualification.

These earlier checks established development readiness only. The November 28 build and isolated native
qualification above provide additional evidence; client visual acceptance remains separate.

## Repeating qualification and deployment

1. Re-resolve the active G1 marker and deployed binary. Compare the latest source/customizations with the
   prepared baseline; check for concurrent maintenance. Integrate the patch into an isolated candidate.
2. Run the required source/build checks through `tools/verify_all.py` and isolated runtime tests. Verify real
   weather packets on entry/relog, clear/light/medium/heavy/fade, map/zone transitions, explicit overrides,
   global disable, other zones and instance weather. Do not connect test actors to the live realm.
3. For accelerated visual qualification, use an isolated test-only timing setup, never faster live cycles or
   altered live clock settings. Restore and qualify normal timings before deployment.
4. Honor the player's maintenance authorization and recheck real sessions before disruptive work. Back up
   the latest saved progression/configuration/binaries after clean shutdown, and follow
   [G1 updates](g1-updates.md). This pilot requires no client update or database migration. Never restore old
   character data to test or revert weather.
5. Inspect all three zones outside and inside buildings/caves, near water, during combat and at zone borders.
   Check native sound, fog transitions, readable visibility, frame rate and client memory through repeated
   storms. A packet/harness pass cannot establish these visual results.

If appearance or performance is poor, set the pilot flag to `0` and restart cleanly; retain the normal native
weather settings and current progression. No database restoration or graphics-patch replacement is required.

## Preservation through later updates

Keep the helper, core/map integration, default-off configuration, regression harness and native scenarios together. Reconcile
future changes to Weather/Map methods, script hooks, packet formats and native grade thresholds rather than
blindly reapplying a stale patch. Rerun the focused harness, native scenarios and full build after integration.
Preserve G1's opted-in `CoA.WeatherPilot.Enable = 1` setting and the [Phoenix game clock](server-time.md) through future updates; a fresh installation
still defaults to `0`. Do not silently enable the pilot for other installations merely because its patch is present.
Keep the accepted fog/water and wardrobe repairs, 1,500 bots, twenty-character selection, profession settings,
ground-target casting and other current local improvements. No changes to these are part of this pilot.
