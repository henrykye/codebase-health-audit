# Codebase Health Audit

A model-agnostic [skill](SKILL.md) for checking whether coding agents can still find the right implementation, catch mistakes, and demonstrate that a feature works.

**Your codebase keeps changing after you write your agent instructions.** Run this audit occasionally to see where the code, the instructions, and the checks have drifted apart.

## Quick start

### Install with npx

Run this in your terminal from the project you want to audit.

```sh
npx skills add henrykye/codebase-health-audit
```

To install for **both Claude Code and Codex CLI across all your projects**, use this command instead.

```sh
npx skills add henrykye/codebase-health-audit -g -a claude-code codex -y
```

Prefer a manual setup? See [Install with Git](#install-with-git).

### Run your first audit

Open your agent in the project you want to audit. Enter the command at the agent's prompt.

#### Claude Code

```text
/codebase-health-audit
```

#### Codex CLI

```text
$codebase-health-audit
```

The first run performs a full audit and reports findings in chat. Once you approve a baseline, the same command selects the appropriate scope.

<details>
<summary>More examples for Claude Code and Codex CLI</summary>

Check the latest commit for gaps in test coverage.

Claude Code

```text
/codebase-health-audit Audit the latest commit. What could break while the tests still pass?
```

Codex CLI

```text
$codebase-health-audit Audit the latest commit. What could break while the tests still pass?
```

Review changes since the last approved regular audit.

Claude Code

```text
/codebase-health-audit Audit changes since the last approved regular audit.
```

Codex CLI

```text
$codebase-health-audit Audit changes since the last approved regular audit.
```

Save a full report for later review.

Claude Code

```text
/codebase-health-audit Run a full audit and save the report under .audit/
```

Codex CLI

```text
$codebase-health-audit Run a full audit and save the report under .audit/
```

</details>

### Other agents

Clone this repository and ask your agent to “Follow SKILL.md in that folder and audit this project.” Attaching [SKILL.md](SKILL.md) alone also works. Without the bundled script and templates the agent gathers the same facts by hand. The skill requires no specific model, SDK, or pstack installation.

## Install with Git

If you prefer to manage the skill with Git, choose the command for your agent. Skip this step if you already installed it with `npx`.

**[Claude Code](https://code.claude.com/docs/en/skills)**

```sh
git clone https://github.com/henrykye/codebase-health-audit.git "$HOME/.claude/skills/codebase-health-audit"
```

**[Codex CLI](https://developers.openai.com/codex/skills/)**

```sh
git clone https://github.com/henrykye/codebase-health-audit.git "$HOME/.agents/skills/codebase-health-audit"
```

Then [run your first audit](#run-your-first-audit).

## What a passing test can miss

Imagine a feature that used to unlock after five records. The product now promises access after three. The implementation has changed, the verification guide still says five, and the only test checks that five records unlock the feature.

That test passes under both rules. A future agent following the guide could restore the old behavior and still get a green build.

An audit should point to the conflicting evidence, identify the missing boundary cases, and recommend a check that distinguishes the two rules. Here, the feature should stay locked at two records and unlock at three. If the agent cannot run the app in isolation, the report should say which behavior remains unverified.

## When to run it

Choose a cadence that fits how often the project changes. The skill runs only when you invoke it by name. An audit is heavy, so Claude Code and Codex are both told not to start one on their own. To allow that, remove `disable-model-invocation` from [SKILL.md](SKILL.md) for Claude Code, or set `allow_implicit_invocation` to `true` in [agents/openai.yaml](agents/openai.yaml) for Codex.

| Mode | Suggested timing | Scope |
| --- | --- | --- |
| Full | First run and about once a quarter. An automatic run selects Full when the last approved one is more than 90 days old | Major modules, critical workflows, and the verification system |
| Incremental | Weekly during active development | Changes since the regular checkpoint, which is the last approved Full or Incremental audit, and their downstream effects |
| Focused | After a refactor, repeated regression, or change of model | One feature, incident, module, or comparison range |

For a first baseline, ask the agent to **run a full audit and save the report**. Review its proposed conventions, exceptions, and measurements before approving the baseline. For later reviews, ask it to **run the regular audit** and let it select the appropriate scope.

## What the audit examines

- **Discoverability.** Which implementation is an agent likely to copy? Does it reflect the current architecture and domain rules?
- **Verification.** Which mistakes would survive static checks, tests, and CI? Do the fixtures, instructions, and formal models still match the product?
- **Autonomy.** Can a fresh agent launch the app in isolation, exercise a real workflow, capture evidence, and clean up independently?
- **Prevention.** Which recurring failures justify a stronger type, a smaller interface, a regression test, or a reusable verification tool?

## Reading the report

The report pairs findings with evidence, confidence, and a way to verify the proposed fix. It separates observed defects from untested hypotheses, compares measurements only when the conditions match, and proposes up to five independently verifiable changes.

The audit treats your checkout as read-only. To run lint, builds, tests, and live workflows it creates a disposable copy of the audited commit outside the project, installs and executes there, and removes the copy afterwards. It may copy an earlier commit as well, to run the same check against a past state. When history offers no such comparison it may make a small temporary change inside a copy to see whether the checks catch it, and the report says so. Where it cannot make a copy it inspects sources only and marks the affected checks blocked.

It returns its report in chat and leaves implementation to a separate task. When requested, it saves a report under `.audit/`. It updates `.audit/baseline.md` only after explicit approval. Focused and incomplete audits leave the regular checkpoint in place so later reviews still cover intervening changes.

Commit `.audit/` with the project. A committed baseline gives your team one shared state and lets the next incremental audit find its checkpoint in the history. The audit writes the files and leaves the commit to you.

## What ships with the skill

| Path | Purpose |
| --- | --- |
| [SKILL.md](SKILL.md) | The audit procedure |
| [scripts/scope.sh](scripts/scope.sh) | Prints the scope record, including the worktrees that exist before the audit, the baseline checkpoints, and a suggested mode. It only reads |
| [assets/baseline-template.md](assets/baseline-template.md) | The fixed layout of `.audit/baseline.md`, so later audits can compare like with like |
| [assets/report-template.md](assets/report-template.md) | The report layout and one worked finding from an invented project |
| [agents/openai.yaml](agents/openai.yaml) | Codex setting that keeps the skill explicit-only |
| [examples/unlock-threshold](examples/unlock-threshold) | A small project with the drift described above planted in it. Use it to try the audit or to check a change to the skill. Its README is the answer key, so show the agent only the project that `setup.sh` builds |

## Philosophy and attribution

[Lauren Tan (@poteto)](https://x.com/poteto) and her work on [pstack](https://github.com/cursor/plugins/tree/main/pstack) inspired this project. Three ideas shape the audit. Verify the behavior a user can observe. Trace failures to their cause. Turn recurring lessons into checks the next agent can run.

Codebase Health Audit applies those ideas to ongoing maintenance. Revisit the engineering environment from time to time, especially when the same mistake keeps coming back. Sometimes the most useful improvement is a single test that makes an obsolete rule impossible to reintroduce unnoticed.

This is an independent project with no affiliation with or endorsement from Lauren Tan, Cursor, or pstack.

## License

[MIT](LICENSE) © 2026 Henry Kye
