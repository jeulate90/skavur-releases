# 🐦‍⬛ Skavur

<p align="center"><img src="assets/skavur-raven-logo.jpg" width="520" alt="Skavur raven logo. Engineering with AI."></p>

**Human vision. Artificial intelligence. Proven results.**

Skavur is a tool for building real software with AI, on your own server. It is made for people with ideas and small budgets, and you do not need to be a programmer.

You keep the idea and the decisions. Any AI chat writes the scripts. Skavur runs the ones you approve and shows you proof of what happened.

> **Status: invited beta, v1.7.1 is out.** Use a spare server or virtual machine first, not one you cannot afford to lose. Not proven yet: a first setup by a beginner without help, the Mac client on a real Mac, and a full server restore.

## 🪜 How it works

1. **Ask.** Give your AI the Skavur rules file and say what you want to build.
2. **Download.** The AI makes one small script.
3. **Approve.** You run one short command. That is your approval.
4. **Prove.** Skavur runs the script on your server and returns the output with a signed receipt.
5. **Continue.** Paste the result back to your AI and take the next step.

Hit the limit on one AI? Take your project card to another and carry on. The rules file explains how.

## Powerful AI. Modest hardware.

Build real software using the intelligence of leading AI providers without investing in expensive GPUs or hosting large language models.

Skavur separates intelligence from execution. Use your preferred AI to design, build and review, while retaining control over execution on your own infrastructure.

No dedicated GPU required. No local LLM required. No dependency on a single AI provider.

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

**Remember: Skavur runs the last script you downloaded.** It tells you which one before it starts. For build and emergency, preview the script and name the file, so you run exactly the one you read: `skavur build my_script_01.sh`, from your Downloads folder.

## 👀 Good to know

- Build and emergency scripts run as root, so they can change anything on your server. If you are unsure about a script, ask a second AI to check it.
- Skavur hides common kinds of passwords and keys in the output, but not all of them. Look before you paste output into a chat.
- Run the commands yourself. Do not give an AI control of the terminal that runs Skavur.
- Undo is not guaranteed. Scripts back up the files they say they will change, but a failed or interrupted change may need repair by hand. Keep your own server backups.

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

Skavur is proprietary software by [Nordvaekst](https://www.nordvaekst.net). The source code is not published here. [`LICENSE`](LICENSE) lists the files you may copy and share unchanged, such as the rules file and the install guide.
