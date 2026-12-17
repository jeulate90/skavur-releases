# 🐦‍⬛ Skavur

<p align="center"><img src="assets/skavur-raven-logo.jpg" width="520" alt="Skavur raven logo. Engineering with AI."></p>

**Human vision. Artificial intelligence. Proven results.**

Skavur is a tool for building real software with AI, on your own server. It is made for people with ideas and small budgets, and you do not need to be a programmer.

You keep the idea and the decisions. Any AI chat writes the scripts. Skavur runs the ones you approve and shows you proof of what happened.

> **Status: beta.** The first public release, 1.7.1, is not out yet. The install commands start working when it is published. Use a spare server or virtual machine, not one you cannot afford to lose.

## 🪜 How it works

1. **Ask.** Give your AI the Skavur rules file and say what you want to build.
2. **Download.** The AI makes one small script.
3. **Approve.** You run one short command. That is your approval.
4. **Prove.** Skavur runs the script on your server and returns the output with a signed receipt.
5. **Continue.** Paste the result back to your AI and take the next step.

## 🪜 The Skavur Method

**Build like a team, operate as one.** You own the decisions. A Builder AI makes the change, a Reviewer AI challenges it, and an independent Auditor AI checks important work. Skavur returns signed evidence for the approved execution. A receipt proves the execution record, not that every claim in it is correct.

For version-controlled projects, start with one authoritative repository. Work on a branch, push it for pull-request review, merge only when approved, then deploy the exact approved revision or artifact. Verify that the server's managed files and running service match it; keep secrets and live data separate.

Use the AI providers you already have. Keep scripts and context small, spend tokens and compute where they matter, and move between models with a project card rather than starting over. Different providers can find different solutions and defects.

Read [**THE SKAVUR METHOD**](SKAVUR_METHOD.md) for the complete Git/PR-to-server workflow, builder/reviewer/auditor prompts, resource efficiency and parity checks.

## 🎓 New here? Start with Skavur Academy

New to servers, terminals or building with AI? Follow [**Skavur Academy**](SKAVUR_ACADEMY.md): free video lessons, written references and practical projects that take you from the basics to your first Skavur project, one small step at a time. Already know a topic? Skip it and move on.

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

The installer checks the downloaded binary against the published SHA-256 hash and keeps a copy of the previous version if present. A matching checksum is not a guarantee of safe software; review the installer and trust the release source before running it.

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

**Without a filename, Skavur selects the newest eligible script in your Downloads folder.** The command is your approval and starts without another question. For an exact reviewed script, preview and run the same named file. See [the method](SKAVUR_METHOD.md).

## 👀 Good to know

- Paired build and emergency scripts run as root, so they can make powerful changes. Review them first; a lane label alone does not enforce the proposed scope. A second AI can help, but you approve the script.
- Skavur hides common kinds of passwords and keys in the output, but not all of them. Look before you paste output into a chat.
- Run the approval commands yourself. Do not give an AI control of the approval terminal or keys. An auditor may independently test in a separate authorised environment. A backup and a verified receipt are not substitutes for proving recovery and the actual result.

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

Skavur is proprietary software by [Nordvaekst](https://www.nordvaekst.net). The source code is not published here. You may copy and share the listed public rules file and guides unchanged, for use with Skavur. See [`LICENSE`](LICENSE).
