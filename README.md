# 🐦‍⬛ Skavur

<p align="center"><img src="assets/skavur-raven-logo.jpg" width="520" alt="Skavur raven logo. Engineering with AI."></p>

**Human vision. Artificial intelligence. Proven results.**

Skavur is a tool for building real software with AI, on your own server. It is made for people with ideas and small budgets, and you do not need to be a programmer.

You keep the idea and the decisions. Any AI chat writes the scripts. Skavur runs the ones you approve and shows you proof of what happened.

> **Status: invited beta, v1.7.2 is out.** Use a spare server or virtual machine first, not one you cannot afford to lose. Not proven yet: a first setup by a beginner without help, the Mac client on a real Mac, and a full server restore.

## 🪜 How it works

1. **Ask.** Give your AI the Skavur rules file and say what you want to build.
2. **Download.** The AI makes one small script.
3. **Approve.** You run one short command. That is your approval.
4. **Prove.** Skavur runs the script on your server and returns the output with a signed receipt.
5. **Continue.** Paste the result back to your AI and take the next step.

Hit the limit on one AI? Take your project card to another and carry on. The rules file explains how.

## 💡 Powerful AI, modest hardware

You do not need an expensive graphics card or your own AI model. The AI you already use does the thinking, and a small Linux server does the work.

Use any AI chat, and switch when you want. Free plans work too, but they have daily limits. What you paste into a chat goes to that AI company, so keep private data out of it.

## 🎓 New here? Start with Skavur Academy

New to servers, terminals or building with AI? Follow [**Skavur Academy**](SKAVUR_ACADEMY.md): 31 free lessons, including week-one company website project that take you from the basics to your first Skavur project, one small step at a time. Most lessons use free videos from other teachers. The final Skavur module has written steps you can follow today; Skavur's own videos for it are coming soon. Already know a topic? Skip it and move on.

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

Run `skavur build` (or `skavur audit` / `skavur emergency`). Skavur runs the last downloaded file. The command is your approval.

## 👀 Good to know

- Build and emergency scripts run as root, so they can change anything on your server. If you are unsure about a script, ask a second AI to check it. See [Why root, and how it is controlled](docs/WHY_ROOT.md).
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
## IMPORTANT — SECURITY AND RESPONSIBILITY BOUNDARY

**SKAVUR VERIFIES EXECUTION INTEGRITY, NOT SCRIPT INTELLIGENCE.**

SKAVUR IS A SECURE, HUMAN-AUTHORISED EXECUTION AND EVIDENCE LAYER. IT DOES NOT GUARANTEE THE CORRECTNESS, SAFETY, COMPLETENESS OR INTENDED OUTCOME OF AI-GENERATED SCRIPTS.

SCRIPT QUALITY, VALIDATION LOGIC AND ROLLBACK EFFECTIVENESS ARE THE RESPONSIBILITY OF THE SCRIPT AUTHOR AND ITS REVIEWERS. THE HUMAN OPERATOR RETAINS FINAL EXECUTION AUTHORITY.

A VERIFIED RECEIPT ATTESTS TO THE RECORDED EXECUTION RESULT WITHIN SKAVUR'S DEFINED TRUST BOUNDARY. IT DOES NOT INDEPENDENTLY PROVE THAT THE SCRIPT'S CLAIMS ARE TRUE OR THAT ITS INTENDED OBJECTIVES WERE ACHIEVED.

**VERIFIED EXECUTION DOES NOT MEAN VERIFIED CORRECTNESS.**
