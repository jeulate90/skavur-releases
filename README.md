# Skavur

Engineering with AI. Human vision. Artificial intelligence. Proven results.

AI proposes. You approve. Skavur proves it.

This repository contains only Skavur release binaries and installers.
The source code is proprietary and is not published here. See `LICENSE`.

## Install

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```

Linux / macOS:

```sh
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```

The installer downloads the latest release binary, verifies its SHA-256
against `SHA256SUMS` before replacing anything, checks the candidate
version, keeps a rollback copy, and only then installs.

## Verify a download manually

Download `SHA256SUMS` from the release alongside your platform binary
and compare its SHA-256 hash with the value listed for that file.
