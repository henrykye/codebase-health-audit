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

This is an example and does not belong in a real report. The project and its paths are invented.

### VERIFY-001 — Invoice tests cannot tell per-line rounding from rounding the total

| Field | Value |
| --- | --- |
| Lifecycle | First observed |
| Severity | High. An invoice total can shift by a cent without any check failing |
| Confidence | Confirmed for the test gap. No product defect was observed |
| Trigger | Any change to `invoiceTotal` or to the order of rounding and summing |
| Observed | At T, `docs/billing.md:14` requires rounding each line to the nearest cent before summing, and `src/billing/total.ts:22` does so. Every amount in `test/billing/total.test.ts:9-41` is a whole number of cents, and for such amounts both orders give the same total. In the copy, `invoiceTotal` for two lines of 0.014 returns 0.02 |
| Potential impact | A refactor that sums first and rounds once would return 0.03 for the same invoice and pass every test |
| Cause | The fixtures use whole-cent amounts only. The order of rounding is stated in `docs/billing.md` and nowhere in the tests |
| Verification gap | No test uses a sub-cent line amount, the only kind of input for which the two orders differ |
| Prevention | Add one test with two lines of 0.014 that expects 0.02 |
| Effort | S |
| Maintenance cost | One assertion that changes only when the rounding policy does |
| Acceptance check | The new test passes at T. With rounding moved after the sum, as a temporary change made in the copy, it fails with 0.03 |

This finding is a verification gap. It is not a product defect, because the implementation at T matches the contract.
