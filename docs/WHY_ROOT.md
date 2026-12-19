# 🔐 Why root, and how it's controlled

Skavur build and emergency scripts run as root because real server work needs it: installing packages, changing system configuration, managing services and fixing permissions. Pretending otherwise would make the tool useless for the job it exists to do.

Root is powerful, so Skavur controls how it is reached.

## 🤖 The AI never holds root

The AI writes a script as a file. It does not get a shell on your server, your approval key, or your credentials.

You approve by running one command in your own terminal. Skavur runs the last file you downloaded, hashes its exact bytes, signs that approval and sends it over your Tailnet; the runner verifies the hash, signature, server identity and replay state before anything runs.

Change one byte after approval and the approved hash no longer matches.

## 🛣️ Three lanes, three levels of power

| Lane | Power | Use |
|---|---|---|
| `audit` | User `nobody`, no network, read-only files | Looking and checking |
| `build` | Root | One bounded change |
| `emergency` | Root | Smallest repair when something is broken and the cause is known |

A script declares its lane. If the declared lane does not match the command you typed, Skavur runs nothing.

Audits do not need root, so they do not get it. When a check truly needs root-only information, the rules require a read-only `rootread_` build script and tell you plainly: "This only reads, but it needs root."

## ✋ Approval is a boundary, not a password prompt

Skavur does not make you type confirmation words. Friction is not security.

Security comes from architecture:

- Tailnet-only transport. Skavur refuses non-Tailnet hosts.
- Interactive-terminal invocation by the operator.
- Ed25519 approval signatures bound to script hash, mode, server identity and expiry.
- Replay protection, so an approved job is not run twice.
- Signed receipts bound to the execution ID, script hash, mode, exit status and evidence transcript.
- Audit sandboxing as `nobody` with no network.
- Time, memory and CPU limits on jobs, with containment checked where the server allows it.

Honest limit: approval proves the operator invoked that exact script from an interactive terminal. It does not prove a different human reviewed it, and it cannot make a bad script safe. Read the preview. That is why it exists.

## 🧾 Root, with receipts

Every run streams live output and ends with a runner-signed receipt. A script printing `RESULT OK` proves nothing by itself. Only a verified receipt proves what ran, on which server, with which bytes, and how it ended.

Skavur itself never reboots your server, and its rules forbid scripts from doing it. Honest limit: a build runs as root, so a script that ignores the rule could still reboot. The preview is where you catch it; a warning in the lane check is planned.

If a change needs a reboot, the script reports: `reboot needed for this change to take effect`. You decide when. Then a quick audit confirms everything came back up.

## ⚖️ Whose responsibility is what

Skavur separates five responsibilities: the AI builder proposes, an independent reviewer challenges, the authorised operator decides, Skavur authenticates, executes and records, and independent verification checks the actual outcome.

**Skavur verifies execution, not correctness. The script is yours. The decision is yours. Skavur is responsible for enforcing its documented execution guarantees.** An approved script's intended behaviour is the user's responsibility. Skavur is the transport layer and the seatbelt — use it at your own risk.

**Shared responsibility, same idea as cloud providers.** Skavur's side: provide a controlled transport, an approval gate, hash binding, and signed receipts; make the execution path deliberate and leave evidence. User's side: protect their infrastructure, safeguard the approval key, review what they approve, keep backups, and own the consequences of the scripts they run. The customer remains responsible for their scripts and their environment; Skavur does not take that responsibility away, just as cloud providers do not take responsibility for what you run inside your instances or how you manage your keys and access.

Honest limits today: the receipt does not record who approved (approver fingerprint is planned), there is no policy engine or per-key permissions yet, and undo is not guaranteed.

Skavur is a powerful tool and must be used with care. It gives you a clean, deliberate way to run scripts as root with evidence — and that power is exactly why the responsibility stays with the person or AI who holds the key and approves the script.

## 📌 The rule in one line

AI proposes. You approve. Skavur proves it.
