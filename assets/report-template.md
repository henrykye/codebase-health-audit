# Codebase health audit — YYYY-MM-DD

## Summary

| Item | Value |
| --- | --- |
| Mode | Full, Incremental, or Focused, and why it was selected |
| Target | Repository, branch, commit T, clean or dirty |
| Comparison point | Regular checkpoint B, or none |
| Coverage | Intended against actual, exclusions, sampling limits, complete or partial |
| Blockers | Checks that could not run and what would enable each |

Up to three material risks, or a statement that no material issue was demonstrated.

## Metrics

| Metric | Scope and conditions | Previous | Current | Delta | Evidence |
| --- | --- | --- | --- | --- | --- |

## Feature map

| Workflow | Contract | Current check | Missed case | Live result | Autonomy | Evidence or blocker |
| --- | --- | --- | --- | --- | --- | --- |

## Findings

One block per finding, in the shape of the worked finding below.

## Roadmap

At most five PRs, ranked. For each: what it changes, dependencies, completion criteria, how the bad case fails, and how valid cases and approved exceptions pass.

## Baseline proposal

Decisions awaiting approval and the exact changes to `.audit/baseline.md` that approval would allow.

---

## Worked finding

This is an example and does not belong in a real report. It comes from `examples/unlock-threshold`, where T is the latest commit and T~1 is its parent.

### VERIFY-001 — The unlock test passes under both the old rule and the current one

| Field | Value |
| --- | --- |
| Lifecycle | First observed |
| Severity | High. A core access rule can regress without any check failing |
| Confidence | Confirmed |
| Trigger | Any change to the unlock threshold or to `isUnlocked` |
| Observed | At T, `docs/product.md:5` sets the threshold at 3 and `src/unlock.js:3` implements 3. The only test, `test/unlock.test.js:5`, asserts that five records unlock. `npm test` exits 0 at T and also at T~1, where the threshold is 5 |
| Potential impact | An agent following `AGENTS.md:12`, which still says five, can restore the old threshold and get a green build. Users would lose access the contract promises at three records |
| Cause | Commit T changed the contract and the implementation and left the guide and the test at the old value |
| Verification gap | No test at the boundary. Two records and three records are never exercised |
| Prevention | Add two boundary tests, locked at two records and unlocked at three. Make the guide cite `docs/product.md` instead of restating the number |
| Effort | S |
| Maintenance cost | Two assertions that change only when the contract does |
| Acceptance check | With the new tests in place, setting the threshold to 5 fails the three-record case. The current implementation passes |

This finding is a verification gap and a case of specification drift. It is not a product defect, because the implementation at T matches the contract.
