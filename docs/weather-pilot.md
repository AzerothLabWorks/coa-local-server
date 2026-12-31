# Weather on G1

On December 30, 2026, G1 expanded its weather pilot from **3 to 15 outdoor zones**. The update uses
the client's existing rain, snow and sandstorm effects. No client download is required.

## Where to look

| Effect | Original zone | Added December 30 |
| --- | --- | --- |
| Rain | Stranglethorn Vale | Elwynn Forest, Duskwood, Wetlands, Dustwallow Marsh, Darkshore, Feralas, Un'Goro Crater, Zangarmarsh |
| Snow | Winterspring | Dun Morogh, Alterac Mountains |
| Sandstorm | Tanaris | Badlands, Silithus |

To sample the new effects, try **Darkshore** for rain, **Dun Morogh** for snow or
**Badlands** for sandstorms. A newly loaded zone starts clear. Elwynn Forest and Dun Morogh have
longer clear spells of 35–55 minutes to give starting characters more fair weather. Entering a zone
that already has players can put you in the middle of a storm.

**Seen in game.** A player confirmed a Tanaris sandstorm on December 4 and later saw a rainstorm
in Stranglethorn Vale before the expansion. A previous visit of roughly 40 minutes passed without heavy
rain there. The expansion kept the original zones' cadence.

**Still to check.** The December 30 native scenarios covered the three original zones plus Elwynn,
Dun Morogh, Badlands and Zangarmarsh. The standalone harness covers all 15 profiles. In the client,
check how the new zones look, listen for changes in sound and watch visibility and frame rate as each
storm builds and fades. Winterspring snow and complete cycles in the original zones also await player
confirmation.

## Intended experience

The 12 added zones use the timing and strength of the original zone for their effect, with the two
longer clear periods mentioned above. Each cycle has a clear period, gradual buildup, a brief peak and
a gradual fade. The server draws durations and peak strength from these ranges.

| Zone | Map / zone | Effect | Clear period | Buildup | Peak | Fade | Peak grade |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Stranglethorn | 0 / 33 | Rain | 20–35 min | 3–5 min | 2–4 min | 4–6 min | 0.74–0.86 |
| Winterspring | 1 / 618 | Snow | 25–40 min | 3–5 min | 2–4 min | 4–6 min | 0.72–0.80 |
| Tanaris | 1 / 440 | Sandstorm | 35–55 min | 3–5 min | 1–3 min | 4–6 min | 0.70–0.76 |

The client shows light precipitation at grade 0.27, medium at 0.40 and heavy at 0.70. The grade changes
gradually. A storm can be building before it becomes visible and will disappear before the fade ends.

An empty zone may start clear again when the server recreates its weather object. The map's weather
tick advances the cycle. The server broadcasts changes at most once every ten seconds. It skips missed
updates after delays and suppresses duplicate packets during steady clear and peak phases.

The pilot changes the timing and intensity of native effects. It adds no lightning, scripted thunder,
audio, fog layers, wind-driven water, particles or client assets. Check interaction with CoAVolFog in game.

## Source and activation boundary

Use the [December 30 snapshot](../snapshots/g1-20261230/README.md) to reproduce the expanded pilot.
The [original three-zone patch](../source-patches/coa-g1-weather-pilot.patch) documents the November 28
implementation. The December source already includes that work. Applying the original patch again would
duplicate it. Historical installer recipes remain unchanged.

The source defaults in `src/server/coa/conf/coa.conf.dist` are:

```ini
CoA.WeatherPilot.Enable = 0
CoA.WeatherPilot.Expansion = 0
```

G1 sets **both flags to 1** and keeps `ActivateWeather = 1` in the world configuration.
With global weather active, choose the scope using the two CoA flags.

| Enable | Expansion | Zones using the pilot |
| --- | --- | --- |
| 0 | Either | None |
| 1 | 0 | Stranglethorn Vale, Winterspring and Tanaris |
| 1 | 1 | All 15 eligible zones listed above |

Use a clean restart after changing either flag. Each weather object caches eligibility when it is created.
To return to the original three zones, set only `CoA.WeatherPilot.Expansion = 0`. To restore native
weather everywhere, set `CoA.WeatherPilot.Enable = 0` and keep global weather enabled.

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

After G1 stopped cleanly and saved characters, the four-database backup, prior binaries, configuration
and management routing were verified locally and on the recovery drive. Detailed recovery records stay private.

Deployment completed at `2026-11-28T16:25:16.999698+00:00`. The first start stopped before database connection
because the copied configuration was owned by root. Matching the existing service UID/GID (`1000:1000`)
and checking its read/write access resolved that issue before the successful retry.
Post-start checks verified the running executable's hash, healthy world/auth/database services with zero
container restarts or OOM events, all 1,500 bots online, and the twenty-character configuration audit.
Protected configuration and environment settings were preserved; human progression digests and all four
migration ledgers were unchanged. Management routing switched to the November 28 runtime. G1 retained
the existing authentication and database services, previous runtime and backups. The test database was
stopped afterward. No database restoration was required.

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
   prepared baseline; check for concurrent maintenance. Reconstruct the current snapshot in isolation.
2. Run the required source/build checks through `tools/verify_all.py` and isolated runtime tests. Verify real
   weather packets on entry/relog, clear/light/medium/heavy/fade, map/zone transitions, explicit overrides,
   global disable, other zones and instance weather. Do not connect test actors to the live realm.
3. For accelerated visual qualification, use an isolated test-only timing setup, never faster live cycles or
   altered live clock settings. Restore and qualify normal timings before deployment.
4. Honor the player's maintenance authorization and recheck real sessions before disruptive work. Back up
   the latest saved progression/configuration/binaries after clean shutdown, and follow
   [G1 updates](g1-updates.md). This pilot requires no client update or database migration. Never restore old
   character data to test or revert weather.
5. Inspect each enabled zone outside and inside buildings/caves, near water, during combat and at zone borders.
   Check native sound, fog transitions, readable visibility, frame rate and client memory through repeated
   storms. A packet/harness pass cannot establish these visual results.

## Preservation through later updates

Keep `WeatherPilot.h`, the Weather and Map integration, both default-off settings, the
`g1_weather_pilot` harness and the seven native weather scenarios together. Recheck eligibility,
explicit overrides, packet timing and the weather state used by World chat after upstream changes.
Retest with the expansion disabled and confirm that only the original zones use the pilot. Preserve
G1's two opt-ins and [Phoenix game clock](server-time.md) when carrying the configuration forward.
Weather alone requires no database migration. The December 30 gathering data has its own migration.
