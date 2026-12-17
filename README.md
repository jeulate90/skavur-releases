# 🐦‍⬛ Skavur

<p align="center"><img src="assets/skavur-raven-logo.jpg" width="520" alt="Skavur raven logo. Engineering with AI."></p>

Engineering with AI. Human vision. Artificial intelligence. Proven results.

Build like a team. Operate as one.

AI proposes. You approve. Skavur proves it.

This repository contains Skavur release binaries, installers, setup
guide, first-audit example and AI rules. The source code is
proprietary and is not published here. See `LICENSE`.

## 🚀 Install

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```

Linux / macOS:

```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```

The installer downloads the latest release binary, verifies its SHA-256
against `SHA256SUMS` before replacing anything, checks the candidate
version, keeps a rollback copy, and only then installs.

## 🛠️ Connect your server

Follow [`INSTALL.md`](INSTALL.md): Tailnet setup, server install,
approval key, pairing and doctor check.

## 🤖 Give the rules to your AI

Give [`SKAVUR_AI_RULES.md`](SKAVUR_AI_RULES.md) to any AI at the start
of a chat, then say what you want to build. The AI writes one bounded
script at a time; you approve it by running one Skavur command.

## 🧾 First audit

Download [`first-audit.sh`](first-audit.sh) to Downloads, then:

```powershell
cd $HOME\Downloads
skavur doctor
skavur audit first-audit.sh
```

Success means `RESULT OK (receipt verified)` and saved evidence.

## 🔐 Verify a download manually

Download `SHA256SUMS` from the release alongside your platform binary
and compare its SHA-256 hash with the value listed for that file.
