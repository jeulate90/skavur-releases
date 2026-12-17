# 🎓 Skavur Academy

Build it together. You decide, AI writes, your server proves it.

A free, video-first learning path from zero computer knowledge to a first Skavur project, followed by practical exercises and guided projects. Plain English, practical steps on screen. Use the written references and exercises alongside the lessons. Skip any lesson whose completion test you can already pass. Use a disposable virtual machine or spare computer for server practice; never practise destructive commands on a machine holding the only copy of important files.

**Safety rules for every lesson:** never share a private key, password, token or recovery code with an AI or another person; do not open router ports for these lessons; verify downloads by checksum where one is published; a backup is not proven until a restore test works.

## 💻 Module 1 — Your computer

### 🖥️ 1. What a computer is
- **Objective:** name the main parts, operating system, applications, files and internet connection.
- **Video:** [Computer Basics for Absolute Beginners — freeCodeCamp](https://www.youtube.com/watch?v=y2kg3MOk1sY) — about 55 minutes.
- **Written reference:** [freeCodeCamp course notes](https://www.freecodecamp.org/news/computer-basics-beginners)
- **Exercise:** identify your operating system, storage size, memory size and Downloads folder.
- **Complete when:** you can explain the difference between an application, a file and a folder without looking it up.

### 📁 2. Files, folders and Downloads
- **Objective:** create, rename, copy, move, find and delete files; see full filenames and extensions.
- **Video:** [How to Organize Files and Folders in Windows for Beginners — LearnFree/GCFGlobal](https://www.youtube.com/watch?v=BY1y_RQxIdg) — short beginner video.
- **Written reference:** [GCFGlobal: Working with Files](https://edu.gcfglobal.org/en/windowsbasics/working-with-files/1/)
- **Exercise:** make `Downloads/skavur-practice`, put a text file in it, rename it, copy it, then delete the copy.
- **Complete when:** you can find the newest file in Downloads and state its full name and extension.

### 🛡️ 3. Security basics
- **Objective:** use long unique passwords, a password manager, multi-factor authentication, updates and phishing checks.
- **Video:** [The 7 Levels of Cybersecurity — Cloud Explainers](https://cloudexplainers.com/the-7-levels-of-cybersecurity/) — about 12 minutes.
- **Written reference:** [CISA Secure Our World](https://www.cisa.gov/secure-our-world-archive)
- **Exercise:** turn on multi-factor authentication for your email account first.
- **Complete when:** email has a unique password and a second factor, and you can name three phishing warning signs.

## ⌨️ Module 2 — Terminal confidence

### ▶️ 4. Command line basics
- **Objective:** know where you are, list files, move between folders, create and read small files.
- **Video:** [Command Line Basics for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=mABpAI-pCw0) — about 45 minutes.
- **Written reference:** [freeCodeCamp Command Line Basics](https://www.freecodecamp.org/news/command-line-basics-for-beginners)
- **Exercise:** in a practice folder, run `pwd`, `ls`, `mkdir demo`, `cd demo`, create `hello.txt`, read it back.
- **Complete when:** you can move up one folder and prove your current location with a command.

### 🪟 5. PowerShell on Windows
- **Objective:** open PowerShell, run a command, get help and move to Downloads. Mac/Linux learners may skip.
- **Video:** [PowerShell for Beginners — Microsoft Learn](https://learn.microsoft.com/en-us/shows/mvp-windows-and-devices-for-it/powershell-beginners) — about 28 minutes.
- **Written reference:** [Microsoft PowerShell learning resources](https://learn.microsoft.com/en-us/powershell/scripting/learn/more-powershell-learning)
- **Exercise:** run `cd $HOME\Downloads`, then `Get-Location` and `Get-ChildItem`.
- **Complete when:** PowerShell shows your Downloads path and lists its files.

### ✅ 6. Verify a download with SHA-256
- **Objective:** understand a checksum as a file fingerprint and compare it before installing.
- **Video:** [How to Verify ANY Download with SHA-256 — Curtis Computing](https://www.youtube.com/watch?v=Gs1BuumDiLw) — about 3 minutes 26 seconds.
- **Written reference:** [Microsoft Get-FileHash](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-filehash); Linux and Mac learners can also use the checksum commands in the [Skavur README](https://github.com/jeulate90/skavur-releases).
- **Exercise:** hash a harmless downloaded file on Windows with `Get-FileHash`, or Linux/macOS with `sha256sum`/`shasum -a 256`.
- **Complete when:** you can say what a match proves and what it does not prove. A match proves sameness to the published file, not that the software is safe.

## 🐧 Module 3 — Linux server foundations

### 🧭 7. Linux essentials
- **Objective:** navigate Linux, manage files and links, search text and recognise common folders.
- **Video:** [Linux Crash Course with Labs — freeCodeCamp](https://www.youtube.com/watch?v=6WatcfENsOU) — about 2 hours.
- **Written reference:** [freeCodeCamp Linux crash course notes](https://www.freecodecamp.org/news/free-linux-crash-course-with-labs)
- **Exercise:** complete the file and directory labs in a disposable Linux machine.
- **Complete when:** you can create, copy, move, rename and remove practice files without a graphical file manager.

### 🔐 8. Permissions and ownership
- **Objective:** read `rwx`, use `chmod`, understand owner/group/others and why `chmod 777` is unsafe.
- **Video:** [Linux file permissions for beginners — CK The DevOps Guy](https://www.youtube.com/watch?v=3FOBmiydtE8) — about 14 minutes.
- **Written reference:** [Linux file permissions guide](https://ckthedevopsguy.com/blog/lxperms/)
- **Exercise:** make a practice script executable for its owner; make a practice secret file `600`; inspect both with `ls -l`.
- **Complete when:** you can explain `644`, `755`, `600` and `700` in plain words.

### 📜 9. Bash scripts and exit codes
- **Objective:** read a small script, use variables and conditions, understand success versus failure exit codes.
- **Video:** [Bash Scripting Tutorial for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=tK9Oc6AEnR4) — about 1 hour.
- **Written reference:** [freeCodeCamp Bash scripting notes](https://www.freecodecamp.org/news/learn-bash-scripting-tutorial/)
- **Exercise:** write a script that prints hostname and date, exits `0` on success, then change a copy to exit `1` and observe the difference.
- **Complete when:** you can point to the exact line that makes a script fail honestly instead of printing success anyway.

### 💿 10. Install Ubuntu Server safely
- **Objective:** install Ubuntu Server in a disposable VM or spare machine, create a normal user and enable OpenSSH.
- **Video:** [How to Install Ubuntu Server Step by Step](https://www.youtube.com/watch?v=-TXBlcUvza0) — about 6 minutes.
- **Written reference:** [Official Ubuntu Server install tutorial](https://ubuntu.com/tutorials/install-ubuntu-server)
- **Before installing:** create a virtual machine (VM), a separate pretend computer inside your real one. Pick a tool supported by your host: [Hyper-V setup on supported Windows editions](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/install-hyper-v) and [create a VM](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/quick-start/quick-create-virtual-machine), or [UTM on macOS](https://docs.getutm.app/guides/ubuntu/). On another host, use a supported local hypervisor or a spare machine. Download the Ubuntu Server ISO for the VM's architecture from Ubuntu, not an unknown download site. Follow the platform's guide to attach the ISO and boot the VM. Never select your host computer's real disk. If unsure, stop and ask for help.
- **Exercise:** install in the VM, snapshot/checkpoint the clean state, log in once at the console. Do not expose a public port.
- **Complete when:** the server reboots to a login prompt and you know its username and hostname. Stop before disk changes if the target disk is uncertain.

### ⚙️ 11. Services with systemd
- **Objective:** check whether a service is running now and whether it starts at boot; start, stop, restart and read status.
- **Video:** [systemd: Using the systemctl command — Learn Linux TV](https://www.youtube.com/watch?v=5JVBpXiYMKo) — about 25 minutes.
- **Written reference:** [Learn Linux TV lesson notes](https://www.learnlinux.tv/linux-essentials-systemd-using-the-systemctl-command/).
- **Exercise:** run `systemctl status ssh` on Ubuntu/Debian or `systemctl status sshd` where that is the unit name; identify active and enabled state.
- **Complete when:** you can explain why “started” and “enabled” are different.

## 🌐 Module 4 — Reach your server safely

### 🔌 12. Networking in plain English
- **Objective:** understand IP address, DNS name, port, private versus public address, firewall and NAT.
- **Video:** [Every Networking Concept Explained — TechWorld with Nana](https://www.youtube.com/watch?v=xj_GjnD4uyI) — about 20 minutes.
- **Written reference:** [Networking Basics guide](https://www.techworld-with-nana.com/guides/networking-concepts-explained)
- **Exercise:** find your computer's private IP address and explain why it is not automatically reachable from the internet.
- **Complete when:** you can explain address, name and port using a building, street name and room number analogy or your own words.

### 🕸️ 13. Tailscale private network
- **Objective:** add your computer and server to one tailnet and reach the server privately without router port forwarding.
- **Video:** [How to get started with Tailscale in under 10 minutes — Tailscale](https://www.youtube.com/watch?v=sPdvyR7bLqI) — about 9 minutes 33 seconds.
- **Written reference:** [Tailscale quickstart](https://tailscale.com/docs/how-to/quickstart)
- **Exercise:** install Tailscale on client and practice server, sign in to the same tailnet, confirm both appear in the admin console.
- **Complete when:** the client can reach the server's Tailscale address and no router port was opened.

### 🔑 14. SSH and keys
- **Objective:** connect with SSH, verify the host fingerprint, create a key pair, install only the public key and protect the private key.
- **Video:** [SSH for Beginners — Learn Linux TV](https://www.youtube.com/watch?v=YS5Zh7KExvE) — about 90 minutes; key sections start at 28:04.
- **Written reference:** [SSH for Beginners written summary](https://www.learnlinux.tv/ssh-for-beginners-everything-you-need-to-get-started/)
- **Exercise:** generate an Ed25519 key on your client, install the `.pub` key on the practice server, log in with it.
- **Complete when:** key login works, the private key never left your client, and you can explain public versus private key.

## 🛠️ Module 5 — Work like a builder

Read [The Skavur Method](SKAVUR_METHOD.md) alongside these lessons. It explains how a human, builder, reviewer and independent auditor work together with one authoritative repository.

### 🌿 15. Git and GitHub
- **Objective:** understand one authoritative repository, branches, commits, pushes, pull requests, review and the specific revision deployed to a server.
- **Video:** [Git & GitHub Crash Course for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=mAFoROnOfHs) — about 81 minutes.
- **Written reference:** [freeCodeCamp Git and GitHub handbook](https://www.freecodecamp.org/news/learn-how-to-use-git-and-github-a-beginner-friendly-handbook)
- **Exercise:** create one private practice repository, commit a README and ignore rules, make a working branch, change the README, commit and push that branch, then open a PR. Ask a second AI or person to review the exact commit. Approve/merge it only after review. Clone or update a separate staging checkout on your practice server to that approved revision; compare HEAD and tracked files using the [method's parity checks](SKAVUR_METHOD.md#server-parity-the-repo-and-server-must-agree). Do not copy secrets or runtime data.
- **Complete when:** you can explain a repository, working directory, branch, commit and PR; show the reviewed integration commit and prove that the practice server's managed checkout matches it. An unreviewed branch is not a deployment.

### 💾 16. Backups that can restore
- **Objective:** apply 3-2-1: three copies, two kinds of storage, one off-site; test a restore.
- **Video:** [How to backup your computer the 3-2-1 way](https://www.youtube.com/watch?v=yIe4r6mBxz8) — about 5 minutes 25 seconds.
- **Written reference:** [3-2-1 backup exercise and restore check](https://howtos.video/how-to/back-up-your-computer-with-the-3-2-1-backup-rule).
- **Exercise:** copy a practice folder to a second location, delete the practice original copy, restore it and open a file.
- **Complete when:** a real restore worked. “Backup job ran” alone is not completion.

### 💬 17. Prompting an AI clearly
- **Objective:** give persona, task, context and format; iterate instead of accepting the first answer.
- **Video:** [Understanding Prompt Engineering Fundamentals — Microsoft Learn](https://learn.microsoft.com/en-us/shows/generative-ai-for-beginners/understanding-prompt-engineering-fundamentals-generative-ai-for-beginners) — about 23 minutes.
- **Written reference:** [Introduction to prompt engineering](https://learn.microsoft.com/en-us/azure/ai-services/openai/concepts/prompt-engineering). Apply the goal, context, constraints and desired output in the exercise below using any AI you already have; no API account is needed for this exercise.
- **Exercise:** ask one AI for a read-only server check script. Require: purpose, exact files/commands, expected output, failure behaviour, no secrets, no changes. Prepare a project card and give it and the rules to a different AI. Ask it to check the plan without changing anything, using the role prompts in [the method](SKAVUR_METHOD.md).
- **Complete when:** the request names the goal, limits, output format and proof, and a different AI can continue from the card without needing the full conversation.

### 🔍 18. Review an AI-written script
- **Objective:** read before running: lane, target paths, downloads, deletions, network calls, privileges and rollback.
- **Video:** reuse [Bash Scripting Tutorial for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=tK9Oc6AEnR4), especially variables, conditions and exit codes — about 1 hour total.
- **Written reference:** [What Are Scripts and How Do They Work? — freeCodeCamp](https://www.freecodecamp.org/news/what-are-scripts-and-how-do-they-work)
- **Exercise:** mark every line in a practice script as read-only, writes a file, deletes, uses network, or needs root.
- **Complete when:** you can reject a script whose purpose, target or undo path is unclear.

## 🐦‍⬛ Module 6 — First Skavur project

> Follow these hands-on projects in order using the official Skavur guides and a disposable VM.

### 📥 19. Install Skavur and verify the download
- **Objective:** install the client from the public release channel and prove the version.
- **Preparation:** revisit Lesson 6 to check downloaded files.
- **Written reference:** [Skavur releases and installers](https://github.com/jeulate90/skavur-releases)
- **Exercise:** install on your client, run `skavur version`, record the version shown.
- **Complete when:** the command runs from a fresh terminal and the version matches the release you intended.

### 🩺 20. Pair client and server, run doctor
- **Objective:** connect the client to your Linux server over Tailscale/SSH and prove both ends agree.
- **Preparation:** complete the Tailscale and SSH exercises in Lessons 13–14.
- **Written reference:** `INSTALL.md` in [Skavur releases](https://github.com/jeulate90/skavur-releases)
- **Exercise:** follow the install guide's pairing steps, check the SSH host fingerprint once, then run `skavur doctor`.
- **Complete when:** doctor reports OK with the intended client/server versions and pairing. If it reports a gap, resolve and recheck before proceeding.

### 🧾 21. First audit and signed receipt
- **Objective:** run a harmless read-only audit and understand the signed receipt as proof.
- **Written reference:** `first-audit.sh` and `INSTALL.md` in [Skavur releases](https://github.com/jeulate90/skavur-releases)
- **Exercise:** from Downloads, run the named first-audit file explicitly: `skavur audit first-audit.sh`.
- **Complete when:** result is OK with receipt verified, and you can find the saved evidence. A printed OK without a verified receipt is not completion.

### 🚀 22. First build project with AI
- **Objective:** complete one small, reversible build: AI writes the script, you approve it, your server proves it.
- **Preparation:** complete the prompting and script-review exercises in Lessons 17–18.
- **Written reference:** `SKAVUR_AI_RULES.md` in [Skavur releases](https://github.com/jeulate90/skavur-releases)
- **Exercise:** use the practice repository from Lesson 15. Give the rules file and project card to a Builder AI and ask for a tiny version-controlled program plus a reversible deployment script. Push the change in a branch and open a PR, ask a different AI to review the exact commit, and merge only after approval. Preview and run the named Skavur build that stages the approved revision/artifact on the disposable server and makes one bounded change. Keep the receipt and run the parity/behaviour checks from [the method](SKAVUR_METHOD.md#server-parity-the-repo-and-server-must-agree).
- **Complete when:** the intended revision and managed files or artifact match on the practice server, the actual result works, the receipt verifies, and you can restore the prior state. Verify restoration as well.

## 🎓 Graduation test

Without help, on a practice server: install or update Skavur, pair, doctor OK, run a named audit, create or reuse one project repository, commit/push a bounded change on a branch, get it reviewed in a PR, approve/merge, deploy the exact approved revision through one bounded build, prove repo-to-server parity and running behaviour, show both verified receipts, and restore or undo the build. If any step fails, the failure message and evidence should tell you where to look next. That is the Academy standard: not watching videos, proving the work.
