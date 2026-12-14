/**
 * Tests for the comparison data: every row answers for every app, Kanso's
 * column is all marked yes (it is Kanso's own claims, from its README), each
 * competitor has a vendor source over HTTPS, and yesCount counts rows.
 */
import fc from "fast-check";
import { describe, expect, it } from "vitest";
import { APPS, CHECKED_ON, ROWS, type Row, SOURCES, yesCount } from "./compare";

describe("compare", () => {
  it("answers every row for every app, with a label and text", () => {
    expect(ROWS.length).toBeGreaterThan(5);
    for (const row of ROWS) {
      expect(row.label.trim()).not.toBe("");
      for (const app of APPS) {
        expect(row.cells).toHaveProperty(app);
        const cell = row.cells[app];
        if (cell !== null) {
          expect(cell.text.trim()).not.toBe("");
          expect(["yes", "no", "partly", undefined]).toContain(cell.tone);
        }
      }
    }
    expect(new Set(ROWS.map((r) => r.label)).size).toBe(ROWS.length);
  });

  it("marks every Kanso cell yes", () => {
    expect(yesCount("Kanso")).toBe(ROWS.length);
  });

  it("names a vendor source over HTTPS for every other app", () => {
    for (const app of APPS.filter((a) => a !== "Kanso")) {
      expect(SOURCES.some((s) => s.app === app)).toBe(true);
    }
    for (const source of SOURCES) expect(source.url).toMatch(/^https:\/\//);
    expect(CHECKED_ON).toMatch(/\d{1,2} \w+ \d{4}/);
  });

  it("counts yes cells, never more than there are rows (property)", () => {
    const tone = fc.constantFrom("yes" as const, "no" as const, "partly" as const);
    const cell = fc.option(fc.record({ text: fc.string({ minLength: 1 }), tone }), { nil: null });
    const row = fc.record({
      label: fc.string(),
      cells: fc.record(Object.fromEntries(APPS.map((a) => [a, cell])) as Record<(typeof APPS)[number], typeof cell>),
    });
    fc.assert(
      fc.property(fc.array(row), (rows) => {
        for (const app of APPS) {
          const n = yesCount(app, rows as Row[]);
          expect(n).toBe(rows.filter((r) => r.cells[app]?.tone === "yes").length);
          expect(n).toBeLessThanOrEqual(rows.length);
        }
      }),
    );
  });
});
