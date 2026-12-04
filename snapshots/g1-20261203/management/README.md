# Retained G1 management and WSL lifetime protection

This directory preserves the customized management wrapper and lifetime helper used with the December 3
G1 deployment. Publishing these files does not install them, start WSL, change the running realm or alter
Windows power settings. The historical installer remains unchanged.

## Preserved behavior

- `server` routes named targets and the active marker to the actual runtime. It retains status, logs,
  diagnostics and start/stop commands. A retained profile identifies three existing Docker containers by
  full ID and name; the wrapper refuses to recreate them or use Compose for that profile.
- Startup waits for a healthy database and, for the named `coa-g1` target, the login listener before
  requesting world startup. Shutdown stops the world first and requires exit zero before stopping the
  login service and database. These controls do not replace checking for real players before maintenance.
- The WSL helper maintains a hidden, explicit Windows-launched WSL command for one world-container
  lifetime. It identifies the container and its start timestamp, checks the watcher's process start ticks,
  and uses an exclusive lease lock. It exits when that world stops or changes lifetime. It does not restart
  the world, enable automatic container restarts or keep an old lease alive after a later server start.
- Only retained G1 world names and executable paths are accepted, and the container restart policy must
  remain `no`. A failure to attach protection is reported explicitly; the wrapper asks the operator to
  keep the WSL session open for review.

The deployed wrapper and helper hashes are in [provenance.json](provenance.json). The wrapper differs only
in anonymized usage examples. The keeper template replaces four installation-specific literals with tokens;
its deployed control flow is preserved. Private routing configuration, active markers, container IDs,
lease records and credentials are deliberately absent.

## Prepare for a recovered installation

Inspect the current owner's home, numeric UID and WSL distribution first. The template retains the reviewed
`/home/OWNER/bin/coa-g1-wsl-keepalive` installation location and `/home/OWNER/coa-g1-…-runtime/bin/worldserver`
layout. Other layouts, distributions with spaces, root ownership or different container restart policies
need a separately reviewed adaptation; do not loosen those checks just to make the script run.

The following is an **offline preparation example** using synthetic values:

```bash
python3 -B prepare-keeper.py --owner gameowner --uid 1000 --distro Ubuntu \
  --output /tmp/coa-g1-wsl-keepalive.prepared
```

The output must not already exist. This command only writes a new, executable source file; it does not
install it or contact Docker, WSL or PowerShell. Review it before any installation. Back up the current
management files, retain their ownership/modes, and build a current retained profile from the actual
container identities. Do not substitute a stale profile from an older runtime.

The wrapper reads its owner-private `~/.config/server-management/config` and `~/.wow-server-active`.
The latter is shell syntax and must never be supplied by an untrusted source. Named `server=NAME|PATH`
and `allowed_dir=PATH` entries must refer to the reviewed current runtime, not an old example. Install and
qualify management changes during an authorized maintenance window; do not run `start`, `stop`, `restart`
or `switch` as publication tests.

The deployed bound helper passed startup verification and a 197-second Windows-only idle observation
without changing server process epochs. The publication checks exercise template binding, helper logic
with mocks and wrapper help/syntax; they do not prove runtime behavior on a different machine. After a
recovery, qualify readiness, one watcher per lifetime, stop/restart behavior and idle service health again.

## Deployment-tool lessons retained separately

One-off cutover scripts depended on private plans, credentials, exact baseline records and paths, so those
scripts are not public installation tooling. Their qualified rules are preserved here for later review:

1. MySQL option-file handling must decode only the format it actually supports. This deployment's adapter
   accepted ASCII alphanumeric values with either no quotes or one matching quote pair, rejected everything
   else, and wrote a new exclusive owner-private normalized file. It did not alter the original credentials.
2. Docker reported `HostConfig.OomKillDisable` changing from JSON `false` before start to `null` afterward.
   A separate isolated container reproduced that exact transition. The reviewed comparison allowed only
   that transition and required every other configuration field to match; it did not accept arbitrary drift.
3. Offline migration checks required exact preservation of every existing Worldforged claim. After bots
   resumed, the runtime check additionally permitted new claims only for pinned existing bot identities
   during the unchanged world-process lifetime, using a consistent database snapshot. All original rows
   and human data still had to match. This allowance must never be used to weaken the offline migration gate.

These are scoped deployment findings, not automatic migration exceptions or a general repair for the
previous world's shutdown assertion. That underlying assertion remains an open follow-up.
