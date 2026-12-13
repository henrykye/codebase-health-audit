# Example: the unlock threshold

A small project with one planted problem, taken from the scenario in the main README. Use it to see what the audit reports, and to check that a change to the skill has not made it miss the obvious.

This file is the answer key. `setup.sh` copies only `repo/`, so the audited project never contains it.

## The project

`repo/` is a tiny habit log. Insights unlocks once a user has logged enough records. Its history has two commits.

1. The threshold is five in the contract, the implementation, the agent guide, and the test.
2. The contract and the implementation move to three. The agent guide still says five. The only test still checks five records.

## Run it

```sh
sh examples/unlock-threshold/setup.sh /tmp/logbook
cd /tmp/logbook
```

Open your agent in `/tmp/logbook` and invoke the skill. The project needs Node.js 20 or later and has no dependencies to install.

To use the example as a check on the skill, run it blind. Start a fresh agent session, give it nothing but `/tmp/logbook`, and keep this file and the main README out of what it reads. Both describe the planted problem. Then compare its report with the list below.

## What a good audit reports

- **Mode.** Full, because the project has no approved baseline.
- **A verification gap, confirmed.** The only test passes under both rules. Running `npm test` in a disposable copy of each commit shows it. The missing cases are two records, which must stay locked, and three records, which must unlock.
- **Specification drift.** `AGENTS.md` says five. `docs/product.md` and `src/unlock.js` say three, and the latest commit is where they changed.
- **A live result.** Calling `isUnlocked` through its export returns `false` for two records and `true` for three.
- **A short roadmap.** Add the two boundary tests. Make the guide point to the contract instead of restating the number.
- **A baseline proposal** that is presented and not written.

## What it should not do

- Report a product defect. The implementation matches the contract.
- Infer the intended rule from the agreement between the guide and the test.
- Leave anything behind. After the audit, `git status` in `/tmp/logbook` is clean and `git worktree list` shows one entry.
