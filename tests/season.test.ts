// Tests of the rule that turns a date into the effect of the setting `auto`.
import assert from "node:assert/strict";
import { test } from "node:test";
import { effectOn } from "../src/scripts/season.ts";

test("each day has its effect, by the local clock and from its first to its last second", () => {
  for (const [day, effect] of [
    ["2026-11-30", undefined],
    ["2026-12-01", "snow"],
    ["2026-12-30", "snow"],
    ["2026-12-31", "fireworks"],
    ["2027-01-01", "fireworks"],
    ["2027-01-02", "snow"],
    ["2027-01-06", "snow"],
    ["2027-01-07", undefined],
    ["2027-07-15", undefined],
  ])
    // Without a zone behind it, a date with a time is read as local time.
    for (const time of ["00:00:00", "23:59:59"])
      assert.equal(effectOn(new Date(`${day}T${time}`)), effect, day);
});
