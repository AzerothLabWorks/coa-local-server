# G1 server time

The reference G1 realm uses `TZ=America/Phoenix` in both game-service containers:
`worldserver` and `authserver`. Phoenix stays on MST (UTC-07:00) year-round, without
daylight saving time. The standard server day/night check treats 06:00 through 17:59
as daytime and 18:00 through 05:59 as nighttime. Weather, zone lighting and individual
spell scripts may have additional behavior; a dark scene alone does not identify the clock.

The December 18, 2026 correction is an environment/configuration override of the existing
qualified build. It does not rebuild source, change the client, migrate schemas or reset
character data. Historical deployment manifests remain immutable. Resolve the current runtime
through `~/bin/server` and the active marker, then inspect its management profile and private
`timezone-override.json` for the current container identities. A historical deployment record
can still name the retained containers used before the timezone correction.

The player confirmed daylight in Revantusk Village after logging in on December 18.

## Preserve during updates and recovery

- Carry `TZ=America/Phoenix` into newly created G1 world and auth containers. A normal Docker
  start/restart retains the environment; a replacement container must specify it again.
- Keep the existing qualified image, command, user, mounts, ports, security options and other
  environment settings when applying a timezone-only correction. `RealmZone` controls realm
  region and is not a timezone setting.
- Leave the database on its existing UTC/system-time configuration. Epoch timestamps,
  elapsed timers and cooldowns are not shifted. Existing saved reset timestamps remain
  intact; subsequently calculated local calendar schedules use Phoenix time. Never reset
  progression or rewrite reset timestamps merely to adjust the clock.
- Verify the actual game process has `TZ=America/Phoenix`, and that each game container's
  `date` reports `MST -0700` and matches Phoenix time. Check the active executable hashes,
  current management profile, service health, 1,500 bots and twenty-character settings.
  The next client login receives the corrected game clock; client rendering acceptance is
  separate from server clock verification.
- Before a disruptive restart, check for real player sessions, shut down cleanly and verify
  a fresh backup containing final character saves. Retain the previous runtime and account
  for current data and schema compatibility during recovery. Keep an independent WSL command
  alive during the transition and attach G1's lifetime watcher to the replacement world.

This is an opted-in G1 setting. It does not alter frozen installer recipes or authorize
applying Phoenix time to other realms.
