# 🐦‍⬛ Skavur

<p align="center"><img src="assets/skavur-raven-logo.jpg" width="520" alt="Skavur raven logo. Engineering with AI."></p>

**Human vision. Artificial intelligence. Proven results.**

Skavur is a tool for building real software with AI, on your own server. It is made for people with ideas and small budgets, and you do not need to be a programmer.

You keep the idea and the decisions. Humans and AI can propose, build, steer and audit, and any AI chat can write the scripts. Execution approval is by an authorised operator — a person or an AI — in an interactive operator session with the matching private approval key. Unattended approval is not currently supported. Skavur is the transport layer, the seatbelt and the evidence: it does not think and does not run scripts on its own; only the operator pushes and approves, and Skavur shows proof of the outcome.

> **Status: v1.7.2 is the stable public baseline. The next invited beta is v1.8.** Use a spare server or virtual machine first, not one you cannot afford to lose. Not proven yet: a first setup by a beginner without help, the Mac client on a real Mac, and a full server restore.

Known issues and deployed-state record: [docs/KNOWN_ISSUES_1.7.2.md](docs/KNOWN_ISSUES_1.7.2.md)

## 🪜 How it works

1. **Ask.** Give your AI the Skavur rules file and say what you want to build.
2. **Download.** The AI makes one small script.
3. **Approve.** The authorised operator runs one short command in an interactive operator session. That is the approval.
4. **Prove.** Skavur transports the approved script to your server and returns the output and, for a completed run, a signed receipt recording the outcome, not the approver's identity; an interrupted run may leave the outcome unknown. From 1.8, every run also writes a markdown run report: the script name and both hashes (whole-file and body), the authorising reference, the host, start and finish times, the exit status and the full output — and the run's own output ends by showing the report file's name and its SHA-256. The report is the readable record you hand to your AI or keep for yourself; the signed receipt remains the signed evidence, and the report's hash identifies the report — it is not a signature.
5. **Continue.** When a completed remote run finishes, Skavur tries to copy the result to your clipboard where clipboard access is available. Paste it back to your AI and take the next step. Check it before pasting; if copying fails, copy the printed block yourself. Local runs print the result without copying it, so copy that printed block yourself.

Hit the limit on one AI? Take your project card to another and carry on. The rules file explains how.

## 💡 Powerful AI, modest hardware

You do not need an expensive graphics card or your own AI model. The AI you already use does the thinking, and a small Linux server does the work.

Use any AI chat, and switch when you want. Free plans work too, but they have daily limits. What you paste into a chat goes to that AI company, so keep private data out of it.

## 🎓 New here? Start with Skavur Academy

New to servers, terminals or building with AI? Follow [**Skavur Academy**](SKAVUR_ACADEMY.md): 31 free lessons, including week-one company website project that take you from the basics to your first Skavur project, one small step at a time. Most lessons use free videos from other teachers. The Skavur project module has written steps you can follow today; Skavur's own videos for it are coming soon. Already know a topic? Skip it and move on.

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

Convenience path, installer unverified: the commands above download a small installer script and run it straight away. The installer checks the Skavur program against its published SHA-256 hash before it installs anything and keeps your previous version, but nothing checks the installer script itself. To read it first, follow the inspect-first steps in [`INSTALL.md`](INSTALL.md).

## 🛠️ Connect your server

Follow [`INSTALL.md`](INSTALL.md) step by step. You do it once, and it ends with a first script that only reads and changes nothing.

## 🤖 Build with your AI

Copy-paste prompts for working with an AI: [PROMPTS.md](PROMPTS.md).

Give [`SKAVUR_AI_RULES.md`](SKAVUR_AI_RULES.md) to any AI at the start of a chat, then say what you want to build. Download each script it makes and run the command it gives you:

| Command | What it does |
|---|---|
| `skavur audit` | Looks at your server, changes nothing |
| `skavur build` | Makes one change |
| `skavur emergency` | Repairs something that is broken |
| `skavur preview build` | Shows you the script, runs nothing |
| `skavur doctor` | Checks client and server health and versions |
| `skavur history` | Shows recent runs (from 1.8: `--card`, `--project <name>` filters) |
| `skavur license` | Licence status (from 1.8; `install <file>`, `release <server-id>`) |
| `skavur update check` | From 1.8: report signed update availability, change nothing |
| `skavur update install` | From 1.8: operator-initiated manual update |
| `skavur update rollback` | From 1.8: restore the preserved previous binary |
| `skavur pair <user@host.ts.net> --serve` | Pairs this computer with your server |
| `skavur version` | Shows the Skavur version |

Run `skavur build` (or `skavur audit` / `skavur emergency`). Skavur takes the last downloaded file. The command, in an interactive operator session with the matching private approval key, is the authorised operator's approval.

From 1.8, both worlds: the last downloaded file stays the default, so the plain command just works — and when you want certainty over speed, you can pin the exact file, or its exact SHA-256, instead. The approval screen leads with the file's name, date and SHA-256, so you see what you are approving; that is information on the screen only, and the approval itself does not change — no re-typing, no extra step.

From 1.8, updating is manual and operator-initiated only — Skavur never updates itself unattended, during an active job, or with a reboot. `skavur update check` detects and reports a newer signed release and changes nothing (nothing checks in the background). `skavur update install`, run by the operator in an interactive terminal, verifies the offline-signed release manifest, the asset hash and version compatibility before replacing the binary; unsigned, corrupt, incompatible or downgrade releases are refused with the current binary untouched. The previous binary is preserved beside the new one (`skavur.bak`) with its SHA-256 recorded beside it (`skavur.bak.sha256`), the installed binary is health-checked, and a failed health check restores the previous version. `skavur update rollback` restores the preserved previous binary on the operator's command only when its bytes still match the recorded digest; a tampered or unrecorded preserved binary is refused. Keys, pairing and identity are untouched. Update both paired ends to the same version, restart the server service yourself when ready, then run `skavur doctor`.

## 👀 Good to know

- Build and emergency scripts run as root, so they can change anything on your server. If you are unsure about a script, ask a second AI to check it. See [Why root, and how it is controlled](docs/WHY_ROOT.md).
- Skavur hides common kinds of passwords and keys in the output, but not all of them. Look before you paste output into a chat.
- Guard the operator session and approval key like root access. An authorised operator can be a person or an AI, but only give that control deliberately, and never to the builder of the script being approved. Unattended approval is not currently supported.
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

From 1.8: Free covers 1 operator and 2 registered servers with every feature, forever, no licence file needed. Team (€149/operator/year) covers multiple operators with unlimited registered servers, via a signed offline licence file bound to each operator's approval key (`skavur license install <file>`); verification is offline, there is no licence server and no phone-home. Enforcement happens only when registering a new server at pair time: licensing never blocks audit/build/emergency on a registered server, receipt verification, or recovery re-pairing. If a Team licence lapses, binaries built on/before its updates-until date keep Team limits forever; newer binaries fall back to Free limits and registered servers keep working. `skavur license release <server-id>` frees a slot, recorded in the ledger. One approval public key per server today: Team is a multi-operator entitlement, not simultaneous approvers on one server.

Skavur is proprietary software by [Nordvaekst](https://www.nordvaekst.net). The source code is not published here. [`LICENSE`](LICENSE) lists the files you may copy and share unchanged, such as the rules file and the install guide. The licence notice is a placeholder pending final proprietary terms and has not been lawyer-reviewed.

## ⚠️ Security and responsibility boundary

SKAVUR is an authorised-operator execution and evidence layer. Humans and AI can propose, build, steer and audit. Execution approval is by an authorised operator — a person or an AI — in an interactive operator session with the matching private approval key. Unattended approval is not currently supported. It verifies that a script ran as recorded. It does not judge whether the script is correct, safe, complete or achieves its intended outcome.

The script's author and reviewers are responsible for its quality, its validation logic and how well its rollback works. The authorised operator keeps final authority over execution, and responsibility stays with the person or AI who holds the key and approves.

A verified receipt attests, by authenticating against the pinned runner key, to the runner-recorded script hash, mode, exit status and evidence; server identity is not a signed receipt field. It does not prove the script's claims were true, who approved it, or anything about a server or runner that was already compromised; an interrupted run may leave no receipt and an unknown outcome.

Verified execution does not mean verified correctness.

Skavur separates five responsibilities:

1. **Builder** — person or AI — proposes, builds and steers the action.
2. **Independent reviewer** — person or AI — challenges and audits the proposal.
3. **Authorised operator** — person or AI, in an interactive operator session with the matching private approval key — approves execution.
4. **Skavur** transports, authenticates and records the evidence. It does not think and does not run scripts on its own; only the operator pushes and approves.
5. **Independent verification** checks the actual outcome.

Skavur's responsibility is to authenticate the approval, preserve script integrity, enforce its documented execution controls and return accurate, verifiable evidence. The user's responsibility is to decide what script to submit, review its contents, approve execution and accept the consequences of its intended behaviour. The script and its risk belong to the user.

**Skavur verifies execution, not correctness. The script is yours. The decision is yours. The risk is yours.**

**Shared responsibility, same idea as cloud providers.** Skavur's side: provide a controlled transport, an approval gate, hash binding, and signed receipts; make the execution path deliberate and leave evidence. User's side: protect their infrastructure, safeguard the approval key, review what they approve, keep backups, and own the consequences of the scripts they run. The customer remains responsible for their scripts and their environment; Skavur does not take that responsibility away, just as cloud providers do not take responsibility for what you run inside your instances or how you manage your keys and access.

**Reading the evidence is part of the boundary.** A verified receipt proves what ran as recorded; the script decides what got checked; the authorised operator decides what gets approved. Whoever reads the receipt afterwards — a person or an AI — owns the interpretation of the output, including any mistake in that reading. A green, verified receipt proves execution, not correctness, and it does not validate an interpretation that claims more than the script actually checked.

Depth is a property of the script, not the engine. A shallow probe and a sophisticated audit can run through the same binary; the receipt is only as deep as the checks the script performed. That is deliberate: capabilities expand by writing better scripts, without expanding the engine.

For an honest evidence chain — for auditors, clients or your future self — keep the complete set together: the raw script bytes that ran, the signed receipt, the complete evidence transcript/output, the resulting interpretation, and a short note of which model and prompt produced that interpretation, or that a person did. The receipt alone cannot independently verify its `evidence_hash` without the complete transcript. If an AI over-reads a shallow probe, that chain shows where the claim outran the checks, instead of letting a green receipt cover it.

Skavur is the transport layer, the seatbelt and the evidence. It does not think and it does not run scripts on its own: only the operator pushes and approves. The script and its risk belong to the user — use Skavur at your own risk. It is a narrow primitive: nothing changes on the machine unless the authorised operator pushes and approves a script, and a completed run leaves a signed receipt recording the outcome, not the approver's identity; an interrupted run may leave the outcome unknown. What people build on that — agency delivery with cryptographic hand-over, exploit-response playbooks, audit packs, evidence packs, education, controlled AI loops — will keep expanding; the tool itself stays narrow and honest. Skavur does not guarantee a script's correctness, safety or compliance.

Honest limits today: one approval public key per server, no policy engine or per-key permissions, and undo is not guaranteed. The receipt records the outcome, not the approver's identity. A bad script can still do damage if the operator approves it; that residual risk belongs to the script owner and cannot be engineered away completely.

Skavur is a powerful tool and must be used with care. It gives you a clean, deliberate way to run scripts as root with evidence — and that power is exactly why the responsibility stays with the person or AI who holds the key and approves the script.
