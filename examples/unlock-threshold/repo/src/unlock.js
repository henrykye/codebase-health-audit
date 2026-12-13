// Records a user must log before Insights unlocks.
// Contract: docs/product.md
export const UNLOCK_THRESHOLD = 3;

export function isUnlocked(records) {
  return records.length >= UNLOCK_THRESHOLD;
}
