# 🎓 Skavur Academy

Build it together. You decide, AI writes, your server proves it.

Free video-first path from zero computer knowledge to a first Skavur project. Plain English, practical steps on screen, no paid subscription required for the lessons below. Skip any lesson whose completion test you can already pass. Use a disposable virtual machine or spare computer for server practice; never practise destructive commands on a machine holding the only copy of important files.

**Safety rules for every lesson:** never share a private key, password, token or recovery code with an AI or another person; do not open router ports for these lessons; verify downloads by checksum where one is published; a backup is not proven until a restore test works.

## 💻 Module 1 — Your computer

### 🖥️ 1. What a computer is
- **Objective:** name the main parts, operating system, applications, files and internet connection.
- **Video:** [Computer Basics for Absolute Beginners — freeCodeCamp](https://www.youtube.com/embed/y2kg3MOk1sY) — about 1 hour.
- **Written reference:** [freeCodeCamp course notes](https://www.freecodecamp.org/news/computer-basics-beginners)
- **Exercise:** identify your operating system, storage size, memory size and Downloads folder.
- **Complete when:** you can explain the difference between an application, a file and a folder without looking it up.

### 📁 2. Files, folders and Downloads
- **Objective:** create, rename, copy, move, find and delete files; see full filenames and extensions.
- **Video:** [How to Organize Files and Folders in Windows for Beginners — LearnFree/GCFGlobal](https://www.youtube.com/watch?v=BY1y_RQxIdg) — short beginner video; exact duration not stated by the checked source.
- **Written reference:** [Organising Your Files and Folders](https://islandclass.org/2026/10/17/organising-your-files-and-folders/)
- **Exercise:** make `Downloads/skavur-practice`, put a text file in it, rename it, copy it, then delete the copy.
- **Complete when:** you can find the newest file in Downloads and state its full name and extension.

### 🛡️ 3. Security basics
- **Objective:** use long unique passwords, a password manager, multi-factor authentication, updates and phishing checks.
- **Video:** [The 7 Levels of Cybersecurity — Cloud Explainers](https://cloudexplainers.com/the-7-levels-of-cybersecurity/) — 12 minutes stated by source.
- **Written reference:** [CISA Secure Our World](https://www.cisa.gov/secure-our-world-archive)
- **Exercise:** turn on multi-factor authentication for your email account first.
- **Complete when:** email has a unique password and a second factor, and you can name three phishing warning signs.

## ⌨️ Module 2 — Terminal confidence

### ▶️ 4. Command line basics
- **Objective:** know where you are, list files, move between folders, create and read small files.
- **Video:** [Command Line Basics for Beginners — freeCodeCamp](https://www.youtube-nocookie.com/embed/mABpAI-pCw0) — 45 minutes 19 seconds stated by source.
- **Written reference:** [Command Line Basics course guide](https://readcast.dev/courses/command-line-basics-beginners-full-freecodecamp/)
- **Exercise:** in a practice folder, run `pwd`, `ls`, `mkdir demo`, `cd demo`, create `hello.txt`, read it back.
- **Complete when:** you can move up one folder and prove your current location with a command.

### 🪟 5. PowerShell on Windows
- **Objective:** open PowerShell, run a command, get help and move to Downloads. Mac/Linux learners may skip.
- **Video:** [PowerShell for Beginners — Microsoft Learn](https://learn.microsoft.com/en-us/shows/mvp-windows-and-devices-for-it/powershell-beginners) — duration not stated by checked source; older Microsoft material, concepts still basic.
- **Written reference:** [Microsoft PowerShell learning resources](https://learn.microsoft.com/en-us/powershell/scripting/learn/more-powershell-learning)
- **Exercise:** run `cd $HOME\Downloads`, then `Get-Location` and `Get-ChildItem`.
- **Complete when:** PowerShell shows your Downloads path and lists its files.

### ✅ 6. Verify a download with SHA-256
- **Objective:** understand a checksum as a file fingerprint and compare it before installing.
- **Video:** [How to Verify ANY Download with SHA-256 — Curtis Computing](https://www.youtube.com/watch?v=Gs1BuumDiLw) — chapters end after 3:04; about 3–4 minutes.
- **Written reference:** none required.
- **Exercise:** hash a harmless downloaded file on Windows with `Get-FileHash`, or Linux/macOS with `sha256sum`/`shasum -a 256`.
- **Complete when:** you can say what a match proves and what it does not prove. A match proves sameness to the published file, not that the software is safe.

## 🐧 Module 3 — Linux server foundations

### 🧭 7. Linux essentials
- **Objective:** navigate Linux, manage files and links, search text and recognise common folders.
- **Video:** [Linux Crash Course with Labs — freeCodeCamp](https://www.youtube.com/embed/6WatcfENsOU) — about 2 hours.
- **Written reference:** [freeCodeCamp Linux crash course notes](https://www.freecodecamp.org/news/free-linux-crash-course-with-labs)
- **Exercise:** complete the file and directory labs in a disposable Linux machine.
- **Complete when:** you can create, copy, move, rename and remove practice files without a graphical file manager.

### 🔐 8. Permissions and ownership
- **Objective:** read `rwx`, use `chmod`, understand owner/group/others and why `chmod 777` is unsafe.
- **Video:** [Linux file permissions for beginners — CK The DevOps Guy](https://www.youtube-nocookie.com/embed/3FOBmiydtE8) — duration not stated by checked source.
- **Written reference:** [Linux file permissions guide](https://ckthedevopsguy.com/blog/lxperms/)
- **Exercise:** make a practice script executable for its owner; make a practice secret file `600`; inspect both with `ls -l`.
- **Complete when:** you can explain `644`, `755`, `600` and `700` in plain words.

### 📜 9. Bash scripts and exit codes
- **Objective:** read a small script, use variables and conditions, understand success versus failure exit codes.
- **Video:** [Bash Scripting Tutorial for Beginners — freeCodeCamp](https://www.youtube.com/embed/tK9Oc6AEnR4) — about 1 hour.
- **Written reference:** [freeCodeCamp Bash scripting notes](https://www.freecodecamp.org/news/learn-bash-scripting-tutorial/)
- **Exercise:** write a script that prints hostname and date, exits `0` on success, then change a copy to exit `1` and observe the difference.
- **Complete when:** you can point to the exact line that makes a script fail honestly instead of printing success anyway.

### 💿 10. Install Ubuntu Server safely
- **Objective:** install Ubuntu Server in a disposable VM or spare machine, create a normal user and enable OpenSSH.
- **Video:** [How to Install Ubuntu Server Step by Step](https://www.youtube.com/watch?v=-TXBlcUvza0) — chapters end after 5:45; short install walkthrough.
- **Written reference:** [Official Ubuntu Server install tutorial](https://ubuntu.com/tutorials/install-ubuntu-server)
- **Exercise:** install in a VM, snapshot/checkpoint the clean state, log in once at the console.
- **Complete when:** the server reboots to a login prompt and you know its username and hostname. Stop before disk changes if the target disk is uncertain.

### ⚙️ 11. Services with systemd
- **Objective:** check whether a service is running now and whether it starts at boot; start, stop, restart and read status.
- **Video:** [systemd: Using the systemctl command — Learn Linux TV](https://www.learnlinux.tv/linux-essentials-systemd-using-the-systemctl-command/) — chapters run past 23:48; about 25 minutes.
- **Written reference:** same page, written summary under the video.
- **Exercise:** run `systemctl status ssh` on Ubuntu/Debian or `systemctl status sshd` where that is the unit name; identify active and enabled state.
- **Complete when:** you can explain why “started” and “enabled” are different.

## 🌐 Module 4 — Reach your server safely

### 🔌 12. Networking in plain English
- **Objective:** understand IP address, DNS name, port, private versus public address, firewall and NAT.
- **Video:** [Every Networking Concept Explained — TechWorld with Nana](https://youtubetotranscript.com/transcript?v=xj_GjnD4uyI) — about 20 minutes; chapters run to 21:20 recap.
- **Written reference:** [Networking Basics guide](https://www.techworld-with-nana.com/guides/networking-concepts-explained)
- **Exercise:** find your computer's private IP address and explain why it is not automatically reachable from the internet.
- **Complete when:** you can explain address, name and port using a building, street name and room number analogy or your own words.

### 🕸️ 13. Tailscale private network
- **Objective:** add your computer and server to one tailnet and reach the server privately without router port forwarding.
- **Video:** [How to get started with Tailscale in under 10 minutes — Tailscale](https://www.youtube-nocookie.com/embed/sPdvyR7bLqI?enablejsapi=1) — under 10 minutes by title.
- **Written reference:** [Tailscale YouTube channel](https://www.youtube.com/channel/UCcdv38QxPjSMqbt5ffLhJLA)
- **Exercise:** install Tailscale on client and practice server, sign in to the same tailnet, confirm both appear in the admin console.
- **Complete when:** the client can reach the server's Tailscale address and no router port was opened.

### 🔑 14. SSH and keys
- **Objective:** connect with SSH, verify the host fingerprint, create a key pair, install only the public key and protect the private key.
- **Video:** [SSH for Beginners — Learn Linux TV](https://www.youtube.com/watch?v=YS5Zh7KExvE) — about 90 minutes; key sections start at 28:04.
- **Written reference:** [SSH for Beginners written summary](https://www.learnlinux.tv/ssh-for-beginners-everything-you-need-to-get-started/)
- **Exercise:** generate an Ed25519 key on your client, install the `.pub` key on the practice server, log in with it.
- **Complete when:** key login works, the private key never left your client, and you can explain public versus private key.

## 🛠️ Module 5 — Work like a builder

### 🌿 15. Git and GitHub
- **Objective:** save snapshots with commits, see changes, push to GitHub and pull updates without losing work.
- **Video:** [Git & GitHub Crash Course for Beginners — freeCodeCamp](https://www.youtube.com/embed/mAFoROnOfHs) — 81 minutes stated by source.
- **Written reference:** [freeCodeCamp Git and GitHub handbook](https://www.freecodecamp.org/news/learn-how-to-use-git-and-github-a-beginner-friendly-handbook)
- **Exercise:** create a practice repository, commit a README, change it, commit again and view the log.
- **Complete when:** you can show two commits and explain working folder, staging area and repository.

### 💾 16. Backups that can restore
- **Objective:** apply 3-2-1: three copies, two kinds of storage, one off-site; test a restore.
- **Video:** [How to back up your computer with the 3-2-1 backup rule](https://howtos.video/how-to/back-up-your-computer-with-the-3-2-1-backup-rule) — duration not stated by checked source.
- **Written reference:** same page, step list and restore check.
- **Exercise:** copy a practice folder to a second location, delete the practice original copy, restore it and open a file.
- **Complete when:** a real restore worked. “Backup job ran” alone is not completion.

### 💬 17. Prompting an AI clearly
- **Objective:** give persona, task, context and format; iterate instead of accepting the first answer.
- **Video:** [Prompting like a Pro with Google Workspace — Google Skills](https://www.skills.google/course_templates/1365) — 10 minutes stated by source.
- **Written reference:** same course page.
- **Exercise:** ask an AI for a read-only server check script. Require: purpose, exact files/commands, expected output, failure behaviour, no secrets, no changes.
- **Complete when:** the request names the goal, limits, output format and how success will be proven.

### 🔍 18. Review an AI-written script
- **Objective:** read before running: lane, target paths, downloads, deletions, network calls, privileges and rollback.
- **Video:** reuse [Bash Scripting Tutorial for Beginners — freeCodeCamp](https://www.youtube.com/embed/tK9Oc6AEnR4), especially variables, conditions and exit codes — about 1 hour total.
- **Written reference:** [What Are Scripts and How Do They Work? — freeCodeCamp](https://www.freecodecamp.org/news/what-are-scripts-and-how-do-they-work)
- **Exercise:** mark every line in a practice script as read-only, writes a file, deletes, uses network, or needs root.
- **Complete when:** you can reject a script whose purpose, target or undo path is unclear.

## 🐦‍⬛ Module 6 — First Skavur project

> Publication note: Skavur's own lesson videos still need recording. Do not publish this module as video-complete until those links exist and are checked. The written steps below use the public releases repository.

### 📥 19. Install Skavur and verify the download
- **Objective:** install the client from the public release channel and prove the version.
- **Video:** to be recorded by Skavur; interim checksum lesson is Lesson 6.
- **Written reference:** [Skavur releases and installers](https://github.com/jeulate90/skavur-releases)
- **Exercise:** install on your client, run `skavur version`, record the version shown.
- **Complete when:** the command runs from a fresh terminal and the version matches the release you intended.

### 🩺 20. Pair client and server, run doctor
- **Objective:** connect the client to your Linux server over Tailscale/SSH and prove both ends agree.
- **Video:** to be recorded by Skavur; interim SSH and Tailscale lessons are Lessons 13–14.
- **Written reference:** `INSTALL.md` in [Skavur releases](https://github.com/jeulate90/skavur-releases)
- **Exercise:** follow the install guide's pairing steps, check the SSH host fingerprint once, then run `skavur doctor`.
- **Complete when:** doctor reports OK, or every reported gap is named and understood. Do not continue on a guessed pairing.

### 🧾 21. First audit and signed receipt
- **Objective:** run a harmless read-only audit and understand the signed receipt as proof.
- **Video:** to be recorded by Skavur.
- **Written reference:** `first-audit.sh` and `INSTALL.md` in [Skavur releases](https://github.com/jeulate90/skavur-releases)
- **Exercise:** from Downloads, run the named first-audit file explicitly: `skavur audit first-audit.sh`.
- **Complete when:** result is OK with receipt verified, and you can find the saved evidence. A printed OK without a verified receipt is not completion.

### 🚀 22. First build project with AI
- **Objective:** complete one small, reversible build: AI writes the script, you approve it, your server proves it.
- **Video:** to be recorded by Skavur; interim prompting and script-review lessons are Lessons 17–18.
- **Written reference:** `SKAVUR_AI_RULES.md` in [Skavur releases](https://github.com/jeulate90/skavur-releases)
- **Exercise:** give the rules file to any AI and ask for one bounded build that creates a harmless proof file or tiny command, with backup/undo and honest failure. Review it, run it through the build lane, keep the receipt.
- **Complete when:** the change exists on the server, the receipt verifies, and you can undo the change or restore the prior state.

## 🎓 Graduation test

Without help, on a practice server: install or update Skavur, pair, doctor OK, run a named audit, run one bounded build, show both verified receipts, and restore or undo the build. If any step fails, the failure message and evidence should tell you where to look next. That is the Academy standard: not watching videos, proving the work.
