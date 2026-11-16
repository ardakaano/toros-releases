# Security policy

## Supported versions

Only the newest release receives fixes. `install.sh` always installs the newest release; the in-app
update notice points at it too. There are no long-term-support branches.

## Reporting a vulnerability

Please do not open a public issue for a security problem. Email **akaan.ozcan@gmail.com** with:

- the Toros version (Settings → About),
- your macOS version and chip,
- what you did, what happened, and what you expected,
- a proof of concept if you have one, and whether you are willing to be credited.

You will get an answer within a few days. If the report holds up, a fix ships in the next release and the
notes credit you unless you prefer otherwise.

## What is in scope

- The app itself: terminal handling, the shell-command construction used for drag and drop, the update
  check, file and process handling.
- `install.sh`: the download, checksum and signature verification path.
- The signed and notarized DMG: signature, stapling, and the contents of the app bundle.

## What is not in scope

- Vulnerabilities in macOS, Ghostty's engine, SwiftTerm, Termini or other bundled open-source components.
  Report those upstream; we ship the fixes once they are released.
- Anything that requires an attacker to already have your user account, your admin password, or physical
  access to an unlocked Mac.
- Social engineering, and reports produced only by an automated scanner without a demonstrated impact.

## What Toros does on the network

By default Toros makes no connections of its own. With the update check on (the default in 0.1.4 and
later) it asks `api.github.com` once a day for the latest release of this repository, sending the app name
and version and nothing else. There is no telemetry, no account, no analytics and no crash reporting.
`install.sh` talks only to `api.github.com` and `github.com`.
