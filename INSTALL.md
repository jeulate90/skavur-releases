# Set up Skavur

Allow about half an hour the first time. Do the steps in order. Each one ends with what you should see.

**Use a spare server or virtual machine first.** Skavur is in beta, and build scripts run as root.

## 1. What you need

- A Linux server with systemd, such as Ubuntu or Debian, and an account on it that can use `sudo`
- A Windows, Mac or Linux computer with OpenSSH client tools (`ssh` and `scp`) available in the terminal
- A free [Tailscale](https://tailscale.com) account, with Tailscale installed and signed in on both machines

The documented paired workflow connects over Tailscale, a private network between your devices. Skavur opens no public ports, but it does not change exposure of other server services. Restrict which devices can reach SSH using your Tailnet policy (see the last section).

**Check:** run `tailscale status` on your computer. Your server is in the list. Note its name, such as `myserver.tail1234.ts.net`, or its `100.x` address.

## 2. Install Skavur on your computer

The public 1.7.1 install commands require its release assets to have been published. Review the installer from a trusted source before running it; its binary checksum check does not authenticate the installer itself.

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.ps1 | iex
```

Mac or Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/jeulate90/skavur-releases/main/install.sh | sh
```

Open a new terminal window afterwards.

**Check:** `skavur version` prints a version number.

If a Mac or Linux computer says `command not found`, add the installer directory to your shell's PATH once, then open a new terminal. The example is for zsh; for bash, use `~/.bashrc` instead. Do not append the same line repeatedly:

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
(
  set -eu
  case "$(uname -m)" in
    x86_64) A=amd64 ;;
    aarch64) A=arm64 ;;
    *) echo "Unsupported server architecture"; exit 1 ;;
  esac
  U=https://github.com/jeulate90/skavur-releases/releases/latest/download
  TMP="$(mktemp -d)"
  trap 'rm -rf -- "$TMP"' EXIT
  cd "$TMP"
  curl -fsSLO "$U/skavur-linux-$A"
  curl -fsSLO "$U/SHA256SUMS"
  grep " skavur-linux-$A\$" SHA256SUMS > candidate.sha256
  sha256sum -c candidate.sha256
  chmod +x "skavur-linux-$A"
  "./skavur-linux-$A" version
  sudo install -m 0755 "skavur-linux-$A" /usr/local/bin/skavur
)
```

**Check:** it prints the expected checksum OK and candidate version, and the command finishes without error. If verification or installation fails, stop and inspect before continuing. On an update, keep the previous version as described below.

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

Download [`first-audit.sh`](https://github.com/jeulate90/skavur-releases/blob/main/first-audit.sh) with the download button on that page. Use its explicit path so another download cannot be selected by mistake. If your browser saved it elsewhere or renamed it, use that actual path.

Windows (PowerShell):

```powershell
skavur audit "$HOME\Downloads\first-audit.sh"
```

Mac or Linux:

```bash
skavur audit ~/Downloads/first-audit.sh
```

It reads the disk and memory on your server and changes nothing.

**Check:** the run identifies `first-audit.sh`, the script reports `SCRIPT RAN CORRECTLY - disk space and memory checked`, and the client reports `RESULT OK (receipt verified)`. Those prove this first audit, not the safety of a future build.

## 8. Every day

Give [`SKAVUR_AI_RULES.md`](https://github.com/jeulate90/skavur-releases/blob/main/SKAVUR_AI_RULES.md) to your AI and say what you want to build. Download the script it makes, then run the command it gives you.

**Without an explicit filename, Skavur selects the newest eligible script in Downloads by modification time. The command is your approval.** It starts straight away. For an exact reviewed script, preview and run the same named file.

```text
skavur preview build   read the script, run nothing
skavur audit           look only, change nothing
skavur build           make one change, as root
skavur emergency       repair something broken, as root
skavur doctor          check the connection
skavur history         your last 20 runs
```

To run a specific file, add its path. After a verified paired run, Skavur prints a copy block and attempts to copy it to your clipboard. If you see `CLIPBOARD OK`, paste it; otherwise copy the printed block manually. Linux clipboard copying needs a working desktop clipboard tool. Inspect the content for sensitive information before sharing it with an AI; keep the original receipt securely.

Run Skavur approval commands yourself. Any person or program that can use the approval terminal and key can approve scripts, so do not give an AI control of that terminal or the key. For building, reviewing, Git branches, PRs and proving the server matches your repository, follow [the Skavur Method](SKAVUR_METHOD.md).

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

Update your computer and server to the same intended release. Do not update during a job. On the server, keep a copy of the old version first, repeat the download/verification part of step 4, then restart:

```bash
sudo cp /usr/local/bin/skavur /root/skavur.old    # before step 4
sudo systemctl restart skavur                     # after step 4
```

Your keys and pairing stay. Verify both versions, run doctor and a harmless named audit. To go back, restore the previous server and client binaries together, restart the server service, and verify again.

## Back up

Include these in your server backup. Without them you have to pair again:

```text
/etc/skavur/    /var/lib/skavur/    /var/log/skavur/    /home/skavur-drop/
```

Scripts keep their own backups in `/var/lib/skavur-runs/`; include that directory and the actual application/data backups in your recovery plan. Protect backups with the same care as the original data. Back up the operator's `~/.config/skavur/` and SSH keys securely too, not in Git or a shared AI chat. Test recovery on a disposable machine.

## Remove Skavur from the server

```bash
sudo systemctl disable --now skavur
sudo rm /etc/systemd/system/skavur.service /usr/local/bin/skavur
sudo systemctl daemon-reload
```

This keeps your keys, logs and backups. Delete the folders listed above only when you are sure you no longer need them.

## Recommended: limit what can connect

By default, every device in your Tailscale network can reach every other one. In the Tailscale admin console you can allow only your computer to reach the server, on port 22. A new rule limits nothing until you also remove the default rule that allows everything, so check your other devices first.
