# 💬 Skavur prompt collection

Short prompts to copy and paste. Fill in the `<placeholders>`.

Every prompt assumes the AI already has two files: `SKAVUR_AI_RULES.md` and your project card. Give it both at the start of every new chat.

**AIs with and without repository access.** Some AIs can read your GitHub repository directly; many cannot. For an AI without access, download the files and attach them to the chat (or paste them). Never ask it to "read the repository": it may answer from memory or guess. Prompts that depend on access come in two versions below. The prompts point to the rules instead of repeating them, so the rules file stays the single source of truth.

---

## 👋 1. New teammate

> Read `SKAVUR_AI_RULES.md` and the project card. Treat the card as a claim, not proof. Before you build anything, write one read-only overview script (a `rootread_` script in the build lane) that prints names, states and counts only: system, services, listening ports, containers, web server, firewall. Never print secrets, environment values, keys or addresses. Give me the file and one command.

## 🔍 2. Recon first

> I want to work on `<topic>`. Before any probe or change, write the smallest read-only script that only prints what is there: units, paths, versions, the last log lines that matter. List the questions it answers. Every assumption in the later scripts must cite this receipt.

## 🧾 3. Audit a script

> Audit the attached `<file>` against the Skavur rules. Calculate its sha256 and run `bash -n` yourself; do not trust the builder's numbers. Check the line count first: a file cut off mid-way can look complete. Test each claim with real data or real software where you can. Return HOLD, VERIFY or PASS with evidence, and quote the sha256. Do not modify the file.

## 👀 4. Audit a pull request

**With repository access:**

> Audit pull request `<number>` in `<repository>`. Read the repository itself at the exact head commit, not a pasted copy. Review the full diff, the tests and the CI result, and check that shared files stay identical where the project requires it. CI green is not an audit: check whether the tests are the right tests. Return HOLD, VERIFY or PASS with evidence and the commit SHA. Read-only: no commits, comments, approvals or merges.

**Without repository access** (attach the diff, for example from `git diff main...<branch> > pr.diff`, and the changed files):

> Audit the attached diff and files for pull request `<number>`, head commit `<sha>`. You cannot see the repository, so say clearly that your verdict covers only what was attached, and list anything you would need to see (tests, CI result, other files). Return HOLD, VERIFY or PASS with evidence.

## 🧯 5. It failed

> This run failed. Here is the full output: `<paste>`. Before proposing anything, list every fact the output and evidence show, and what they do not show. Then choose one: a small fix, a probe to get missing facts, or splitting the script. If this is the third failure in the same series, stop patching and propose a simpler design.

## ⚖️ 6. Which risk tier?

> I want to `<change>`. Classify it using the rules: read-only, reversible, or irreversible. Explain why in one line, and say what that tier requires before and after the run. Anything that deletes data, touches credentials or can cut off access counts as irreversible.

## ✅ 7. Verify after a run

> This reversible change just ran: `<paste receipt>`. You did not write it. Write a read-only script that independently checks the result: the new state, that the services it touched still work, and that nothing else changed. If the check fails, give me the rollback command from the receipt.

## 🏁 8. Close the task

> The task `<name>` is verified. Write its card line: what changed, the proof receipt, the rollback path. Then update the card header (updated, proven, last result, next step, undo) so a fresh AI reading only the top gets the current state.

## 🤝 9. Handoff

> You may hit your limit soon. Update the project card now: header lines first, then any open problem, what is written but not proven, and the next step. Give me the full card so I can paste it, with the rules file, into the next AI.

## 📚 10. Documentation audit

With repository access, name the repository and commit. Without it, attach the documentation files and say which commit they came from.

> Audit the documentation in `<repository or the attached files>` at `<commit>`, read-only. Find duplicates, contradictions, stale content, broken links, and anything that leaks private details (addresses, hostnames, paths, keys). Check that every command or path the docs describe really exists. Return a table: ID, severity, file:line, finding, evidence, minimal fix. Suggest the order of small fix batches.
