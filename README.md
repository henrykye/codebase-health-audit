# Codebase Health Audit

A model-agnostic [skill](SKILL.md) for checking whether coding agents can still find the right implementation, catch mistakes, and demonstrate that a feature works.

**Your codebase keeps changing after you write your agent instructions.** Run this audit occasionally to see where the code, the instructions, and the checks have drifted apart.

## What a passing test can miss

Imagine a feature that used to unlock after five records. The product now promises access after three. The implementation has changed, the verification guide still says five, and the only test checks that five records unlock the feature.

That test passes under both rules. A future agent following the guide could restore the old behavior and still get a green build.

An audit should point to the conflicting evidence, identify the missing boundary cases, and recommend a check that distinguishes the two rules. Here, the feature should stay locked at two records and unlock at three. If the agent cannot run the app in isolation, the report should say which behavior remains unverified.

## Quick start

1. Download [SKILL.md](SKILL.md) and place it in your agent's skill directory under `codebase-health-audit/SKILL.md`. You can also attach the file directly to a coding agent with access to your project.
2. Open the project you want to audit. Start with one workflow you know well or run a full audit to establish a baseline.
3. Ask the agent to follow the file. For example, try this prompt.

> Follow SKILL.md and run a focused audit of the export workflow. What could break while the current checks still pass? Show what you verified, what you could not run, and the smallest check that would catch each material failure.

The skill is plain Markdown. It requires no specific model, SDK, or pstack installation. What an agent can verify depends on its access to source files, history, test commands, and an isolated runtime.

## When to run it

Choose a cadence that fits how often the project changes. The skill runs only when invoked.

| Mode | Suggested timing | Scope |
| --- | --- | --- |
| Full | First run and once a quarter | Major modules, critical workflows, and the verification system |
| Incremental | Weekly during active development | Changes since the last approved regular audit and their downstream effects |
| Focused | After a refactor, repeated regression, or change of model | One feature, incident, module, or comparison range |

For a first baseline, ask the agent to **run a full audit and save the report**. Review its proposed conventions, exceptions, and measurements before approving the baseline. For later reviews, ask it to **run the regular audit** and let it select the appropriate scope.

## What the audit examines

- **Discoverability.** Which implementation is an agent likely to copy? Does it reflect the current architecture and domain rules?
- **Verification.** Which mistakes would survive static checks, tests, and CI? Do the fixtures, instructions, and formal models still match the product?
- **Autonomy.** Can a fresh agent launch the app in isolation, exercise a real workflow, capture evidence, and clean up independently?
- **Prevention.** Which recurring failures justify a stronger type, a smaller interface, a regression test, or a reusable verification tool?

## Reading the report

The report pairs findings with evidence, confidence, and a way to verify the proposed fix. It separates observed defects from untested hypotheses, compares measurements only when the conditions match, and proposes up to five independently verifiable changes.

The audit is read-only by default. It returns its report in chat and leaves implementation to a separate task. When requested, it saves a report under `.audit/`. It updates `.audit/baseline.md` only after explicit approval. Focused and incomplete audits leave the regular checkpoint in place so later reviews still cover intervening changes.

## Philosophy and attribution

[Lauren Tan (@poteto)](https://x.com/poteto) and her work on [pstack](https://github.com/cursor/plugins/tree/main/pstack) inspired this project. Three ideas shape the audit. Verify the behavior a user can observe. Trace failures to their cause. Turn recurring lessons into checks the next agent can run.

Codebase Health Audit applies those ideas to ongoing maintenance. Revisit the engineering environment from time to time, especially when the same mistake keeps coming back. Sometimes the most useful improvement is a single test that makes an obsolete rule impossible to reintroduce unnoticed.

This is an independent project with no affiliation with or endorsement from Lauren Tan, Cursor, or pstack.

## License

[MIT](LICENSE) © 2026 Henry Kye
