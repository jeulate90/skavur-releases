# The Skavur Building Method

**Lab first. One layer at a time. Proof before movement. Publish last.**

This is a way of building software, and of changing servers, with AI help
without losing control of what is being built. It is the method behind
Skavur itself, written down so anyone can use it.

It pairs with two companion documents:

- **[HUMAN_GUIDE_TO_AI_DRIFT.md](HUMAN_GUIDE_TO_AI_DRIFT.md)**: for you, the human in charge.
- **The Anti-AI Drift Protocol**, merged into **[../SKAVUR_AI_RULES.md](../SKAVUR_AI_RULES.md)**: for every AI that works on the project.

Those two documents define the brief, scope lock, DRIFT HOLD and the
reporting standard. This method does not repeat them. It applies them to
building real software on real machines.

---

## Who this is for

- You build or change software that runs on your own servers.
- AI writes some or most of the code or scripts.
- You may use one AI or several, for example one that builds and one that
  audits.
- You want every claim about your system to rest on evidence from your own
  machines, not on how confident an AI sounds.

You do not need to be a programmer. You do need to own the decisions.

---

## 1. The rules

These rules govern everything below them. They are written in full sentences
on purpose, so no AI can compress them into something weaker.

**Proof first.** Nothing moves until there is proof. Unknowns are not
accepted as answers. There is no fake OK: not in the product, not in the
evidence, not in reporting. A claim is only as large as the evidence under
it, and proven and unproven are always reported separately.

**Locked scope.** When scope is locked, it is set. The human defines the
product. Engineering delivers and verifies it. No AI, builder or auditor
may expand locked scope. An audit finding authorises investigation, not
automatic expansion. Good ideas go to the backlog. Silence is not approval,
fatigue is not approval, and an earlier approval is not unlimited approval.

**Lab first.** Every layer is built and tested on a lab machine that mirrors
the real one, using Skavur itself. Online code hosting is the record and the
distribution channel. It is not the laboratory, and it is not the proof.

**Whole-system integrity.** Prove the whole system, not just the new piece.
Every layer must keep every guarantee the earlier layers established. Green
tests on one piece are not integrity.

**One layer at a time.** Add one piece of functionality, check the integrity
of the whole system, and only then start the next piece. No integration
debt saved up for a final audit.

**The builder never certifies its own work.** The AI that built a layer
supplies evidence. A different AI, or the human judging plain evidence,
certifies it. The final judgement is always the human's.

**Tired means no approvals.** Choose a fixed cut-off time, for example
23:00, and write it in your project card or brief. After that time, and whenever you
are exhausted, only read-only work is allowed, or work stops. AIs enforce
the clock. They do not have to judge your mood. Tired approvals are how
drift gets through the gate.

---

## 2. Why build this way

The common way to build with AI is to let it write code, push it to an
online repository, let automated tests run on a clean machine somewhere,
and audit only the lines that changed. Each piece looks green inside its
own boundary. Meanwhile, integration problems and unrequested features
pile up underneath, invisible until a full review finds dozens of problems
at once. By then the time, the budget and the trust are already spent.

Building lab-first fixes this at the root. Your lab machine is where reality
lives: real users, real file permissions, real services, real network
paths, real keys and real receipts. A test that passes on a clean machine
somewhere but fails on yours is not proof for you. A layer that survives
your own machine, with a receipt and a working rollback, is real.

There is a second reason. Skavur exists because an AI that writes a script
and also checks it is certifying its own work. So build with Skavur: every
change to the lab machine goes through an approved script, in a declared
lane, with a signed receipt. If your own process is too painful, you find
that out early, on your own machine.

---

## 3. Step one: set up the lab machine

Create a lab machine, usually a virtual machine, that is **separate from
production**. Building will break things, and production is never the
laboratory.

Make it mirror production closely enough that proof on it means something:

- the same operating system family and version;
- a normal, unprivileged operator account;
- the same service manager and the same kind of access (key-only SSH);
- the same private network setup, for example a private mesh network, with
  no public listeners;
- enough disk for snapshots and evidence.

Give it **fixed CPU, memory and disk limits**, especially if it shares a host
with production, so a runaway test cannot starve your live services.

The lab never receives production secrets, production data or production
keys. Generate separate test keys for the lab. They are worthless outside
it.

Any AI that needs access gets its own identity, read-only first, revocable
at any time.

Before installing anything, take a **clean snapshot** of the empty machine and
record its name and time. That snapshot is your known-good floor. Returning
to it is cheap, and that makes honesty cheap: a failed layer is rolled back,
not argued with.

**Proof to leave this step:** the lab machine boots, is reachable only over
your private network by its approved identity, has no public listeners, and
a clean snapshot exists with its name and time recorded.

---

## 4. Step two: install the baseline and prove it

Install your starting version exactly as a stranger would: from the public
release, following the public instructions, with no shortcuts. If the
instructions fail on your own lab machine, that is a finding. Record it; do
not quietly work around it.

Then write the **baseline integrity script**. It is the most important script
in the method, because every later layer is judged against it. It exercises
the whole system end to end, through Skavur, and records what it proves.

For a project that uses Skavur, it typically covers:

- installation and version;
- doctor checks and pairing;
- a read-only check in the audit lane;
- a small, bounded change in the build lane, and its rollback;
- receipt verification for each run;
- honest failure: a script that fails must be recorded as FAILED;
- your own application's core behaviour, whatever "working" means for it.

**Include negative controls: checks that must fail.** For example, a changed
script must be refused after approval, and a job that is killed must not be
reported as a success. A test that cannot fail proves nothing.

**Have the baseline script audited** by an AI that did not write it, before
you rely on it. If the yardstick is weak, every later PASS is weak.

The output is a **baseline integrity report**: every check named, every result
shown, proven and unproven separated, the exact version and file hashes
recorded, and a list of known defects you are starting with.

**Proof to leave this step:** the report exists, its receipts are kept, the
known-defect list is explicit, the report has been independently reviewed,
and a snapshot of the proven baseline has been taken. That snapshot is the
floor every layer stands on.

---

## 5. Step three: build one layer at a time

Build in a locked order, one active layer at a time. A layer starts only
when the previous layer has passed its integrity gate and the human
authorises the next one.

**Write the layer brief first.** Use the brief from the drift protocol, plus
three things:

> **Objective:** what this layer achieves.
> **Included / excluded:** what it may and may not touch.
> **Components touched:** files, services, configuration.
> **Acceptance:** the evidence that will prove it works.
> **Must not break:** the earlier guarantees it has to keep.
> **Budget:** the time and AI usage it may consume.
> **Last known good:** the snapshot and version to return to.

If the brief cannot be written plainly, the layer is too big or too vague.
Cut it down before any code is touched.

**Make changes through Skavur, one approved script per layer.** Approving
every small edit separately leads to approval fatigue. The lean form:

1. The builder AI prepares the layer's changes as one patch file.
2. One script, approved once, checks the patch's hash, applies it, builds,
   and runs the tests.
3. Skavur runs it in the declared lane and signs the receipt.

One approval, one receipt, a complete record. Manual edits outside Skavur
are drift: declare a DRIFT HOLD.

**Keep version control on your own machine.** The lab keeps a local
repository with one commit per proven layer. Each commit names its layer,
its evidence and its receipt hashes. One role edits that repository; name
it in your project card.

**After every proven layer, take a snapshot and copy an encrypted archive of
the repository and evidence off the lab machine.** Not "regularly": after
every layer. Otherwise the lab machine is the only copy of all your proven
work.

---

## 6. Step four: the integrity gate after every layer

After each layer, before anything else happens, check the whole system on
the lab machine. Never skip it because a layer looks small.

The gate:

1. Runs the **full baseline integrity script** again.
2. Runs the **new checks** for the layer, including its failure and
   rollback paths.
3. Confirms that docs and instructions still match what the system does.
4. Collects the **evidence pack:** scripts, receipts, transcripts, hashes,
   before-and-after behaviour, and what was and was not proven.

Then an AI that **did not build the layer** audits it independently, against
the exact commit, with the complete source and evidence in front of it.

**How the auditor sees the code without publishing it.** The auditor works
from evidence produced through Skavur on the lab machine, in two parts:

1. **The scripts themselves.** For server work, the approved script *is* the
   code. The auditor reads it alongside its receipt.
2. **Audit scripts written by the auditor, not the builder.** For changes to
   source code, the auditor writes read-only audit-lane scripts that run on
   the lab machine and print what it needs to judge the layer: the diff, file
   by file; file hashes; test and vet results; and searches for things that
   should not be there, such as secrets or unexpected new commands. Large
   diffs are split across several scripts so nothing is truncated.

Results alone are not a code audit: if the builder writes every check, the
builder decides what gets checked and what gets printed. The auditor
choosing the checks closes that gap.

When reading a receipt, the auditor checks that **every claim in the
summary or CARD line has a matching evidence line.** A summary that says
"everything else intact" with no check behind it is a finding.

- The verdict is **PASS** or **HOLD**.
- The auditor separates code defects from evidence gaps and states honestly
  what it did and did not cover.
- **Every finding is tagged "inside layer scope" or "backlog". The human
  decides the tag.** Only inside-scope findings cause a HOLD. Backlog
  findings are written down and wait.
- A PASS requires zero unresolved inside-scope findings.
- A HOLD means the next layer does not start.

**Circuit breaker:** after three HOLDs or three failed attempts at the same
obstacle, stop patching, list every fact, then simplify or split the work,
inside its locked scope, and let the human decide how to resume. A fourth
identical attempt is wasted money, not persistence.

**Proof to leave this step:** a passing integrity report on the lab machine,
an independent PASS on the exact commit, a snapshot of the proven layer, an
off-machine copy, and the human's authorisation for the next layer. All of
them, every time.

---

## 7. Step five: promote to production

Only when the lab carries the complete, proven result does anything
approach production. Promotion is a layer of its own, with its own brief,
approved scripts and rollback plan.

- Install the proven build on production the same way a user would.
- Run the integrity script again on production, adapted only where
  production genuinely differs, and compare it with the lab report.
- Check everything else that runs on the machine (websites, backups, other
  services) before and after, because sharing the machine is part of the
  real system.
- If production proof fails, roll back with the prepared rollback, record
  the failure honestly, and return to the lab.

Production is never debugged live while tired.

**Proof to leave this step:** the new version is running on production, the
integrity report is green there, the rest of the machine is verified
healthy, the rollback path is demonstrated or explicitly recorded as
unproven, and every production script has a receipt.

---

## 8. Step six: publish last

Publishing is the last step, not the first. Only once the work is proven on
the lab and running proven in production does it go to your public
repository, release page or customers. Publishing is the release of proven
work, not a hope that remote checks will make it true.

Auditors do not need the online repository during the build: they audit
through Skavur evidence on the lab machine, as described in step four.

When you publish:

- publish the exact proven tree, with the integrity reports behind every
  claim in the release notes;
- publish signed assets first, verify them from a clean machine, and only
  then update installers and guides, so nobody follows instructions that
  point at missing or unverified files.

Automated tests on a clean machine (CI) still matter. They are different
evidence from lab proof. A release needs both; neither replaces the other.

---

## 9. Roles, money and conduct

**The human** is the product owner and final judge. They lock scope,
authorise each layer, approve production scripts and decide every gate.

**AIs** propose, build and review inside that authority, never outside it.
One AI builds a layer; a different AI audits it. Nobody certifies their own
work. Nobody expands scope because an audit sounded convincing.

**Prompts to AIs are written in full sentences** and carry the scope, the
exact commit or file hashes, what must be covered, the failure paths to
test and the evidence required, sized to what each AI can read. Compressed
prompts are drift.

**Money is a design constraint.** AI usage limits, paid automation minutes
and your time are real costs. Work is lean by default: the smallest layer
that proves the point, no repeated audits of unchanged evidence, no paid
tiers without an explicit decision. Evidence is kept compact: long lists
are summarised with a count, and the full list is kept in a file, so
reviewers do not spend their limits on repetition. An estimate states its scope and basis
before the work starts.

**Communication** uses full sentences whenever scope, money or
accountability is involved. Manual actions the human must perform are
labelled clearly as instructions, with the exact file name and hash, so
nothing is missed late at night.

---

## 10. What this method promises, and what it does not

It promises that every claim about your system is backed by runtime proof
on your own machines before it is published, that scope cannot expand
without your explicit decision, that integration problems cannot hide
until the end, and that your time and money go into proven progress
instead of repeated hope.

It does not promise that the code is free of defects, that your users will
be happy, or that AI will never drift. A signed receipt proves what ran and
how it ended; it does not prove the script was right. Review and audit
decide that, and the human decides what is accepted.

**Trust the evidence. Control the scope. Delegate the work, never the
authority.**

---

## Appendix A: evidence pack checklist (per layer)

- [ ] Layer brief, as approved
- [ ] Patch file and its hash
- [ ] The approved script, its hash and its receipt
- [ ] Full baseline integrity report, re-run after the layer
- [ ] New checks for the layer, including failure and rollback paths
- [ ] Negative controls still fail as they should
- [ ] Docs and instructions checked against behaviour
- [ ] What is proven and what is not, stated separately
- [ ] Audit scripts written by the auditor, with their receipts
- [ ] Every claim in the summary or CARD line has a matching evidence line
- [ ] Independent audit verdict on the exact commit, with findings tagged
      inside-scope or backlog
- [ ] Snapshot name and time
- [ ] Off-machine encrypted copy made
- [ ] Human authorisation for the next layer

## Appendix B: audit prompt for a layer

> You are the independent auditor for one layer. You did not build it.
> Read the Anti-AI Drift Protocol in ../SKAVUR_AI_RULES.md and follow it. Audit the exact commit given, using
> the layer brief, the approved scripts and the evidence pack. Where you
> need to see source code or run a check the evidence does not contain,
> write a read-only audit-lane script that prints it, and ask the human to
> run it. Check that every claim in the summary or CARD line has a matching
> evidence line. Check correctness, regression of
> earlier guarantees, failure and rollback paths, receipt verification, and
> whether the layer stays inside its brief. Report scope as an explicit
> pass/fail item: list anything the layer adds beyond the brief. Separate
> what you verified yourself, what you inferred, what another party
> reported, and what remains unproven. Tag each finding "inside layer scope"
> or "backlog" as a proposal; the human decides. List every file you did not
> read. Verdict: PASS or HOLD. Do not propose new features as corrections.

## Appendix C: critique prompt for the method itself

> Read this method together with the Anti-AI Drift Protocol in ../SKAVUR_AI_RULES.md. Which rule is weakest,
> and what evidence supports that? What would a real build hit in its
> first week that this method does not cover? What is too expensive to
> sustain for every layer, and what leaner form keeps the same proof?
> Answer with proven, unproven and next decision separated, and do not
> propose scope expansion as if it were a correction.
