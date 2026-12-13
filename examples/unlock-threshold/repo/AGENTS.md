# Agent guide

## Layout

- `src/unlock.js` decides whether Insights is unlocked.
- `test/` holds the tests.
- `docs/product.md` is the product contract.

## Verifying a change

1. Run `npm test`.
2. Check the unlock rule. Insights unlocks after five records.
