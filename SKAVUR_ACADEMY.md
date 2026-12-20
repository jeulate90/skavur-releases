# 🎓 Skavur Academy

Build it together. You decide, AI writes, your server proves it.

A free path of 31 lessons from zero computer knowledge to your first Skavur project, in plain English.

**Week one project:** your own company landing page, live on the internet for free. [Jump to the website project](#-module-7--your-company-online) if you want to try it first. Each lesson has a short goal, something to watch or read, an exercise and a test. Most videos are made by other teachers and are free to watch. Module 6, the Skavur project module, is written steps for now, with support videos from earlier lessons where they help; Skavur's own videos for it are coming soon. Skip any lesson whose test you can already pass.

Practise on a spare computer or a virtual machine you can throw away, never on a machine that holds the only copy of important files.

**Safety rules for every lesson:** never share a private key, password, token or recovery code with an AI or another person; do not open router ports for these lessons; verify downloads by checksum where one is published; a backup is not proven until a restore test works.

## 💻 Module 1 — Your computer

### 🖥️ 1. What a computer is
- **Objective:** name the main parts, operating system, applications, files and internet connection.
- **Video:** [Computer Basics for Absolute Beginners — freeCodeCamp](https://www.youtube.com/watch?v=y2kg3MOk1sY) — about 1 hour.
- **Written reference:** [freeCodeCamp course notes](https://www.freecodecamp.org/news/computer-basics-beginners)
- **Exercise:** identify your operating system, storage size, memory size and Downloads folder.
- **Complete when:** you can explain the difference between an application, a file and a folder without looking it up.

### 📁 2. Files, folders and Downloads
- **Objective:** create, rename, copy, move, find and delete files; see full filenames and extensions.
- **Video:** [How to Organize Files and Folders in Windows for Beginners — LearnFree](https://www.youtube.com/watch?v=BY1y_RQxIdg) — short beginner video.
- **Written reference:** [File Explorer in Windows — Microsoft Support](https://support.microsoft.com/en-gb/windows/file-explorer-in-windows-ef370130-1cca-9dc5-e0df-2f7416fe1cb1)
- **Exercise:** make `Downloads/skavur-practice`, put a text file in it, rename it, copy it, then delete the copy.
- **Complete when:** you can find the newest file in Downloads and state its full name and extension.

### 🛡️ 3. Security basics
- **Objective:** use long unique passwords, a password manager, multi-factor authentication, updates and phishing checks.
- **Video:** [The 7 Levels of Cybersecurity — Cloud Explainers](https://www.youtube.com/watch?v=osWorSTbpB4) — about 12 minutes.
- **Written reference:** [Secure Yourself and Your Family — CISA](https://www.cisa.gov/secure-yourself-your-family)
- **Exercise:** turn on multi-factor authentication for your email account first.
- **Complete when:** email has a unique password and a second factor, and you can name three phishing warning signs.

## ⌨️ Module 2 — Terminal confidence

### ▶️ 4. Command line basics
- **Objective:** know where you are, list files, move between folders, create and read small files.
- **Video:** [Command Line Basics for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=mABpAI-pCw0) — about 45 minutes.
- **Written reference:** [The Linux command line for beginners — Ubuntu](https://ubuntu.com/os/docs/latest/tutorial/learn-the-command-line/the-linux-command-line-for-beginners)
- **Exercise:** in a practice folder, run `pwd`, `ls`, `mkdir demo`, `cd demo`, create `hello.txt`, read it back.
- **Complete when:** you can move up one folder and prove your current location with a command.

### 🪟 5. PowerShell on Windows
- **Objective:** open PowerShell, run a command, get help and move to Downloads. Mac/Linux learners may skip.
- **Video:** [PowerShell for Beginners — Microsoft Learn](https://learn.microsoft.com/en-us/shows/mvp-windows-and-devices-for-it/powershell-beginners) — from 2016, but the basics it teaches still apply.
- **Written reference:** [Microsoft PowerShell learning resources](https://learn.microsoft.com/en-us/powershell/scripting/learn/more-powershell-learning)
- **Exercise:** run `cd $HOME\Downloads`, then `Get-Location` and `Get-ChildItem`.
- **Complete when:** PowerShell shows your Downloads path and lists its files.

### ✅ 6. Verify a download with SHA-256
- **Objective:** understand a checksum as a file fingerprint and compare it before installing.
- **Video:** [How to Verify ANY Download with SHA-256 — Curtis Computing](https://www.youtube.com/watch?v=Gs1BuumDiLw) — about 4 minutes.
- **Written reference:** "Check a download yourself" in the [Skavur README](README.md).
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
- **Video:** [Linux file permissions for beginners — CK The DevOps Guy](https://www.youtube.com/watch?v=3FOBmiydtE8) — short beginner video.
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
- **Video:** [How to Install Ubuntu Server Step by Step — Techbytes](https://www.youtube.com/watch?v=-TXBlcUvza0) — about 6 minutes.
- **Written reference:** [Official Ubuntu Server install tutorial](https://ubuntu.com/server/docs/tutorial/basic-installation/)
- **Exercise:** install in a VM, snapshot/checkpoint the clean state, log in once at the console.
- **Complete when:** the server reboots to a login prompt and you know its username and hostname. Stop before disk changes if the target disk is uncertain.

### ⚙️ 11. Services with systemd
- **Objective:** check whether a service is running now and whether it starts at boot; start, stop, restart and read status.
- **Video:** [systemd: Using the systemctl command — Learn Linux TV](https://www.learnlinux.tv/linux-essentials-systemd-using-the-systemctl-command/) — about 25 minutes.
- **Written reference:** same page, written summary under the video.
- **Exercise:** run `systemctl status ssh` on Ubuntu/Debian or `systemctl status sshd` where that is the unit name; identify active and enabled state.
- **Complete when:** you can explain why “started” and “enabled” are different.

## 🌐 Module 4 — Reach your server safely

### 🔌 12. Networking in plain English
- **Objective:** understand IP address, DNS name, port, private versus public address, firewall and NAT.
- **Video:** [Every Networking Concept Explained — TechWorld with Nana](https://www.youtube.com/watch?v=xj_GjnD4uyI) — about 20 minutes. The cloud, Docker and Kubernetes parts near the end are optional.
- **Written reference:** [Networking Basics guide](https://www.techworld-with-nana.com/guides/networking-concepts-explained)
- **Exercise:** find your computer's private IP address and explain why it is not automatically reachable from the internet.
- **Complete when:** you can explain address, name and port using a building, street name and room number analogy or your own words.

### 🕸️ 13. Tailscale private network
- **Objective:** add your computer and server to one tailnet and reach the server privately without router port forwarding.
- **Video:** [How to get started with Tailscale in under 10 minutes — Tailscale](https://www.youtube.com/watch?v=sPdvyR7bLqI) — under 10 minutes.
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

### 🌿 15. Git and GitHub
- **Objective:** save snapshots with commits, see changes, push to GitHub and pull updates without losing work.
- **Video:** [Git & GitHub Crash Course for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=mAFoROnOfHs) — about 80 minutes.
- **Written reference:** [freeCodeCamp Git and GitHub handbook](https://www.freecodecamp.org/news/learn-how-to-use-git-and-github-a-beginner-friendly-handbook)
- **Exercise:** create a practice repository, commit a README, change it, commit again and view the log.
- **Complete when:** you can show two commits and explain working folder, staging area and repository.

**Part 2: Connect your AI to GitHub, safely**
- **Video:** rewatch the pull-request parts of [Git & GitHub Crash Course for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=mAFoROnOfHs).
- **Objective:** let your AI read and propose changes in your repository without giving it more power than its role needs.
- **Rules:**
  - Give access to selected repositories only, never all of them.
  - The auditor role gets read-only. Only the builder gets write.
  - The AI works on a branch and opens a pull request. It never pushes to main. The human merges; any exception is written in the project card.
  - Honest limit: on a free GitHub plan, branch protection does not work on private repositories. There, "never push to main" is a rule plus your review, not something GitHub enforces.
  - Turn on two-factor sign-in and keep the recovery codes offline, never in Downloads.
  - No secrets in any repository, ever, including old commits.
  - Review and remove access regularly in your GitHub settings.
- **Exercise:** connect your AI to one practice repository, have it open a pull request with a small change, review the diff yourself, merge it, then check which apps have access to your account.
- **Complete when:** you can show the pull request, say exactly which repositories your AI can reach, and remove its access if you want to.

### 💾 16. Backups that can restore
- **Objective:** apply 3-2-1: three copies, two kinds of storage, one off-site; test a restore.
- **Video:** [How to backup your computer the 3 2 1 way — Liron Segev](https://www.youtube.com/watch?v=yIe4r6mBxz8) — about 5 minutes.
- **Written reference:** [The 3-2-1 backup strategy — Backblaze](https://www.backblaze.com/blog/the-3-2-1-backup-strategy/)
- **Exercise:** copy a practice folder to a second location, delete the original practice folder, restore it from the copy and open a file.
- **Complete when:** a real restore worked. “Backup job ran” alone is not completion.

### 💬 17. Prompting an AI clearly
- **Objective:** give persona, task, context and format; iterate instead of accepting the first answer.
- **Video:** [Prompt Engineering Guide: From Beginner to Expert — Hostinger Academy](https://www.youtube.com/watch?v=riO3e-FBieA) — watch the task, context, persona and format parts; skip the product promotion near the end.
- **Written reference:** the prompting guide for whichever AI you use, checked against the exercise rules below.
- **Exercise:** ask an AI for a read-only server check script. Require: purpose, exact files/commands, expected output, failure behaviour, no secrets, no changes.
- **Complete when:** the request names the goal, limits, output format and how success will be proven.

### 🔍 18. Review an AI-written script
- **Objective:** read before running: lane, target paths, downloads, deletions, network calls, privileges and rollback.
- **Video:** [Bash Scripting Tutorial for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=tK9Oc6AEnR4) — rewatch the parts on variables, conditions and exit codes from lesson 9.
- **Written reference:** [What Are Scripts and How Do They Work? — freeCodeCamp](https://www.freecodecamp.org/news/what-are-scripts-and-how-do-they-work)
- **Exercise:** mark every line in a practice script as read-only, writes a file, deletes, uses network, or needs root.
- **Complete when:** you can reject a script whose purpose, target or undo path is unclear.

## 🐦‍⬛ Module 6 — First Skavur project

Skavur's own videos for this module are on the way. Until they land, every lesson below is a written exercise, with a support video from an earlier lesson where one genuinely helps. No placeholder links.

### 📥 19. Install Skavur and verify the download
- **Objective:** install the client from the public release channel and prove the version.
- **Video:** Skavur's own video is coming soon — written exercise for now. Support video: [How to Verify ANY Download with SHA-256 — Curtis Computing](https://www.youtube.com/watch?v=Gs1BuumDiLw) from lesson 6.
- **Written reference:** [`INSTALL.md`](INSTALL.md), steps 1 and 2.
- **Exercise:** install on your client using the inspect-first steps in `INSTALL.md` (the pipe-to-shell commands are a convenience path and the installer script itself is unverified), run `skavur version`, and record the version shown.
- **Complete when:** the command runs from a fresh terminal and the version matches the release you intended.

### 🩺 20. Pair client and server, run doctor
- **Objective:** connect the client to your Linux server over Tailscale/SSH and prove both ends agree.
- **Video:** Skavur's own video is coming soon — written exercise for now. Support videos: [How to get started with Tailscale in under 10 minutes — Tailscale](https://www.youtube.com/watch?v=sPdvyR7bLqI) and [SSH for Beginners — Learn Linux TV](https://www.youtube.com/watch?v=YS5Zh7KExvE) from lessons 13 and 14.
- **Written reference:** [`INSTALL.md`](INSTALL.md), steps 3 to 6.
- **Exercise:** follow those steps, compare the server's fingerprint when asked, then run `skavur doctor`.
- **Complete when:** you see `DOCTOR OK`. If not, use the table "If something goes wrong" in the guide before you go on.

### 🧾 21. First audit and signed receipt
- **Objective:** run a harmless read-only audit and understand what a signed receipt does and does not prove. In this lesson you are the authorised operator.
- **Video:** Skavur's own video is coming soon — written exercise for now; there is no honest substitute video for a Skavur receipt yet.
- **Written reference:** [`INSTALL.md`](INSTALL.md), step 7.
- **Exercise:** download [`first-audit.sh`](first-audit.sh). Preview is optional and never required; for this first lesson, reading it first is a good learning step: `skavur preview audit first-audit.sh`, then run `skavur audit first-audit.sh`. A bare filename is found in your current folder first, then Downloads, so this works from any folder; Skavur prints the full path it picked.
- **Complete when:** you see `RESULT OK (receipt verified)` and `skavur history` lists the run. An OK without a verified receipt does not count.

### 🚀 22. First build project with AI
- **Objective:** complete one small, reversible build: AI writes the script, you approve it, your server proves it.
- **Video:** Skavur's own video is coming soon — written exercise for now. Support videos: [Prompt Engineering Guide: From Beginner to Expert — Hostinger Academy](https://www.youtube.com/watch?v=riO3e-FBieA) and [Bash Scripting Tutorial for Beginners — freeCodeCamp](https://www.youtube.com/watch?v=tK9Oc6AEnR4) from lessons 17 and 18.
- **Written reference:** [`SKAVUR_AI_RULES.md`](SKAVUR_AI_RULES.md)
- **Exercise:** give the rules file to any AI and ask for one bounded build that creates a harmless proof file or tiny command, with backup/undo and honest failure. Preview is optional; run it with `skavur build` and keep the result.
- **Complete when:** the change exists on the server, the receipt verifies, and you can undo the change or restore the prior state.

### 🧯 23. Keep going when something stops
- **Objective:** carry on when an AI hits its limit, GitHub is down, the connection drops or a change fails, without skipping a check.
- **Video:** Skavur's own video is coming soon — written exercise for now. Support video: [What is Kanban? Kanban Explained Simply for Beginners — PM Techhub](https://www.youtube.com/watch?v=HAWO7WQi7nw) for the one-job-at-a-time board habit.
- **Written reference:** [`SKAVUR_AI_RULES.md`](SKAVUR_AI_RULES.md), section 12, and "If a run was cut off" in [`INSTALL.md`](INSTALL.md).
- **Remember:**
  - AI limited? Give the rules file and your project card to another AI.
  - GitHub limited? Save your work on your own computer and push later. Do not put it on the server before it is tested and reviewed.
  - Connection dropped during a run? Run the same command again: Skavur shows the saved result if the job finished, and refuses if the outcome is unknown. It does not run the same build twice.
  - A change failed? Go back to the last version that worked.
- **Exercise:** ask your AI for the project card of your lesson 22 project. Open a different AI, give it the rules file and the card, and ask it to continue with a short audit.
- **Find your builder and your checker:** give two AIs the same small task and the rules file. Then give each one the other's script and ask, "What is wrong or not proven here?" Write down:
  - Which script was easier to understand?
  - Which one worked the first time?
  - Which AI found real mistakes, and which one only said "looks good"?
  - Which one admitted what it did not know?

  One AI may be better at building and another at checking. Use each for what it does best, and repeat the test now and then, because AIs change.
- **Complete when:** the second AI names the right next step without you explaining the project again, and you can say which AI you would trust to build, which one to check, and why.

## 🏠 Module 7 — Your company online

Your first real project is not graduation. It is a landing page for your own company, live on the internet, built by you with AI and proven by Skavur.

**Your company online for the price of a domain.**

The first win is free. Everything runs on your own machine. The only paid step is your own domain, and the lesson warns you before that step. No hosting bills, no surprise costs.

### 🌐 24. Landing page on your server
- **Objective:** serve a simple company page from your practice VM with Apache.
- **Video:** [How to make an Apache Webserver with SSL — TechHut](https://www.techhut.tv/how-to-apache-webserver-ssl) — watch the Apache install and first-website parts only. Skip its VPS, domain, SSL and firewall-opening parts in this lesson: your page stays local until lesson 25.
- **Written reference:** give your AI the rules file and ask for one bounded build at a time, with backup and undo.
- **Starter prompt:** "Using the Skavur rules, help me serve a landing page for `<your-company>` from my Ubuntu VM with Apache. One script per layer, proof after each layer. Preview is optional."
- **Exercise:** create the page, install the web server, and open the page from your own network.
- **Complete when:** the page loads locally and the build receipt verifies.

### 🚇 25. Free first win: temporary public address
- **Objective:** put the page on the internet through a Cloudflare quick tunnel, without opening router ports.
- **Video:** [Cloudflare Tunnel: Make Localhost Public Without Port Forwarding — community tutorial](https://www.youtube.com/watch?v=etluT8UC-nw) — watch the quick-tunnel part; the permanent-domain part belongs to lesson 26.
- **Cost:** free. No domain, no account, no card.
- **Exercise:** start the tunnel, open the temporary address from your phone with Wi-Fi off, and show it to someone.
- **Complete when:** another device loads your page from the public internet and no home port was opened.
- **Remember:** the temporary address changes when the tunnel restarts. It proves the win; it is not your permanent address.

### 🏷️ 26. Your own domain, the one paid step
- **Objective:** buy `<your-domain>` and connect it with a named Cloudflare tunnel.
- **Video:** [What Is DNS? How Domain Names Find Websites](https://www.youtube.com/watch?v=XQOTB8UQJkg), then the permanent-tunnel part of [Cloudflare Tunnel: Make Localhost Public Without Port Forwarding — community tutorial](https://www.youtube.com/watch?v=etluT8UC-nw).
- **Cost warning:** this is the only paid step in the Academy path: a small yearly domain fee. Stop here if you do not want to pay it; everything before this lesson was free.
- **Before you buy:** a named tunnel needs your domain's DNS managed by Cloudflare. If you buy the domain somewhere else, you will move its DNS to Cloudflare.
- **Exercise:** connect the domain, restart the tunnel, and confirm the page loads at your own address.
- **Complete when:** `https://<your-domain>` loads your page and the address survives a tunnel restart.

### 🧱 27. Lock the doors
- **Objective:** firewall on, admin access over Tailscale only, SSH never open to the internet.
- **Video:** [UFW Made Easy: Complete Getting Started Guide — Learn Linux TV](https://www.youtube.com/watch?v=F-ubkT1WNFk) — learn the tool, but do not copy any step that opens SSH or Apache to the internet: in this Academy, admin stays on Tailscale and the site goes public only through the tunnel.
- **Exercise:** audit listening services and firewall state before and after. Firewall or exposure changes happen only on your explicit yes.
- **Complete when:** the site is public through the tunnel, admin access is private through Tailscale, and nothing extra is exposed.

### 💾 28. Backup and restore the stack
- **Objective:** encrypted off-site backup of the site, configuration and data, plus a real restore test.
- **Video:** [Test your backups before you need them (restic, live)](https://www.youtube.com/watch?v=70MRqlfDrOg) — one encrypted-backup tool shown end to end, including deleting and restoring; the restore test is the point, whichever tool you choose.
- **Exercise:** back up, encrypt, copy off-site, restore into an isolated VM or folder, and open the restored page.
- **Complete when:** the restore works. A backup job that ran is not proof.

### 🤖 29. Add-ons: automation and leads
- **Objective:** add n8n automations, for example SEO checks or lead finding, one bounded layer at a time.
- **Video:** [n8n Automation: A Beginner's Step-by-Step Guide](https://www.youtube.com/watch?v=BkwEpV3eGDs) — triggers, nodes and human-in-the-loop approval in plain words.
- **Exercise:** build one automation that does a harmless dry run first, then the real thing only on your explicit yes.
- **Complete when:** the automation runs, its result is proven, and it can be stopped cleanly.

### 🗂️ 30. Add-ons: small CRM and GDPR basics
- **Objective:** keep customer contacts in a small CRM on your own machine, lawfully.
- **Video:** [No Business Is Too Small: GDPR Requirements Explained — Lexaero](https://www.youtube.com/watch?v=lFecJaR8Zh0) — general information, not legal advice.
- **GDPR lesson:** store only what you need, know who can access it, back it up encrypted, and delete a person's data when they ask.
- **Exercise:** add a test contact, export it, delete it, and prove the deletion.
- **Complete when:** you can answer what you store, why, who sees it, and how it is deleted.

### 🧭 31. Lead your AI team the Lean way
- **Objective:** run builder, checker, auditor and project lead roles with one job at a time.
- **Video:** [What is Kanban? Kanban Explained Simply for Beginners — PM Techhub](https://www.youtube.com/watch?v=HAWO7WQi7nw) — board, work-in-progress limit and finish-before-starting in a few minutes.
- **The loop:** pick the outcome, find the smallest testable slice, give one task to one role, review it, run it through Skavur, check the evidence, update the project card.
- **Rules:** work in progress limit of one; the project card is the board; the builder never certifies their own work; stop the line when findings are open.
- **Case study:** a real release where independent auditors found defects, a wrong tag was caught before anyone could download it, and nothing shipped until every auditor reported zero open findings on the same commit.
- **Complete when:** you can hand your project card to a new AI and it continues without you re-explaining the project.

Graduate with your company online, automated and secured, and proof of every step.


## 🎓 Graduation test

Without help, on a practice server: install Skavur, pair it, get `DOCTOR OK`, run one audit and one small build, show both verified receipts, then undo the build. Then show your landing page live, your backup restored in isolation, and your project card up to date. If a step fails, the message and the evidence tell you where to look next.

Watching the videos is not the goal. Proving the work is.

Notes: filename in lesson 21 shows exactly which file runs; normally not needed. Quick tunnel runs as named systemd service. Domain step needs Cloudflare account for DNS. Website runs on spare machine/VM; laptop VM goes offline when laptop sleeps. n8n runs own service/user, private localhost/Tailscale, admin never through tunnel. GDPR basics, not legal advice. Graduation: show one pull request your AI opened and you merged.
