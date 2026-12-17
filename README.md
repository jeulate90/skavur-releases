# 🐦‍⬛ Skavur

<p align="center"><img src="assets/skavur-raven-logo.jpg" width="520" alt="Skavur raven logo. Engineering with AI."></p>

**Human vision. Artificial intelligence. Proven results.**

Skavur is a tool for building real software with AI, on your own server. It is made for people with ideas and small budgets, and you do not need to be a programmer.

You keep the idea and the decisions. Any AI chat writes the scripts. Skavur runs the ones you approve and shows you proof of what happened.

> **Status: invited beta, v1.7.1 is out.** Use a spare server or virtual machine first, not one you cannot afford to lose. Unassisted public beta, native Mac client and restore drill are not yet proven.

## ✅ Validation status (2026-12-17)

Proven:

- v1.7.1 is published here with five platform binaries and `SHA256SUMS`; all five hashes verify, and the public assets match the private release build byte for byte.
- Linux installer: fresh install and upgrade rerun both pass checksum verification and report `skavur 1.7.1`.
- Windows installer: fresh install verifies its SHA-256, `skavur doctor` reports OK against a paired Linux server running 1.7.1, and the first audit script succeeds with a verified signed receipt.
- Backup: the reference server's recovery backup now includes the Skavur paths, and a fresh encrypted archive containing them was created, checksum-verified and copied off-server.

Not yet proven:

- Native macOS client run.
- Independent stranger installation without help.
- Restore drill from the encrypted backup.
- Windows installer upgrade rerun.

## 🪜 How it works

1. **Ask.** Give your AI the Skavur rules file and say what you want to build.
2. **Download.** The AI makes one small script.
3. **Approve.** You run one short command. That is your approval.
4. **Prove.** Skavur runs the script on your server and returns the output with a signed receipt.
5. **Continue.** Paste the result back to your AI and take the next step.

Hit the limit on one AI? Take your project card to another and carry on. The rules file explains how.

## 🎓 New here? Start with Skavur Academy

New to servers, terminals or building with AI? Follow [**Skavur Academy**](SKAVUR_ACADEMY.md): free video lessons that take you from the basics to your first Skavur project, one small step at a time. Already know a topic? Skip it and move on.

## 🚀 Install

You need a Linux server, your own computer and a free [Tailscale](https://tailscale.com) account.

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```

Mac or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```

The installer checks the download against its published SHA-256 hash before it installs anything, and keeps your previous version.

## 🛠️ Connect your server

Follow [`INSTALL.md`](INSTALL.md) step by step. You do it once, and it ends with a first script that only reads and changes nothing.

## 🤖 Build with your AI

Give [`SKAVUR_AI_RULES.md`](SKAVUR_AI_RULES.md) to any AI at the start of a chat, then say what you want to build. Download each script it makes and run the command it gives you:

| Command | What it does |
|---|---|
| `skavur audit` | Looks at your server, changes nothing |
| `skavur build` | Makes one change |
| `skavur emergency` | Repairs something that is broken |
| `skavur preview build` | Shows you the script, runs nothing |

**Remember: Skavur runs the last script you downloaded.** It tells you which one before it starts. To run a specific file, add its path.

## 👀 Good to know

- Build and emergency scripts run as root, so they can change anything on your server. If you are unsure, preview the script first, or ask a second AI to check it.
- Skavur hides common kinds of passwords and keys in the output, but not all of them. Look before you paste output into a chat.
- Run the commands yourself. Do not give an AI control of the terminal that runs Skavur.
- For build and emergency, preview first and name the file explicitly when it matters; the bare command runs your last download.
- Rollback is best-effort, not a guarantee: scripts back up what they declare, and a failed or interrupted change may need manual repair. Keep your own server backups.

## 🔐 Check a download yourself

Each release includes `SHA256SUMS`. Compare the line for your file with:

```powershell
# Windows
(Get-FileHash .\skavur-windows-amd64.exe).Hash.ToLower()
```

```bash
# Linux (on a Mac, use: shasum -a 256)
sha256sum skavur-linux-amd64
```

## 📜 Licence

Skavur is proprietary software by [Nordvaekst](https://www.nordvaekst.net). The source code is not published here. You may copy and share the rules file and the guides unchanged, for use with Skavur. See [`LICENSE`](LICENSE).
