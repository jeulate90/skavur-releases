# The Skavur Method

**Build it together. You decide, AI writes, your server proves it.**

Skavur is the execution tool. This guide is the working agreement for the human and the AIs that build, review, verify and deploy software together. It works with ordinary AI chats as well as coding agents. It does not require buying every AI subscription or granting any chat a root shell.

Start with [Skavur Academy](SKAVUR_ACADEMY.md) if you are new to computers. Use [INSTALL.md](INSTALL.md) to set up the runner. Give the AI `SKAVUR_AI_RULES.md` before starting a chat; it contains the script and evidence rules.

## 1. Who does what

| Role | Responsibility | Boundary |
|---|---|---|
| Human owner | Chooses the idea, budget, scope, priorities, and approves changes, merges and deployments. | Never hand approval keys or your approval terminal to an AI. |
| Builder AI | Plans one layer, writes the script or code, adds tests, and prepares a branch and pull request. | Does not certify its own work or merge/deploy without approval. |
| Reviewer AI (Builder 2) | Reads the proposal, diff and evidence, challenges assumptions, suggests simpler approaches, and reproduces problems where possible. | Does not silently edit the builder's work. If assigned a fix, it becomes a builder for that fix and another AI reviews it. |
| Auditor AI | Independently verifies the exact candidate against the agreed scope and baseline. | Uses a separate checkout/test environment; no edits to the candidate, no pushes, merge, tag, or deployment. |
| Skavur and server | Execute the approved script and return its output and signed receipt in the paired runner workflow. | Execution evidence is not a guarantee of correct design or safe code. |

Use different models or providers when practical; they may find different solutions and mistakes. Two AIs agreeing is not proof. Tests, observed behaviour, and independent verification decide.

An auditor that can run tests directly in an isolated checkout or disposable server VM is often more useful than one that sees only pasted output. Give it the least access needed: read-only repository access, synthetic credentials, and narrowly scoped execution rights on the test machine. Never give it the operator's approval key, approval terminal, unrestricted production credentials, or production root. For production checks, use a human-approved Skavur audit and return the evidence. Report anything that cannot be checked as UNKNOWN.

## 2. Spend resources on the work, not the conversation

- Use the AI you already have. A free or low-cost model may be sufficient for a small, well-defined task. Use more capable models for hard design problems, difficult fixes, or independent review when needed.
- Work in small layers. Ask for one script and concise evidence at a time; combine related read-only checks in one run. Do not copy entire logs, chat histories or repositories into every prompt.
- Prefer small, understandable programs and existing tools if they meet the requirements. Measure CPU, memory, storage, network traffic and cost before increasing resources. Avoid unnecessary services, frameworks, subscriptions, and redundant copies.
- When a model reaches its context or usage limit, give another AI the same rules file and a current project card. Do not assume a new AI remembers the old discussion. It must verify the state it relies on.
- Save the expensive model's time for the problems that justify it. Correctness, maintainability and security still win over cheapness. Actual savings depend on the project and provider.

## 3. Create one authoritative repository per project

Before writing production code:

1. Ask the human for the project name, where it belongs, intended environments, and whether its source should be private or public. Check for an existing repository, project directory, service and deployment before creating anything; reuse the right one rather than making a duplicate.
2. Agree on the project folder, canonical remote, default integration branch (usually `main`), working branch, server staging path, live deployment path, and ownership/service account. Record these in the project card. Never guess a path or remote.
3. Initialise Git only if needed. Create the remote repository with the chosen visibility and link the existing project. Do not initialise a second repository inside it or copy unrelated projects into it.
4. Commit a minimal project layout, a README, build/test instructions, and an appropriate `.gitignore` before adding features. Track source, tests, configuration templates, migrations, deployment instructions and dependency lockfiles. Do not track secrets, actual environment files, private keys, live databases, personal data, caches, logs, backups or generated binaries unless a specific artifact policy requires them.
5. Check the staged changes before the first push. Never embed credentials in a remote URL, script, commit or issue. Keep credentials outside Git. If a secret has already been committed, stop and report it to the human; removing it from the latest file alone does not remove it from history.

**First repository, without creating two histories:** if neither a local nor remote repository exists, a convenient beginner route is to create a private repository on GitHub with an initial README and then clone it into your agreed project path. If your local project already has a Git history, create an empty remote (do not initialise a competing README/history), attach it once and get the owner's approval for the initial integration-branch push. If a remote or local repository already exists, inspect it and reuse it; do not initialise or clone over a populated directory. Use normal Git authentication rather than storing a token in the URL. For following layers, use reviewed working branches and PRs.

The repository is the source of truth for **version-controlled project files**. The server is the source of truth for live runtime state until that state is deliberately represented in configuration or data migrations. Do not copy the whole server back into Git.

Example layout (choose what fits; do not create empty folders just to match this example):

```text
project/
  README.md
  .gitignore
  src/              source code
  tests/            regression tests
  config/           safe templates, not credentials
  deploy/           build and deployment definitions
```

Record the actual server paths rather than creating duplicate live directories. A staging checkout or previous known-good release is an intentional separate copy, not a second source of truth.

## 4. The repository-to-server workflow

```text
Human agrees scope and baseline
    -> builder checks existing repo + server state
    -> work on an isolated branch / checkout
    -> tests + commit + push working branch
    -> pull request with evidence
    -> reviewer and independent auditor
    -> human authorises merge
    -> deploy exact approved commit or verified artifact
    -> compare deployed state + smoke test + signed evidence
    -> update project card
```

| Step | Evidence to keep |
|---|---|
| Baseline | Repository identity, branch, exact starting commit; server's current deployed revision and health; intended paths. |
| Build | One bounded change; tests that fail before and pass after a bug fix where possible; commit ID and changed files. |
| Push and PR | Push only the agreed working branch, not directly to the integration branch. PR identifies baseline, candidate commit, scope, test results, risk and rollback. No secrets in the description or logs. |
| Review and audit | Reviewer and auditor inspect the exact candidate in separate contexts; reproduce issues, report evidence and untested areas. If new commits are added, recheck the changed scope. |
| Merge | Only after owner approval and required checks; record the actual resulting merge/integration commit. A successful PR is not deployment. Do not force-push shared history or bypass branch protection. |
| Deploy | Human approves a separate Skavur build script for the agreed target; verify the exact reviewed/merged revision or released artifact, stage it safely, verify, then switch the affected service. Do not blindly pull a moving branch into a live application. |
| Prove | Record target, deployed commit or release ID, manifest/hash comparison, expected runtime configuration, health and functional checks, and verified receipt. On failure record what failed and whether rollback was proven. |

Use a branch named for the task (for example `fix/receipt-validation`). Keep unrelated work out of the PR. Before any branch update, recheck the current head so another builder's work is not overwritten. Opening a PR is a request for review, not permission to merge. Never tag a release or publish binaries until the release is explicitly approved. If the owner explicitly requests a direct branch update instead, record that decision and preserve the same verification gates.

### Example: branch, push and open a PR

Run these only in an agreed **practice checkout** already at the approved baseline and with the correct authenticated remote named `origin`. The branch name must be new or agreed with the owner. If you see pre-existing changes, stop and identify them; do not reset or discard them.

```bash
git status --short
git rev-parse HEAD
git switch -c docs/practice-readme
# Edit README.md and review the actual changes.
git add README.md
git diff --cached --stat
git diff --cached --check
git commit -m "docs: explain practice project"
git push -u origin docs/practice-readme
```

On GitHub, open the repository's Pull Requests page, select the agreed integration branch as the base and your working branch as the comparison, enter the goal and test evidence, and create the PR. Give its link and full candidate commit SHA to the reviewer. After review and explicit owner approval, merge it through the agreed workflow and record the actual resulting integration commit SHA. If you use a coding agent, it should perform authorised repository actions directly when it has the tools; otherwise the human approves each bounded action. Never post credentials or sensitive diff content.

### Server parity: the repo and server must agree

Every deployed tracked file must match the intended source revision or the expected artifact built from that revision. Keep a single authoritative deployment path for each service. Record the deployment path, and point the running service to the intended release; checking an unused copy of the repository is not proof.

For a source deployment:

- Prepare a clean checkout in a staging location at the **full approved commit SHA**, using the agreed remote and read-only deployment access. Do not copy unreviewed local changes, AI scratch files or Git credentials. A deployment does not need a Git repository inside the public web root, and `.git` must not be web-accessible.
- Confirm the staged revision and compare tracked content with that commit. Deploy only the intended files to the agreed live path, preserve ownership and permissions, then check the live copy too. If the live path is a checkout, compare its actual HEAD and tracked files; otherwise compare a trusted file manifest for the deployed file set (including expected paths and hashes).
- Expected untracked configuration, uploaded data, databases, logs and backups are separate from source. Keep them outside versioned release directories where possible; document the exceptions. Do not overwrite or delete them to achieve a clean Git status.

When a fresh staging checkout is the agreed deployment mechanism, a builder can use the following pattern in its human-approved deployment script. `REPO_URL` must be the agreed trusted remote, `STAGE_DIR` a new, empty/nonexistent staging path outside the public web root, and `APPROVED_SHA` the full authorised commit. Supply these values explicitly, never credentials. For an existing supported release process, use that instead.

```bash
# Values are provided by the reviewed, bounded deployment script.
git clone --no-checkout "$REPO_URL" "$STAGE_DIR"
git -C "$STAGE_DIR" checkout --detach "$APPROVED_SHA"
test "$(git -C "$STAGE_DIR" rev-parse HEAD)" = "$APPROVED_SHA"
git -C "$STAGE_DIR" diff --quiet HEAD --
```

Each command must succeed before the script proceeds; the actual deployment and rollback depend on the application. This stages a known revision; it is not itself a deployment. Do not copy deployment credentials into the live app, and do not leave a second active service pointing to the staging directory.

Illustrative read-only checks **inside a known source checkout**; substitute the actual approved full SHA, and do not send a diff containing secrets to an AI:

```bash
git rev-parse HEAD
git status --porcelain=v1 --untracked-files=all
git diff --quiet HEAD -- && echo "TRACKED CONTENT MATCHES HEAD" || echo "CHECK: tracked changes or comparison failed"
```

Compare HEAD to the approved SHA, inspect any status entries against the agreed exceptions, and separately verify that the running service uses this path and revision. A clean checkout at the wrong commit is not a match. If it is not a Git checkout, do not initialise one just to run these checks.

For a compiled or packaged deployment:

- Record the source commit, build procedure, release version, target platform and expected artifact hashes from the trusted build/release process.
- Download or transfer the exact selected artifact and verify its checksum against the trusted manifest before installation. Verify the installed executable/artifacts against the same manifest, restart or reload only if required, and check the running version and behaviour. Source and binary are different by design; their traceable relationship is what must agree.
- Never copy a private source tree to a public release repository or public web directory. A separate public release repository can hold approved binaries, checksums, installers and permitted documentation. The source repository remains canonical. Shared files copied between repositories must be deliberately mapped and checked for byte equality, not maintained as independent variants. Different audience-specific READMEs and licences may legitimately differ.

### Direction of changes and drift

Normal direction is **authoritative repository -> reviewed commit -> server**. If the server has an unexpected manual edit or a configuration mismatch, stop, identify it with a read-only audit, and report it to the human. Do not replace it blindly, force-reset a dirty checkout, auto-commit unknown files, use broad deletion/synchronisation flags, or copy secrets back to the repo. For an authorised emergency server fix, record the exact change and evidence, reproduce the intended tracked change in a PR, review and reconcile the repository and server before declaring parity restored.

Do not attempt to make the entire filesystem identical to Git. Synchronise only the managed project paths. Build outputs, runtime state and secrets remain separate. Use an existing supported deployment process rather than inventing a second updater or duplicating a service.

The deployment script must name its source revision, target paths, backup/restore procedure and success checks. A backup should have a tested restore, and database migrations require their own recovery plan. If verifying the deployment is impossible, report UNKNOWN or CHECK and stop; never label it fully synchronised.

## 5. Prompts the builder prepares for a different AI

The builder produces a short review brief after each significant layer, populated with real values (not guessed commit IDs). For simple work the owner can request one independent reviewer; for security-critical or release work use a separate auditor with the ability to reproduce tests. Give the rules file and project card to each AI.

**Builder prompt**

```text
ROLE: Builder. Goal: [one layer and acceptance criteria].
Repo / branch / baseline commit: [exact values].
Allowed changes / do not touch: [scope].
Inspect repo and target state first. Reuse existing paths and services.
Work on the agreed branch; one bounded change with backup/undo if applicable.
Add regression tests; run relevant old and new checks.
Report exact candidate commit, changed files, results and unproven items.
Prepare a PR and reviewer brief; push the working branch only if authorised.
No merge, tag, release or production deployment without human approval.
Stop for independent review.
```

**Reviewer prompt**

```text
ROLE: Reviewer / Builder 2. You did not write this candidate.
Repo / candidate branch / full SHA: [exact values].
Baseline SHA: [exact value]. Goal and allowed scope: [scope].
Review the diff, code, tests, docs and evidence.
Look for wrong assumptions, duplicate paths/services, scope creep,
regressions, safety problems, and simpler ways to achieve the goal.
Reproduce findings independently where possible in a separate copy.
Report OK / CHECK / CRITICAL / UNKNOWN, file and line, evidence and
how to reproduce; distinguish proven results from claims.
Do not edit, push, merge, tag or deploy. Recommend next action.
If later assigned a fix, stop acting as its independent reviewer.
```

**Auditor prompt**

```text
ROLE: Independent auditor. You did not write this candidate.
Audit repo / branch at [full candidate SHA], since [baseline SHA].
Read-only candidate: no edits, pushes, merges, tags or deployments.
Use a separate checkout and an isolated test environment with synthetic data.
Reproduce the specified findings first, then test the delta and invariants.
Verify tests/builds/checksums and the relevant repo-to-server parity evidence;
identify what cannot be checked without authorised access.
Report OK / CHECK / CRITICAL / UNKNOWN with file/line, reproduction and impact.
Do not certify your own work or trust reported success without evidence.
End with: recommend merge or do not merge. Human decides.
```

An auditor's recommendation is not permission to use an approval key or modify production. If new defects are found, the builder fixes only the agreed scope, pushes the updated candidate and asks for another independent check of the delta plus affected invariants.

## 6. Handoff and completion

Keep one current project card per project, without secrets. At the end of each proven layer, record its goal, canonical repo/branch, baseline and candidate commits, PR, deployed revision or artifact hash, actual deployment path and service, completed and failed checks, open findings, evidence locations, rollback, decisions, exclusions and one next action. Use the card format in the AI rules file.

A layer is not finished because code was written, a PR was opened, or one script exited successfully. It is finished within its declared scope when the agreed tests pass, independent review required for that scope is resolved, the human approves any integration or deployment, and the real environment agrees with the intended revision and behaviour. A signed receipt verifies the execution record, not every claim made by the script. Keep the receipt and relevant independent proof.

For release work, prove a clean installation, the intended client/server versions, a harmless verified audit, a bounded verified build and a successful restore on the agreed test environments before inviting users. Do not claim production readiness merely from unit tests or builds.
