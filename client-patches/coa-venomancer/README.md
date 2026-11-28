# Venomancer incarnation eligibility preservation

The November 25, 2026 G1 update paired its server changes with a narrowly scoped
`AppearanceCategories.dbc` compatibility overlay. Seven existing incarnation categories retain their
Druid eligibility and also admit the Venomancer class. Five categories gain the corresponding alternate
form identity. Existing appearance records, strings, numeric IDs and the rest of the catalogue stay intact.
Display labels retain their Druid names; this recipe does not supply a Lua naming overlay.

This directory preserves the [reviewed transformation manifest](manifest.json) and a standard-library
[preparation tool](prepare.py). It contains no game assets, MPQs, client executables or private deployment
records. Python 3.9 or newer is required. The source contract is
`docs/coa/client-venomancer-incarnation-names.md` in the preserved CoA source.

## Prepare the exact reviewed payload

First obtain a private copy of the original `DBFilesClient/AppearanceCategories.dbc` from your own
compatible installation. The known original fingerprint is
`f2252b0fcdf33d196a2e8b2b906f8a964af2f84e2b9011baea6dbb906defa80c`.
Unknown or already patched inputs are refused; do not change the manifest to bypass that guard.
An unknown newer client may already contain an upstream fix and needs its own review.

Choose a new artifact directory whose parent already exists, outside the repository and outside the
input directory. From the repository root, for example:

```text
python client-patches/coa-venomancer/prepare.py --input /private/input/AppearanceCategories.dbc --output /private/artifacts/venomancer-001
```

Native Windows Python works with Windows paths as well. The tool verifies the exact source fingerprint,
DBC header, record length, category uniqueness and expected row fields before creating output. It changes
only the twelve reviewed bytes, checks the exact resulting fingerprint, reads the staged payload back,
and confirms the source is unchanged. It writes the payload, manifest snapshot and `prepared.json` receipt
using exclusive creation. Existing outputs, symlinks/junctions and in-place destinations are rejected.
An error exits with code `2`; a partial artifact directory without a successful receipt is not qualified.
No existing artifact is automatically deleted or replaced.

The prepared DBC fingerprint must be
`158b18acde4db2af3b09ca1def43581205ed149c9c68f4b61e1ea988065aea3f`.
Keep generated files private and outside version control.

## Deployment boundary

Preparation does **not** build or install an MPQ, modify a running client/server, or establish that a
different installation has compatible assets. The deployed reference used an additive `Data/patch-ZZ.MPQ`
and the same DBC as a server data overlay. Its historical archive hash is recorded in the manifest;
different packaging can produce a different archive hash, so payload verification remains essential.

A future installation requires a separately reviewed maintenance procedure:

- Discover all archive providers of this member and its effective server data paths. Review unknown
  providers, collisions and existing target archives before changing anything.
- Qualify the matching server overlay with the three Venomancer scenarios listed in the manifest,
  including Druid and nonmatching-class controls. Preserve the original server DBC as a baseline.
- With the client and launcher closed, verify fresh backups of current affected files. Add the reviewed
  archive without overwriting another archive or replacing the complete appearance catalogue.
- Verify archive member readback and numeric locale/platform/reserved identity `0/0/0`, along with
  unchanged original archive hashes and identities. Coordinate server-overlay deployment and rollback.
- Check incarnation eligibility, selection and rendered forms in the client. Keep that result separate
  from automated server qualification and byte checks.

The original deployment verified the additive archive and preserved all 77 pre-existing archives.
That count describes the reference installation, not a requirement for other installations. Native
qualification and file checks passed; rendered Venomancer form acceptance was not recorded. Do not
remove a deployed overlay solely because a future update's server tests pass, or reinstall it over
unknown newer client data.

## Recipe tests

```text
python tests/test_venomancer_recipe.py
```

Synthetic fixtures test the transformation, preservation boundaries, malformed data, unsupported hashes,
no-overwrite paths and output/input drift detection. They contain no game data. The reusable transformer
was also checked against a private original DBC and reproduced the exact deployed payload hash; this is
payload evidence, not a new client installation or rendered gameplay test.
