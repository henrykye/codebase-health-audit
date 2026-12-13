# Codebase Health Audit

A model-agnostic [skill](SKILL.md) for checking whether coding agents can still find the right implementation, catch mistakes, and demonstrate that a feature works.

**Your codebase keeps changing after you write your agent instructions.** Run this audit occasionally to see where the code, the instructions, and the checks have drifted apart.

## Quick start

[Claude Code](#claude-code) · [Codex CLI](#codex-cli)

### Claude Code

**1. Install once for [Claude Code](https://code.claude.com/docs/en/skills).** Run this in your terminal to make the skill available across projects.

```sh
git clone https://github.com/henrykye/codebase-health-audit.git "$HOME/.claude/skills/codebase-health-audit"
```

**2. Open Claude Code in the project you want to audit.** Paste this at the Claude Code prompt.

```text
/codebase-health-audit
```

On the first run, Claude performs a full audit and reports its findings in chat. Once you have an approved baseline, the same command selects the appropriate scope.

**3. Add a request when you want a specific scope.** Try any one of these examples.

Check the latest commit for gaps in test coverage.

```text
/codebase-health-audit Audit the latest commit. What could break while the tests still pass?
```

Review changes since the last approved regular audit.

```text
/codebase-health-audit Audit changes since the last approved regular audit.
```

Save a full report for later review.

```text
/codebase-health-audit Run a full audit and save the report under .audit/
```

### Codex CLI

**1. Install once for [Codex CLI](https://developers.openai.com/codex/skills/).** Run this in your terminal to make the skill available across projects.

```sh
git clone https://github.com/henrykye/codebase-health-audit.git "$HOME/.agents/skills/codebase-health-audit"
```

**2. Open Codex CLI in the project you want to audit.** Paste this at the Codex CLI prompt.

```text
$codebase-health-audit
```

On the first run, Codex performs a full audit and reports its findings in chat. Once you have an approved baseline, the same command selects the appropriate scope.

**3. Add a request when you want a specific scope.** Try any one of these examples.

Check the latest commit for gaps in test coverage.

```text
$codebase-health-audit Audit the latest commit. What could break while the tests still pass?
```

Review changes since the last approved regular audit.

```text
$codebase-health-audit Audit changes since the last approved regular audit.
```

Save a full report for later review.

```text
$codebase-health-audit Run a full audit and save the report under .audit/
```

### Other agents

Attach [SKILL.md](SKILL.md) and ask it to “Follow SKILL.md and audit this project.” The skill requires no specific model, SDK, or pstack installation.

## What a passing test can miss

Imagine a feature that used to unlock after five records. The product now promises access after three. The implementation has changed, the verification guide still says five, and the only test checks that five records unlock the feature.

That test passes under both rules. A future agent following the guide could restore the old behavior and still get a green build.

An audit should point to the conflicting evidence, identify the missing boundary cases, and recommend a check that distinguishes the two rules. Here, the feature should stay locked at two records and unlock at three. If the agent cannot run the app in isolation, the report should say which behavior remains unverified.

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
