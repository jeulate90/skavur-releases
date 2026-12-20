# 🔐 Why root, and how it's controlled

Skavur build and emergency scripts run as root because real server work needs it: installing packages, changing system configuration, managing services and fixing permissions. Pretending otherwise would make the tool useless for the job it exists to do.

Root is powerful, so Skavur controls how it is reached.

## 🤖 The builder does not hold root

Whoever proposes a script — a person or an AI — writes it as a file. Proposing a script gives no shell on your server and no approval key. Humans and AI can propose, build, steer and audit. Execution approval is by an authorised operator — a person or an AI — in an interactive operator session with the matching private approval key. Unattended approval is not currently supported.

The authorised operator approves by running one command in an interactive operator session. Skavur takes the last file downloaded, hashes its exact bytes, signs that approval and sends it over your Tailnet; the runner verifies the hash, signature, server identity and replay state before anything runs.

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

- Tailnet-style destinations only. Skavur refuses hosts that are not a `.ts.net` name or an address in `100.64.0.0/10`. That validates the destination's form, not the network route: keep SSH reachable only over your Tailnet and scope your ACLs to `tcp:22`.
- Interactive-terminal invocation by the operator.
- Ed25519 approval signatures bound to script hash, mode, server identity and expiry.
- Replay protection, so an approved job is not run twice.
- Signed receipts bound to the execution ID, script hash, mode, exit status and evidence transcript.
- Audit sandboxing as `nobody` with no network.
- Time, memory and CPU limits on jobs, with containment checked where the server allows it.

Honest limit: the approval signature proves possession of the matching private approval key and binds that exact script, mode, server identity and expiry. The interactive-terminal check is client-side, so the signature itself does not prove the approval came from an interactive session, who the operator was, or that anyone else reviewed it, and it cannot make a bad script safe. Preview is optional and never required; the operator may read the script first with `skavur preview`, and irreversible changes get an independent audit before running.

## 🧾 Root, with receipts

Runs stream live output, and a completed run ends with a runner-signed receipt. If a run is interrupted, there may be no final receipt and the outcome is unknown — never assume success. A script printing `RESULT OK` proves nothing by itself. A verified receipt attests, by authenticating against the pinned runner key, to the runner-recorded script hash, mode, exit status and evidence; server identity is not a signed receipt field. It does not prove the script's claims were true, and it cannot vouch for a server or runner that was already compromised.

Skavur itself never reboots your server, and its rules forbid scripts from doing it. Honest limit: a build runs as root, so a script that ignores the rule could still reboot. An optional preview, or an independent audit, is where you catch it; a warning in the lane check is planned.

If a change needs a reboot, the script reports: `reboot needed for this change to take effect`. The operator decides when. Then a quick audit confirms everything came back up.

## ⚖️ Whose responsibility is what

Skavur separates five responsibilities: a builder — person or AI — proposes, an independent reviewer challenges and audits, the authorised operator (person or AI) approves execution, Skavur transports, authenticates and records the evidence, and independent verification checks the actual outcome.

**Skavur verifies execution, not correctness. The script is yours. The decision is yours.** An approved script's intended behaviour and its risk belong to the user. Skavur is the transport layer, the seatbelt and the evidence. It does not think and it does not run scripts on its own: only the operator pushes and approves. The script and its risk belong to the user — use Skavur at your own risk.

**Shared responsibility, same idea as cloud providers.** Skavur's side: provide a controlled transport, an approval gate, hash binding, and signed receipts; make the execution path deliberate and leave evidence. User's side: protect their infrastructure, safeguard the approval key, review what they approve, keep backups, and own the consequences of the scripts they run. The customer remains responsible for their scripts and their environment; Skavur does not take that responsibility away, just as cloud providers do not take responsibility for what you run inside your instances or how you manage your keys and access.

**Reading the evidence is part of the boundary.** A verified receipt proves what ran as recorded; the script decides what got checked; the authorised operator decides what gets approved. Whoever reads the receipt afterwards — a person or an AI — owns the interpretation of the output, including any mistake in that reading. A green, verified receipt proves execution, not correctness, and it does not validate an interpretation that claims more than the script actually checked.

Depth is a property of the script, not the engine. A shallow probe and a sophisticated audit can run through the same binary; the receipt is only as deep as the checks the script performed. That is deliberate: capabilities expand by writing better scripts, without expanding the engine.

For an honest evidence chain — for auditors, clients or your future self — keep the complete set together: the raw script bytes that ran, the signed receipt, the complete evidence transcript/output, the resulting interpretation, and a short note of which model and prompt produced that interpretation, or that a person did. The receipt alone cannot independently verify its `evidence_hash` without the complete transcript. If an AI over-reads a shallow probe, that chain shows where the claim outran the checks, instead of letting a green receipt cover it.

Honest limits today: one approval public key per server, no policy engine or per-key permissions, and undo is not guaranteed. The receipt records the outcome, not the approver's identity. A bad script can still do damage if the operator approves it; that residual risk belongs to the script owner and cannot be engineered away completely.

Skavur is a powerful tool and must be used with care. It gives you a clean, deliberate way to run scripts as root with evidence — and that power is exactly why the responsibility stays with the person or AI who holds the key and approves the script.

## 📌 The rule in one line

Humans and AI propose, build, steer and audit. The authorised operator approves. Skavur carries it and records the outcome.
