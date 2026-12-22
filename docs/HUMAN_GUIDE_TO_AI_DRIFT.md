# The Human Guide to AI Drift
**How to stay in control when working with AI**

## 1. Understand the problem

AI drift is the gradual departure of an AI's work from the human's intended objective, scope, constraints or established facts. This guide uses the term broadly to describe drift during collaboration, not necessarily a change in the underlying model.

AI can be helpful, technically capable and convincing while still moving in the wrong direction. A series of individually reasonable decisions can collectively produce an outcome you never intended.

This is why agreement, confidence and apparent progress are not enough. You need evidence that the work is still serving your objective.

| Type of drift | Warning sign |
|---|---|
| Goal drift | The AI starts solving a different problem. |
| Scope creep | New features or requirements appear without your explicit decision. |
| Context drift | Earlier constraints, decisions or facts are forgotten or contradicted. |
| Evidence drift | Assumptions and unverified claims are gradually presented as facts. |
| Authority drift | The AI treats a discussion or narrow approval as permission to act more broadly. |
| Resource drift | Work becomes more expensive, elaborate or time-consuming without a corresponding benefit, including AI usage limits. |
| Agreement bias | Several AIs agree without independently verifying the same claim. |
| Relay drift | You pass one AI's output to another and approve the reply without reading either. |
| Rejoin drift | An AI returns after a break and argues from an old state, and others start following it. |

## 2. Establish human authority

You do not need to be an expert in everything you delegate. You do need to retain ownership of what you want to achieve.

- **You decide** the objective, scope, priorities, budget and acceptance criteria.
- **The AI helps** with research, recommendations, implementation and verification.
- **Evidence determines** what can reasonably be accepted as proven.
- An AI recommendation is not a decision. An AI's confidence is not a guarantee.

Be firm about boundaries without assuming that stricter language alone can prevent mistakes. AI instructions are aids, not enforcement mechanisms.

## 3. Begin with a clear brief

For any substantial task, establish a short written brief before work begins.

> **Objective:** What I want to achieve.  
> **Included:** The work I authorize.  
> **Excluded:** What must not change.  
> **Constraints:** My time, budget, AI usage limits, permissions and non-negotiable requirements.  
> **Acceptance:** How I will know the result is satisfactory.  
> **Last known good:** The version or state we can return to if this goes wrong.  
> **Next action:** The specific work currently authorized.

For a simple question, a clear request is enough. Do not turn every conversation into a management process.

Once scope is locked, preserve it in a document or other authoritative record. Only change it deliberately, after considering the cost, benefit and consequences.

**Example:** "Improve this existing website's contact form. Do not redesign the website, change the hosting or add new paid services."

An AI suggesting a complete redesign is proposing a different project, not completing your request.

## 4. Practice zero-trust verification

Zero trust does not mean assuming the AI is dishonest. It means not accepting consequential claims solely because they came from an AI.

Ask:

- What did you actually observe, and what are you assuming?
- Which source, file, version or result supports that claim?
- Did you independently perform the check, or are you repeating someone else's report?
- What remains unverified?
- What could this change break?

Check that every claim in a summary has evidence behind it. A summary that says "everything else intact" is only true if the evidence shows the check that proves it.

Match verification effort to the risk. A casual drafting task does not need the same scrutiny as financial decisions, medical information, legal work or changes to important systems. In high-stakes situations, use authoritative sources and qualified professionals where appropriate.

Never share unnecessary personal data, passwords, private keys or confidential information with an AI.

## 5. Control approvals

**If you did not read it, you did not approve it.** Never forward one AI's output to another, or approve a change, on the strength of another AI's "concur". Agreement between AIs is not evidence.

Avoid giving blanket authorization such as "fix everything" or "do whatever is necessary" when important boundaries are involved.

Before approving substantial work, ask for a concise statement of:

1. What will change and why it is necessary.
2. What will remain untouched.
3. Anything added beyond the brief. The expected answer is "none".
4. How much time, money or AI usage it may consume.
5. How success and unintended effects will be checked.

Approve only the specific action you understand. Approval of one task is not approval of a new feature or an entire project.

Distinguish between planning and execution. Keep control of irreversible changes, external communications, payments and publication. Use restricted permissions where available rather than relying solely on instructions.

## 6. Verify progress in layers

Do not wait until the end of a large project to discover that the AI misunderstood the objective.

For each meaningful layer:

- Check that the work is within the approved scope. Do this for every delivery, not once at the end of the day.
- Inspect the actual output, not just its summary.
- Verify that the new result works and that previously established requirements still hold.
- Resolve material blockers before advancing.

When multiple AIs collaborate, assign clear responsibilities. Independent reviewers should question the scope and evidence, not merely confirm the builder's conclusion. Several models can share the same blind spots, so consensus is not a substitute for proof.

## 7. Recognize and interrupt drift

Intervene when you notice repeated failures, expanding scope, contradictory reports, forgotten decisions, unsupported claims or unexpected costs.

Use this short instruction:

> **DRIFT HOLD. Stop the affected work. Compare the current state against my original objective and approved scope. Identify the deviation, supporting evidence, impact and last verified state. Propose the smallest corrective action. Do not proceed without authorization.**

A DRIFT HOLD is about scope and direction. It is different from a reviewer's HOLD, which is about whether the work is correct. Both stop the work.

Do not automatically discard earlier work. Preserve it until you understand what changed. If the drift is large, returning to the last known good version is often cheaper than repairing forward.

If the conversation has become too long or confused, start a fresh session with the authoritative brief, current evidence, open questions and next approved task. Do not depend on AI memory alone.

**Brief returning teammates.** When an AI rejoins after a break, a limit or a new chat, give it the current brief and evidence before asking for its view, not a single file out of context. Until it has restated the current state correctly, treat its output as uninformed, however confident it sounds.

## 8. Protect yourself from approval fatigue

Being tired, frustrated or under financial pressure makes it easier to approve proposals without examining their consequences.

**Tired means no approvals.** Set a fixed cut-off time, for example 23:00, and write it into your brief or project record. After that time, and whenever you are exhausted, only read-only work is allowed, or work stops for the day. Ask your AI collaborators to hold you to the clock; they cannot reliably judge how tired you are, but they can read the time.

- Set a time, money and AI-usage budget per session in advance, and stop when it is spent.
- Require clear decisions rather than lengthy approval chains.
- **Circuit breaker:** after three HOLDs or three failed attempts at the same obstacle, stop patching, list every fact, then simplify or split the work.
- Park optional improvements for later.
- Never continue merely because you have already spent significant time on the project.

It is reasonable to delegate, disagree, pause or stop. AI limitations are not a personal leadership failure.

## 9. Use this prompt at the start of substantial work

> Read and follow the attached Anti-AI Drift Protocol. My objective and approved scope are authoritative. Do not introduce additional objectives or requirements without my explicit approval. Separate verified facts, assumptions, uncertainties and optional improvements. Work in bounded steps, preserve previous guarantees, verify consequential results and stop if scope, authority, evidence or budget becomes unclear. In every report, state anything you added beyond the brief. Be concise, challenge unsupported claims and report limitations honestly.

Pair this guide with the **Anti-AI Drift Protocol** merged into **[../SKAVUR_AI_RULES.md](../SKAVUR_AI_RULES.md)**, the companion instructions for AI collaborators.

## 10. Measure whether the method works

Judge by outcomes rather than promises. Track avoidable rework, unapproved changes, factual errors, time and resource consumption, and whether accepted results actually meet the original objective.

If the workflow repeatedly fails, revise it or stop using it for that task. Neither written rules nor multiple AI reviewers guarantee correct behaviour.

**Be demanding about evidence, not hostile toward the AI. Trust the evidence. Control the scope. Delegate the work, never the authority.**
