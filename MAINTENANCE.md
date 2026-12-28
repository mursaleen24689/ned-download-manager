# Release engineering

The release channel is defined in [channel.json](channel.json). It tracks the numeric source repository, the last stable source version, the exact commit and a separate NED version. The job checks every six hours. The schedule is approximate.

## What happens on a release

1. The monitor compares the latest stable tag with the stored version, resolves the commit and refuses a downgrade or a changed tag. A repeated check of an already published version exits without creating a duplicate.
2. The importer rebuilds managed files from that commit in a clean checkout. It normalizes product identifiers, reuses the public activation verifier and extension identity, and reapplies NED hooks. It accepts whitespace changes in known integration points. It keeps the existing Windows profile directory so updates retain user data.
3. A read-only Windows job recovers the runtime and dependencies from the SHA-256 pinned 0.3.0 Windows package. Keep that release available. The build uses the checked-in tool lockfile and recompiles the native launcher.
4. The hosted runner runs the regression and engine suites, stages a locked-file failure, upgrades an older installation and checks the installed payload, executable launch, update metadata and extension. The private issuer is never needed.
5. A separate job with write access regenerates the source from the pinned revision, verifies the artifact checksums and publishes the installer, extension, checksums and update manifest. The last published version remains available until the draft is ready.

## Running checks

In **Actions → NED automatic releases → Run workflow**, choose **main**. A manual run without a newer version exercises the build without publishing a duplicate. A new compatible version increments the NED patch number.

For local development, use Windows x64, Git, PowerShell 7, Node.js 24, Python 3.12, 7-Zip and NSIS 3. Use a fresh checkout. Run the following in PowerShell.

```powershell
$state = Get-Content channel.json -Raw | ConvertFrom-Json
python channel.py import $state.commit $state.base $state.version
```

Use the runtime preparation steps in [ci.ps1](ci.ps1) through the Node tests, then run **./build.ps1**. The remaining installation checks in ci.ps1 are reserved for a disposable hosted runner. The profile configuration is generated locally and excluded from Git. The build targets Windows x64. New platform releases, external store submissions and code signing are separate work.

## Failure handling

Open the failed workflow step to identify the incompatible file or test. The importer retries transient network failures and adapts known variations. Dependency changes, removed managed files, unfamiliar hooks, license changes and test failures stop publication. Update the integration rules and rerun the workflow. A job rerun can resume a draft upload without overwriting an existing public release.

The installer stages files before switching versions. If an application file is locked, it attempts to restore the earlier files. Exit the application from the tray and run setup again. The rollback test covers a locked executable, not a power loss. Keep the prior installer and back up user data before manual recovery.

