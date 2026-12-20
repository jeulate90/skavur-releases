# 🚀 Set up Skavur

Allow about half an hour the first time, including creating accounts and keys. Do the steps in order. Each one ends with what you should see. When a box has several lines, copy and run them one at a time, from top to bottom.

**Use a spare server or virtual machine first.** Skavur v1.7.2 is the stable public baseline; the next invited beta is v1.8, and build and emergency scripts run as root: they can change anything on the server. Undo is not guaranteed, so keep your own server backups.

## 🧰 1. What you need

- A Linux server with systemd, such as Ubuntu or Debian, and an account on it that can use `sudo`
- A Windows, Mac or Linux computer
- A free [Tailscale](https://tailscale.com) account, with Tailscale installed and signed in on both machines

Skavur accepts only Tailnet-style destinations (a `.ts.net` name or an address in `100.64.0.0/10`) and refuses others. That validates the destination's form, not the network route, so keep SSH reachable only over your Tailnet and scope your ACLs (see the last section). Installer and release downloads themselves come over the public internet.

**Check:** run `tailscale status` on your computer. Your server is in the list. Note its name, such as `myserver.tail1234.ts.net`, or its address in `100.64.0.0/10`.

## 💻 2. Install Skavur on your computer

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```

Mac or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```

Open a new terminal window afterwards.

**Convenience path, installer unverified:** the commands above download a small installer script and run it straight away. **Prefer to inspect first?** The installer checks the Skavur program against its published SHA-256 hash, but nothing checks the installer script itself. To read it before it runs:

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 -OutFile install.ps1
Get-Content .\install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Mac or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh -o install.sh
less install.sh
sh install.sh
```

Read it before the last command. On Mac or Linux, press `q` to close `less`. If anything in it surprises you, stop and ask.

**Check:** `skavur version` prints `skavur 1.7.2` followed by your platform.

If a Mac or Linux computer says `command not found`, run this once and open a new terminal (on Linux with bash, use `~/.bashrc`):

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
```

## 🔑 3. Create your two keys on your computer

**SSH key**, which lets your computer connect to the server. Skip this if you already have one.

```text
ssh-keygen -t ed25519
```

Press Enter to accept the suggested file. If you set a passphrase, add the key to `ssh-agent`, because Skavur cannot stop to ask for it.

**Approval key**, which signs the scripts the authorised operator approves:

```text
skavur keygen
```

Now show the two **public** keys. You need both in step 5.

- The approval key is the last line that `skavur keygen` printed. Running it again shows the same key.
- The SSH key:

```powershell
# Windows
Get-Content "$HOME\.ssh\id_ed25519.pub"
```

```bash
# Mac or Linux
cat ~/.ssh/id_ed25519.pub
```

Never share the private keys. Those are `id_ed25519` without `.pub`, and `approve.key`.

## 🖥️ 4. Install Skavur on the server

Sign in to your server and run:

```bash
case "$(uname -m)" in x86_64) A=amd64 ;; aarch64) A=arm64 ;; esac
VERSION=v1.7.2
U=https://github.com/jeulate90/skavur-releases/releases/download/$VERSION
cd "$(mktemp -d)"
curl -fsSLO "$U/skavur-linux-$A"
curl -fsSLO "$U/SHA256SUMS"
grep " skavur-linux-$A\$" SHA256SUMS | sha256sum -c - && sudo install -m 0755 "skavur-linux-$A" /usr/local/bin/skavur
```

**Check:** it prints `skavur-linux-amd64: OK` or `skavur-linux-arm64: OK`. If not, stop. Nothing was installed.

Then set up the service:

```bash
sudo /usr/local/bin/skavur init --apply
```

This creates a user called `skavur-drop`, a private inbox folder and a service that runs your approved scripts. To see the steps without doing them, leave out `--apply`.

**Check:** the last line is `SCRIPT RAN CORRECTLY - skavur server init applied`.

## 🔐 5. Add your keys to the server

Still on the server. Replace the text in capitals and keep the quotes.

```bash
echo 'PASTE YOUR SSH PUBLIC KEY LINE' | sudo tee /home/skavur-drop/.ssh/authorized_keys >/dev/null
sudo chown skavur-drop:skavur-drop /home/skavur-drop/.ssh/authorized_keys
sudo chmod 600 /home/skavur-drop/.ssh/authorized_keys

echo 'PASTE YOUR SKAVUR APPROVAL KEY' | sudo tee /etc/skavur/approve.pub >/dev/null
sudo chmod 644 /etc/skavur/approve.pub
```

Show the server's fingerprint and keep it on screen for the next step:

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

If your server's SSH settings use `AllowUsers`, add `skavur-drop` to that list and reload SSH.

**Check:** `systemctl is-active skavur` prints `active`.

## 🔗 6. Connect the two

On your computer, use your server's name from step 1. Connect once by hand:

```text
ssh skavur-drop@myserver.tail1234.ts.net
```

Compare the fingerprint with the one from step 5. If they match, type `yes`. Then type `exit` to come back.

Now pair them and check everything:

```text
skavur pair skavur-drop@myserver.tail1234.ts.net --serve
skavur doctor
```

**Check:** the result is `DOCTOR OK`.

## ▶️ 7. Run your first script

Download [`first-audit.sh`](https://github.com/jeulate90/skavur-releases/blob/main/first-audit.sh) with the download button on that page, then run:

```text
skavur audit
```

Want to read it first? `skavur preview audit` shows it and runs nothing.

The script reads the disk and memory on your server and changes nothing.

**Check:** at the end you see `RESULT OK (receipt verified)`. You are ready to build.

## ☀️ 8. Every day

Give [`SKAVUR_AI_RULES.md`](https://github.com/jeulate90/skavur-releases/blob/main/SKAVUR_AI_RULES.md) to your AI and say what you want to build. Download the script it makes, then run the command it gives you.

**The command is your approval.** Without a filename, `skavur audit`, `skavur build` and `skavur emergency` select the newest eligible script in Downloads and start straight away. Download one script at a time and make sure it is the one you intend to run. Build and emergency scripts run as root. Preview is optional if you want to read the script first.

| Command | What it does |
|---|---|
| `skavur audit` | Look only, change nothing |
| `skavur build` | Make one change, as root |
| `skavur emergency` | Repair something broken, as root |
| `skavur preview build` | Optional: read the script, run nothing |
| `skavur doctor` | Check the connection |
| `skavur history` | Show your last 20 runs (from 1.8: `--card` carded runs only, `--project <name>` filters) |
| `skavur license` | Licence status (from 1.8). Free: 1 operator, 2 registered servers, every feature. Team: `skavur license install <file>` for unlimited servers, verified offline. `skavur license release <server-id>` frees a slot. Licensing never blocks work on a registered server, receipts, or recovery |
| `skavur update check` | From 1.8: report whether a newer signed release is available. Changes nothing; nothing checks in the background |
| `skavur update install` | From 1.8: manual update, only when you run it in an interactive terminal. Verifies the signed release manifest, hash and compatibility before replacing the binary, preserves the previous binary, health-checks the new one and rolls back if the check fails. Never unattended, never during an active job, never a reboot. Update both ends, restart the server service yourself, then `skavur doctor` |
| `skavur update rollback` | From 1.8: restore the preserved previous binary |

For a project bigger than one script, keep it in a Git repository. To connect your AI to it safely, see Academy lesson 15, part 2.

Normally, no filename is needed. If you have more than one candidate script, want to run the exact file you previewed, or deliberately need to rerun a build, specify its filename, for example `skavur build my_script_02.sh`. A bare filename is looked up in your current folder first, then in Downloads. Skavur prints the full path it picked. Use a full path if the file is somewhere else or if you need to distinguish two copies with the same name. Where clipboard access is available, Skavur tries to copy the result ready to paste back to your AI; check it before pasting, and if copying fails, copy the printed block yourself.

Whoever can use the interactive operator session and the matching private approval key on your computer can approve scripts, person or AI. Guard both like root access, and only give that control deliberately. Unattended approval is not currently supported.

Why build scripts run as root, and how that is controlled: [Why root, and how it is controlled](https://github.com/jeulate90/skavur-releases/blob/main/docs/WHY_ROOT.md).

## 🔑 Who approves

Humans and AI can propose, build, steer and audit. Execution approval is by an authorised operator — a person or an AI — in an interactive operator session with the matching private approval key. Unattended approval is not currently supported. Skavur is the transport layer, the seatbelt and the evidence: it does not think and does not run scripts on its own; only the operator pushes and approves. The script and its risk belong to the user — use Skavur at your own risk.

Honest limits of the released version: one approval public key per server, no policy engine and no per-key permissions, and undo is not guaranteed. The receipt records the outcome, not the approver's identity. Sharing one private key gives every holder root-equivalent approval power and makes operators indistinguishable, so do not share it.

Recommended practice, not engine-enforced:

- Keep the approval private key off the server it approves for. The server holds only the public key.
- No self-approval: an AI never approves a script it wrote, and the builder does not certify its own work.
- Irreversible changes (deletion, credentials, data, anything that can cut off access, or a rollback that is not simple and tested) get an authorised operator's approval — a person or an AI who did not write the script — or an independent audit before running.

## 🛠️ If something goes wrong

| You see | Do this |
|---|---|
| `REFUSED - Skavur only speaks Tailnet` | Use the server's `.ts.net` name or an address in `100.64.0.0/10` |
| `REFUSED - cannot pin runner receipt key` | Do step 6 again, starting with `ssh`. If that asks for a password, check the SSH key in step 5 |
| `approval signature invalid` | Check the approval key in step 5. Also check that the clocks on both machines are right |
| `MISSING tailscale` in doctor | The `tailscale` command is not available in your terminal. On a Mac, turn on its command line tool in the Tailscale app |
| `re-pair with --serve` | All remote lanes require the signed runner. Repeat the pairing command in step 6 with `--serve` |
| `VERSION DRIFT` | Your computer and server have different versions. Update both |
| `this script says it is for ...` | Your last download is for another command, or it is the wrong file. Use the command your AI gave you, or download the right script |
| `Windows line endings` | Ask your AI to save the script again with Linux line endings (LF) |
| `already ran` | Download the new script first, or add the filename to repeat the old one |
| `the download ... is not finished` | Your browser is holding the file. Choose to keep it |
| No output | On the server, run `systemctl status skavur` |

## ✂️ If a run was cut off

If your window closes, your computer sleeps or your connection drops during a run, the server can finish the script without you.

Skavur records the job in your local ledger before it submits it. Run the same command again:

- If the job finished, Skavur shows you that saved result, with its verified receipt, and does **not** run the script again.
- If the job never reached the server, Skavur says so and lets you run it.
- If the outcome is unknown, Skavur refuses and explains. Wait, then try the same command again so it can check once more. Do not rename the script to get around the refusal, because the same change could be made twice.
- If another Skavur window on this computer is submitting the same script to the same server, Skavur refuses without running anything. Wait for the first window.
- Audits are never blocked this way. They change nothing, so they always run fresh.

If you no longer have the computer and ledger that submitted the job, read the last finished result on the server instead:

```bash
sudo sh -c 'cat "$(ls -t /var/log/skavur/*.evidence | head -n 1)"'
```

**Check:** the first line shows your script's name and the time it started, in UTC. Paste the result to your AI and ask what to do next. That copy does not say `receipt verified`, so confirm the real state with an audit before you continue. If you see an older script, yours has not finished or never arrived. Wait at least 16 minutes from when the run started — Skavur asks a script to stop at 15 minutes and allows 30 seconds for undo — then look again.

## 🔄 Update

Update your computer with step 2. On the server, keep a copy of the old version, repeat the first part of step 4, then restart:

```bash
sudo cp /usr/local/bin/skavur /root/skavur.old    # before step 4
sudo systemctl restart skavur                     # after step 4
```

Your keys and pairing stay. To go back, copy the old file over the new one and restart again.

## 💾 Back up

Include these in your server backup. Without them you have to pair again:

```text
/etc/skavur/    /var/lib/skavur/    /var/log/skavur/    /home/skavur-drop/
```

Scripts keep their own backups in `/var/lib/skavur-runs/`.

## 🗑️ Remove Skavur from the server

```bash
sudo systemctl disable --now skavur
sudo rm /etc/systemd/system/skavur.service /usr/local/bin/skavur
sudo systemctl daemon-reload
```

This keeps your keys, logs and backups. Delete the folders listed above only when you are sure you no longer need them.

## 🛡️ Optional: limit what can connect

By default, every device in your Tailscale network can reach every other one. In the Tailscale admin console you can allow only your computer to reach the server, on port 22. A new rule limits nothing until you also remove the default rule that allows everything, so check your other devices first.
