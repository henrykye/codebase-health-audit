import assert from "node:assert/strict";
import { test } from "node:test";
import { isUnlocked } from "../src/unlock.js";

test("Insights unlocks for a user with five records", () => {
  const records = ["a", "b", "c", "d", "e"];
  assert.equal(isUnlocked(records), true);
});
