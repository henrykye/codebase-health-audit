---
name: codebase-health-audit
description: Audit how reliably coding agents can understand, change, and verify a codebase. Use when the user asks for a codebase health audit, whether a quarterly full audit, a weekly review of changes since the last audit, or a focused audit of one module, incident, or commit range for verification drift and gaps in autonomous testing. Produce an evidence-based report, prioritized prevention proposals, and a proposed baseline update. Not for routine code review or debugging.
disable-model-invocation: true
---

# Codebase Health Audit

Evaluate the engineering environment an agent inherits. Prove behavior on the real artifact, trace failures to root causes, and encode lessons in repeatable checks.

Answer four questions for each critical workflow.

1. Can a new agent find the intended implementation and its contract?
2. Which plausible mistake could pass today's checks?
3. Can the agent independently demonstrate the correct outcome in the running product?
4. What is the smallest durable change that would prevent or expose the mistake earlier?

## 1. Preserve the project

- Treat the user's checkout as read-only. Do not edit code, configuration, instructions, fixtures, snapshots, tests, or existing reports. Do not install dependencies, build, or run migrations there. Do not commit, open PRs, deploy, or call production services.
- Execute in a disposable copy. Create a detached copy of T outside the project, for example `git worktree add --detach "$COPY" "$T"` with `$COPY` under the system temp directory, or a local clone where worktrees are unavailable. Make a copy of an earlier commit the same way when a comparison needs one. Inside a copy, installing dependencies from the lockfile, building, running checks, and the temporary changes described in 4.1 are allowed. Keep ports, caches, and data stores local to the copy. Run migrations only against a data store this run created. Reach the network only for the package registries the project already uses. Use synthetic data. Leave untracked secrets such as `.env` out of the copy.
- Inspect scripts, hooks, and destinations before execution, including install scripts and checkout hooks. Skip any step whose effects cannot be confined to the copy.
- Clean up only resources created by this run. Remove each copy with `git worktree remove --force "$COPY"`, then confirm `git worktree list` and the user's `git status` match the scope record taken before the run.
- If a copy cannot be created or prerequisites are missing, continue with safe inspection. Mark affected checks blocked and describe what would enable them. Never treat an unrun check as a pass.
- Return the report in chat unless the user or project requests a saved report. The only permitted project writes are a new requested report and a separately approved baseline update under section 7.
- Redact secrets and personal data from commands, logs, and evidence. Keep concise, reproducible observations.

## 2. Select the scope

Run `scripts/scope.sh [T]` from this skill's directory with the project as the working directory. It only reads. It prints the scope record, the baseline checkpoints, the ancestry check, a suggested mode, and the changes since the regular checkpoint. If the script is unavailable, gather the same facts by hand as described below.

Before creating any copy, record the repository, branch, target commit T (default HEAD), working-tree status, existing worktrees, date, environment, and applicable instructions. Read `.audit/baseline.md`, previous reports, approved exceptions, and relevant design decisions if available. Separate explicitly requested local changes from committed results. To execute requested local changes, apply them to the copy as a patch. Never attribute a dirty run to a clean commit. Changes confined to `.audit/` do not make a run dirty.

The regular checkpoint is `last_regular_commit` in the baseline, the target of the last approved complete Full or Incremental audit. Honor explicit scope and mode first. Otherwise apply the following order when invoked. Cadence is guidance only.

| Mode | Select when | Inspect |
| --- | --- | --- |
| Focused | A feature, incident, PR, module, verification concern, or custom range is specified | The requested behavior, its callers, contracts, dependencies, and checks |
| Full | First run, missing approved baseline, unknown last full date, or last approved Full audit more than 90 days before the run date | All major modules, critical workflows, and audit areas below |
| Incremental | Routine review within 90 days of the last approved Full audit | Changes since the regular checkpoint and their downstream effects |

When an automatic run selects Full, say so and state the planned coverage before starting.

For incremental audits let B be the regular checkpoint. Confirm both commits exist and B is an ancestor of T. Use `git merge-base --is-ancestor "$B" "$T"`, `git diff --find-renames "$B" "$T" -- . ':(exclude).audit'`, and `git log --oneline "$B..$T"`. Include deletions, moves, reverted work, shared contracts, and affected consumers. Separate text-only moves from behavioral changes.

If comparison fails, switch an automatic run to Full and explain why. For an explicit range, report the missing history and inspect only the accessible scope. Never invent a substitute checkpoint. With no Git history, describe the snapshot and omit commit-based trends.

Inventory major modules and critical flows before sampling. Prioritize consequence, change frequency, prior failures, and weak evidence. Report intended coverage, actual coverage, exclusions, and sampling limits. Mark material gaps in required coverage as partial.

### Budget a Full audit

A Full audit is complete when all of the following hold.

- Every major module has been inspected in source.
- Every area in section 3 except formal verification has an evidenced observation, or a stated search scope with nothing material found.
- The highest-priority critical workflows, up to three, each have a live result or a named blocker under 4.2.

Go deeper as budget allows. When time or context runs short, cut in this order: formal verification, live runs beyond the top three workflows, metric trends, then depth in lower-priority modules. Never cut the scope record, the evidence for a reported finding, or the list of what was cut. An audit below the minimum is partial and advances no checkpoint.

If the agent can delegate, assign areas or modules to subagents under the same write boundaries. Give each the scope record, its own copy for anything it executes, and the finding format from section 6. Recheck every material claim before reporting it.

## 3. Trace the engineering system

In Full mode examine every area. For narrower runs follow the impact of the change. Start with project-specific commands, contracts, and implementation examples.

Each area opens with a first probe. Do that probe before anything else in the area. Treat the remaining items as leads to follow where the evidence points, not as a checklist to fill.

- **Architecture and discoverability.** Start by tracing one representative change from entry point to persisted or observable result. Compare data access, API calls, state management, validation, error handling, configuration, and terminology across peers. Show where a new agent might copy a legacy path and where the preferred implementation lives. Distinguish approved standards, common practice, justified exceptions, and unexplained divergence.
- **Domain and boundaries.** Start with the business rule whose violation costs most and locate every place that implements it. Then look for scattered rules, ambiguous ownership, invalid states, and multiple sources of truth. Evaluate types, authoritative schemas, exhaustive handling, boundary validation, and pure business logic. Check compatibility obligations before proposing removal.
- **Static checks.** Start by running the project's own lint, type, and build commands in the copy and record whether each passes on T. Then run available dependency and architecture checks. Investigate suppressions, casts, TODOs, dead code, duplication, cycles, complexity, and high-churn modules as leads. Account for generated files, dynamic references, framework conventions, and legitimate retries. Counts alone do not establish defects.
- **Runtime correctness.** Start with the workflow where a silent wrong result costs most. Trace what happens on a duplicate request and on a failure midway. Then follow invariants, boundary values, ordering, concurrency, transaction boundaries, and recovery where the code suggests risk. Identify what would detect violations through contracts, constraints, assertions, logs, or alerts. Distinguish configured monitoring from observed operation.
- **Feedback loop.** Start by measuring the time from a change to the first actionable failure, in the copy for local checks and from past runs for CI. Then compare local and CI checks, isolation, reproducibility, flakes, and queue time. Assess whether the failure message lets an agent reproduce and correct the problem. State any coverage lost by proposed shortcuts.
- **Instructions and context.** Start by checking that each documented command exists and runs in the copy. Then check README, AGENTS.md, rules, skills, prompts, and ADRs for conflicts and avoidable duplication. Preserve design rationale. Move recurring mechanical rules into checks where worthwhile. Keep judgment calls short and scoped. If guidance is absent, propose a minimal entry-point and verification guide. For uncertain changes, design a matched-task comparison with blind scoring of outcomes, retries, elapsed time, and measured token use where available.
- **Failure history.** State the lookback window. Start with reverts and fix commits in that window. Then use issues and test changes to identify further candidate incidents. Confirm behavior from diffs and evidence. Trace each material failure to the earliest preventable cause, the missed check, and a regression safeguard. A commit title or missing test diff alone proves little.
- **Formal verification.** Examine this area only on request, or in a Full audit after the minimum in section 2 is met. Identify high-consequence properties poorly covered by examples. Specify the invariant, failure scenario, and model boundary before considering model checking, TLA+, Z3, or Lean. Prefer simpler sufficient checks. Verify that existing models still correspond to current code.

## 4. Audit the verification system

### 4.1 Verification effectiveness

For each critical behavior, identify the source of the expected result independently of the implementation. Read assertions, mocks, fixtures, and skipped paths. Check whether internal refactoring would break the test while a meaningful behavior change could go unnoticed.

Choose a discriminating example such as a boundary, reordered calculation, omitted step, duplicate submission, or partial failure. Compare expected and observed outcomes. Use existing safe regression cases, known historical failures, or isolated checks first. When none of them can show the difference, make the smallest change that represents the mistake inside the copy, run the checks, record the result, and discard the change. Report such evidence as a temporary change made in the copy. Never change the user's checkout to manufacture a failure. Label unexecuted counterexamples as hypotheses.

For example, if a contract requires rounding each line to the nearest cent before summing, two lines of 0.014 should total 0.02. Rounding the aggregate gives 0.03. Integer-only examples cannot distinguish these implementations. Use the project's actual rounding policy.

Recommend the least costly suitable unit, integration, contract, property-based, differential, mutation, end-to-end, or simulation check. Explain exactly which mistake it would catch.

### 4.2 Autonomous verification readiness

Read the project's verification skill and feature map if present. Otherwise reconstruct a compact map from routes, public interfaces, tests, and product contracts. Keep it in the report. Include the expected result, evidence source, dependencies, isolation requirements, human steps, and limitations for each in-scope workflow.

Exercise the real UI, CLI, API, service, or library through the interface its consumer uses. Use the following sequence for each selected flow.

1. **Launch** — Start an isolated instance from the copy or use a designated disposable environment.
2. **Doctor** — Confirm the revision, dependencies, seed state, readiness, and independent ports, profiles, or data stores. Check whether concurrent agents can interfere.
3. **Drive** — Perform the workflow from a known state. Include a meaningful edge or failure case where safe.
4. **Evidence** — Compare the user-visible outcome with the contract. Capture the relevant value, response, transcript, screenshot reference, or persisted state. A successful build or process exit alone cannot prove a feature works.
5. **Cleanup** — Remove run-owned state and confirm repeatability. Report any remaining side effects.

Record execution as Passed, Failed, Blocked, or Unverified. Record autonomy separately as Independent, Human-assisted, or Unknown. A manually demonstrated success does not establish agent independence. Identify the exact handoff.

### 4.3 Verification drift

Compare the current approved contract, implementation, verification instructions, and observed result. Check new, changed, and retired features, boundary rules, test data, mocks, launch commands, feature maps, and formal models. Inspect sources and run each mapped feature in scope when safe. Report source coverage and live coverage separately.

Classify discrepancies using the evidence available.

- **Product defect** — Observed behavior violates an established requirement.
- **Verification defect** — The harness, fixture, assertion, or procedure misjudges the behavior.
- **Specification drift** — A documented rule or feature map trails an approved change.
- **Environment issue** — The setup prevents a valid observation.
- **Unresolved ambiguity** — No authoritative evidence settles the expected behavior.

Never infer the intended contract solely from agreement between code and tests. If authority is unclear, state the decision needed and the smallest experiment that could resolve it.

### 4.4 Reusable verification infrastructure

Identify repeated manual checks, one-off analyses, and failures that depend on an agent remembering a rule. Evaluate reuse of an existing command before proposing a new script, project-specific verification skill, feature map, fixture generator, architecture rule, or deterministic simulation.

Describe the smallest reusable artifact, its inputs, command or interface, expected evidence, failure signal, isolation, cleanup, local and CI use, and upkeep cost. Specify how a fresh agent could rerun it without the author's context. Leave implementation to a separate development task.

## 5. Assess evidence and compare results

Assign stable IDs such as VERIFY-001. Group cases by behavior, rule, and root cause. Distinguish observation, inferred cause, and potential impact.

- **Severity** — Critical for confirmed severe loss or failure of a core operation, High for substantial correctness or recurring regression risk, Medium for material maintenance or detection costs, Low for a minor cost worth recording because it recurs or compounds. Omit cosmetic and preference-only issues.
- **Confidence** — Confirmed by direct evidence, Probable with a specific missing check, or Hypothesis requiring investigation. A confirmed test gap does not establish a product defect.
- **Lifecycle** — First observed when history is unknown, New when comparable evidence shows prior absence, Open for persistence, Resolved after an equivalent successful recheck, Recurred only after verified resolution, or Accepted exception with scope and rationale. Mark unchecked items Unverified while preserving their last known state. Renames and repeated observations are not independent incidents.

Measure only what evidence supports. Consider lint and type diagnostics, suppressions, unused code, cycles, test counts and coverage, flaky runs, mutation results, CI duration and failure rate, time to detection, recurrence, and autonomous workflow coverage.

For each metric record source or command, revision, scope, tool and configuration, unit, denominator, and observation window as applicable. For CI include workflow, sample size, retry and cancellation handling. Compare like populations only. Distinguish zero, not configured, not measured, not applicable, and not comparable. Never compare changed-file counts with repository totals or infer resolved issues from an aggregate decrease. Avoid composite scores and invented savings.

## 6. Report and prioritize

Follow the layout in [assets/report-template.md](assets/report-template.md), which ends with one worked finding. When saving, use `.audit/YYYY-MM-DD.md`. On collision append the mode and a sequence number. Do not overwrite prior reports. Use the user's language unless instructed otherwise.

1. **Summary** — Mode, target, comparison point, coverage, blockers, and up to three material risks. State when no material issue was demonstrated.
2. **Metrics** — Metric | Scope and conditions | Previous | Current | Delta | Evidence.
3. **Feature map** — Workflow | Contract | Current check | Missed case | Live result | Autonomy | Evidence or blocker.
4. **Findings** — ID, lifecycle, severity, confidence, trigger, observed behavior, potential impact, cause, verification gap, prevention, effort (S/M/L), maintenance cost, and acceptance check. Link code to revision and path:line, deleted code to its prior location, commands to exit status and observations, and historical claims to commits or CI runs. Document search scope for absence claims.
5. **Roadmap** — Propose at most five independently verifiable PRs. Rank by impact, evidence, and recurrence, then compare implementation cost, upkeep, detection speed, and context burden. Give dependencies and completion criteria. Show how the bad case would fail and valid cases and approved exceptions would pass.
6. **Baseline proposal** — Identify decisions awaiting approval and the precise changes eligible under section 7.

For two independent occurrences of the same cause, or one high-impact failure, explicitly evaluate a shared preventive measure. Consider deleting unnecessary complexity, constraining invalid states, adding automated checks, enforcing runtime contracts, improving observability, or retaining a short judgment rule. Account for false positives. Do not fill quotas or recommend preference-only rewrites.

## 7. Protect the baseline

Treat `.audit/baseline.md` as approved state. Present a proposed change first. Write only after explicit human approval of the specific report and proposal. Recheck that the baseline has not advanced since the proposal. Reconcile conflicts before writing.

Create the file from [assets/baseline-template.md](assets/baseline-template.md). Keep its front matter keys and section headings unchanged so later audits and `scripts/scope.sh` can read it.

`.audit/` belongs in version control. A committed baseline gives the team one shared state and keeps the regular checkpoint an ancestor of later targets. The audit never commits. After an approved write, tell the user which files are uncommitted.

Keep these fields distinct.

| Field | Meaning |
| --- | --- |
| last_full_date, last_full_commit | Date and target of the last approved complete Full audit |
| last_regular_date, last_regular_commit | The regular checkpoint. Date and target of the last approved complete Full or Incremental audit |
| conventions | Approved scope, canonical examples, rationale, enforcement |
| exceptions | ID, scope, reason, approval date, review condition |
| metrics | Value, definition, measurement date, revision, scope, configuration, source |
| findings | ID, summary, severity, confidence, lifecycle, first observation, last verification, evidence |

On approval, advance both checkpoints for a complete Full audit and only the regular checkpoint for a complete Incremental audit. Focused, partial, and unapproved runs advance neither. Record the audited T even if HEAD has moved. Preserve unmeasured values with their original dates, open findings, and approved exceptions. Never silently backdate a checkpoint or skip intervening changes.

Before delivery, verify every material claim has evidence, every blocked or sampled area is visible, every proposed change has a falsifiable completion check, and the audit respected its write boundaries.
