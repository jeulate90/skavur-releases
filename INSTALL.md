# 🎉 Install Skavur — step by step

Fun first: one binary, three commands, zero plumbing. Serious where it
counts: Tailnet perimeter, hash-verified airlock, evidence every run.

> **One binary:** embedded inbox + root runner. Airlock model — dedicated
> drop user, inbox 700, hash verify before execution.

## 0. Prerequisites
- A Tailscale account and Tailnet (free tier is fine)
- Server: Linux, on the Tailnet
- Operator: Linux, Windows, or Mac, on the same Tailnet
- SSH keypair on the operator machine (`ssh-keygen -t ed25519`)

## 1. Tailnet + ACL
1. Install Tailscale on server and operator, log both into your Tailnet.
2. In the Tailscale admin console, scope access: operator device may reach
   server on `tcp:22` only. Example grant:
   ```json
   {"src": ["tag:operator"], "dst": ["tag:server"], "ip": ["tcp:22"]}
   ```
3. No public ports. The server does not exist to the internet.

## 2. Install the binary

Download only from the official public release channel
`jeulate90/skavur-releases`. Source code is proprietary and private.
Do not substitute binaries from any other source.

Linux/macOS:
```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```
Windows PowerShell:
```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```
Verify: `skavur version`

## 3. Server setup (once)
On the server, install binary to /usr/local/bin first:
```bash
VERSION=v1.7.0
curl -fsSL "https://github.com/jeulate90/skavur-releases/releases/download/$VERSION/skavur-linux-amd64" -o /tmp/skavur && \
curl -fsSL "https://github.com/jeulate90/skavur-releases/releases/download/$VERSION/SHA256SUMS" -o /tmp/SHA256SUMS && \
grep skavur-linux-amd64 /tmp/SHA256SUMS | sed 's|skavur-linux-amd64|/tmp/skavur|' | sha256sum -c - && \
sudo install -m 0755 /tmp/skavur /usr/local/bin/skavur
```
Then run `sudo skavur init --apply` — creates drop user, inbox 700, systemd unit, enables service. Preview first with `skavur init`. Manual equivalent:
```bash
sudo install -m 0755 skavur /usr/local/bin/skavur
sudo useradd -m -s /bin/bash skavur-drop  # shell required for ssh/scp transport; containment is Tailnet ACL + inbox 700
sudo mkdir -p /home/skavur-drop/skavur-inbox
sudo chown skavur-drop /home/skavur-drop/skavur-inbox
sudo chmod 700 /home/skavur-drop/skavur-inbox
# add operator public key to /home/skavur-drop/.ssh/authorized_keys (600)
# systemd unit: ExecStart=/usr/local/bin/skavur serve /home/skavur-drop/skavur-inbox
sudo systemctl daemon-reload && sudo systemctl enable --now skavur
```
Permissions that matter: inbox `700`, authorized_keys `600`, evidence
readable by operator, runner runs as root via systemd only.

## 4. Approval key + pair (once, operator machine)
```text
skavur keygen
```
Install the printed public key on server at `/etc/skavur/approve.pub` (644, root-owned). Private key stays on operator machine, never share it. Without it server refuses execution (fail closed).
First connect once over SSH and verify the host key:
```text
ssh skavur-drop@your-server.ts.net
```
Check the host key fingerprint against the server, then accept it.
Then pair:
```text
skavur pair skavur-drop@your-server.ts.net --serve
```
Skavur refuses non-Tailnet hosts. That is a feature.

## 5. Operate 🎉
Ask your AI for a script, save it to Downloads, then:
```text
skavur preview audit script.sh   # show hash + script, execute nothing
skavur audit first-audit.sh   # read-only, explicit file
skavur build script.sh         # one bounded mutation
skavur emergency script.sh     # trusted bounded fix
skavur doctor      # check ssh/scp/tailscale/pairing
skavur history     # evidence ledger of every run
```
Watch live output. Result block lands on your clipboard. Paste it back to
your AI. Next layer. No fake OK, ever.

## Troubleshooting
- `REFUSED - only speaks Tailnet`: use a `100.x` address or `*.ts.net` name.
- Permission denied: script needs root — pair with `--serve` so the root
  runner executes it.
- Nothing runs: check `systemctl status skavur` on the server.

## Give your AI the rules
Copy `SKAVUR_AI_RULES.md` into your AI chat (any provider) before asking
for scripts. Cheap model or expensive model: if the stack passes and
evidence proves it, provider does not matter.

## Self-update and rollback
- Backup current binary before install: `cp /usr/local/bin/skavur /root/skavur.bak-$(date +%Y%m%d%H%M%S)`
- Install new, restart, verify `systemctl is-active skavur` and `skavur version`.
- Rollback: restore backup, restart, verify. Never update without backup.
- Verify release: check SHA256SUMS from GitHub release against downloaded binary before install.

## Backup

Include in your server backup, or disaster recovery loses pairing,
identity and evidence history:

- `/etc/skavur/` (approval public key, receipt key, server identity)
- `/var/lib/skavur/` (execution state, replay ledger, protected evidence)
- `/var/log/skavur/`
- the drop user's `skavur-inbox/`

Restore all four together with the binary and systemd unit; a binary-only
restore is a new server identity and every client must re-pair.

## First audit (harmless, explicit)

Download `first-audit.sh` from the repo into Downloads, then run
it by name — do not rely on newest-file selection for your first run:

```powershell
cd ~/Downloads   # Windows: cd $HOME\Downloads
skavur audit first-audit.sh
```

It only prints hostname, date, disk and memory summary. Expect
`RESULT OK (receipt verified)`.
