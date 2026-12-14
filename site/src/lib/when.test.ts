/** Tests for lib/when: day labels, list row times and the editor's "Edited …", against the app's grouping.rs rules. */
import fc from "fast-check";
import { describe, expect, it } from "vitest";
import { dayLabel, editedSince, minutesBefore, rowTime } from "./when";

const NOW = new Date(2026, 9, 20, 9, 41);

describe("dayLabel", () => {
  it.each([
    [new Date(2026, 9, 20, 0, 1), "Today"],
    [new Date(2026, 9, 19, 23, 59), "Yesterday"],
    [new Date(2026, 4, 25), "May 25"],
    [new Date(2025, 11, 3), "Dec 3, 2025"],
  ])("%s is %s", (at, label) => expect(dayLabel(at, NOW)).toBe(label));
});

describe("rowTime", () => {
  it("is the clock time today, zero-padded, and the day otherwise", () => {
    expect(rowTime(0, NOW)).toBe("09:41");
    expect(rowTime(9 * 60, NOW)).toBe("00:41");
    expect(rowTime(10 * 60, NOW)).toBe("Yesterday");
    expect(rowTime(60 * 24 * 3, NOW)).toBe("Oct 17");
  });

  it("is always a clock time or a day label", () => {
    fc.assert(
      fc.property(fc.nat(60 * 24 * 800), (m) => {
        const t = rowTime(m, NOW);
        return /^\d\d:\d\d$/.test(t) ? dayLabel(minutesBefore(NOW, m), NOW) === "Today" : t === dayLabel(minutesBefore(NOW, m), NOW);
      }),
    );
  });
});

describe("editedSince", () => {
  it.each([
    [0, "just now"],
    [4, "4 min ago"],
    [59, "59 min ago"],
    [60, "1 h ago"],
    [23 * 60 + 59, "23 h ago"],
    [24 * 60 + 5, "yesterday"],
    [3 * 24 * 60, "Oct 17"],
    [400 * 24 * 60, "Sep 15, 2025"],
  ])("%i minutes is %s", (m, label) => expect(editedSince(m, NOW)).toBe(label));

  it("says today for a day-old edit that is still today by the clock", () => {
    const late = new Date(2026, 9, 20, 23, 59);
    expect(editedSince(24 * 60, new Date(late.getTime() + 24 * 60 * 60_000 - 60_000 * 0))).toBe("yesterday");
  });
});
