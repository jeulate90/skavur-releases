# Set up Skavur

Allow about half an hour the first time, including creating accounts and keys. Do the steps in order. Each one ends with what you should see. (The 15-minute stranger test in the project docs starts from a prepared baseline: Tailscale already signed in on both machines and a fresh server waiting. It is not a promise for a first-ever setup.)

**Use a spare server or virtual machine first.** Skavur v1.7.1 is an invited beta, and build and emergency scripts run as root: they can change anything on the server. Preview a script and name the file explicitly before a privileged run. Rollback is best-effort, not a guarantee; keep your own server backups. In particular, copying a folder back does not remove files created after the backup, so directory changes need an archive backup and a verified restore, which the AI rules describe.

## 1. What you need

- A Linux server with systemd, such as Ubuntu or Debian, and an account on it that can use `sudo`
- A Windows, Mac or Linux computer
- A free [Tailscale](https://tailscale.com) account, with Tailscale installed and signed in on both machines

Skavur only connects over Tailscale, which is a private network between your own devices. It opens no public ports.

**Check:** run `tailscale status` on your computer. Your server is in the list. Note its name, such as `myserver.tail1234.ts.net`, or its `100.x` address.

## 2. Install Skavur on your computer

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```

Mac or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```

Open a new terminal window afterwards.

**Prefer to inspect first?** The one-liners above download a small installer script and run it immediately. The installer then downloads the Skavur binary and verifies its SHA-256 checksum before installing, but the installer script itself runs before you have seen it. To download, inspect, and only then run it:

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

Read it before the last command. There is no published checksum for the installer script itself, so inspection is the check at that layer; the binary checksum verification inside it still runs either way. If anything in the script surprises you, stop and ask before running it.

**Check:** `skavur version` prints a version number.

If a Mac or Linux computer says `command not found`, run this once and open a new terminal (on Linux with bash, use `~/.bashrc`):

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
```

## 3. Create your two keys on your computer

**SSH key**, which lets your computer connect to the server. Skip this if you already have one.

```text
ssh-keygen -t ed25519
```

Press Enter to accept the suggested file. If you set a passphrase, add the key to `ssh-agent`, because Skavur cannot stop to ask for it.

**Approval key**, which signs the scripts you approve:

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

## 4. Install Skavur on the server

Sign in to your server and run:

```bash
case "$(uname -m)" in x86_64) A=amd64 ;; aarch64) A=arm64 ;; esac
VERSION=v1.7.1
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

## 5. Add your keys to the server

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

## 6. Connect the two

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

## 7. Run your first script

Download [`first-audit.sh`](https://github.com/jeulate90/skavur-releases/blob/main/first-audit.sh) with the download button on that page. Then, from your Downloads folder, preview it and run that exact file by name:

```text
skavur preview audit first-audit.sh
skavur audit first-audit.sh
```

Naming the file runs that script, not whatever you downloaded last. That is the habit to keep for build and emergency runs, which change the server as root.

It reads the disk and memory on your server and changes nothing.

**Check:** at the end you see `RESULT OK (receipt verified)`. You are ready to build.

## 8. Every day

Give [`SKAVUR_AI_RULES.md`](https://github.com/jeulate90/skavur-releases/blob/main/SKAVUR_AI_RULES.md) to your AI and say what you want to build. Download the script it makes, then run the command it gives you.

**Remember: Skavur runs the last script you downloaded, and the command is your approval.** It starts straight away. For build and emergency, preview first and add the filename to run that exact file.

```text
skavur preview build   read the script, run nothing
skavur audit           look only, change nothing
skavur build           make one change, as root
skavur emergency       repair something broken, as root
skavur doctor          check the connection
skavur history         your last 20 runs
```

To run a specific file, add its path. The result is copied to your clipboard, ready to paste back to your AI.

Run Skavur commands yourself. Any person or program that can use the terminal on your computer can approve scripts, so do not give an AI control of that terminal.

## If something goes wrong

| You see | Do this |
|---|---|
| `REFUSED - Skavur only speaks Tailnet` | Use the server's `.ts.net` name or `100.x` address |
| `REFUSED - cannot pin runner receipt key` | Do step 6 again, starting with `ssh`. If that asks for a password, check the SSH key in step 5 |
| `approval signature invalid` | Check the approval key in step 5. Also check that the clocks on both machines are right |
| `MISSING tailscale` in doctor | The `tailscale` command is not available in your terminal. On a Mac, turn on its command line tool in the Tailscale app |
| `VERSION DRIFT` | Your computer and server have different versions. Update both |
| `this script says it is for ...` | Your last download is for another command, or it is the wrong file. Use the command your AI gave you, or download the right script |
| `Windows line endings` | Ask your AI to save the script again with Linux line endings (LF) |
| `already ran` | Download the new script first, or add the filename to repeat the old one |
| `the download ... is not finished` | Your browser is holding the file. Choose to keep it |
| No output | On the server, run `systemctl status skavur` |

## Update

Update your computer with step 2. On the server, keep a copy of the old version, repeat the first part of step 4, then restart:

```bash
sudo cp /usr/local/bin/skavur /root/skavur.old    # before step 4
sudo systemctl restart skavur                     # after step 4
```

Your keys and pairing stay. To go back, copy the old file over the new one and restart again.

## Back up

Include these in your server backup. Without them you have to pair again:

```text
/etc/skavur/    /var/lib/skavur/    /var/log/skavur/    /home/skavur-drop/
```

Scripts keep their own backups in `/var/lib/skavur-runs/`.

## Remove Skavur from the server

```bash
sudo systemctl disable --now skavur
sudo rm /etc/systemd/system/skavur.service /usr/local/bin/skavur
sudo systemctl daemon-reload
```

This keeps your keys, logs and backups. Delete the folders listed above only when you are sure you no longer need them.

## Optional: limit what can connect

By default, every device in your Tailscale network can reach every other one. In the Tailscale admin console you can allow only your computer to reach the server, on port 22. A new rule limits nothing until you also remove the default rule that allows everything, so check your other devices first.
