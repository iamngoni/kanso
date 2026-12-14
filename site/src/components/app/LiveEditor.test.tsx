/** Tests for LiveEditor's replaceLines: swapping a run of lines for new text, checked by a property against a plain splice. */
import fc from "fast-check";
import { describe, expect, it } from "vitest";
import { replaceLines } from "./LiveEditor";

describe("replaceLines", () => {
  it("replaces the lines asked for and keeps the rest", () => {
    expect(replaceLines("a\nb\nc", 1, 1, "B\nB2")).toBe("a\nB\nB2\nc");
    expect(replaceLines("a\nb", 2, 0, "c")).toBe("a\nb\nc");
    expect(replaceLines("", 0, 1, "x")).toBe("x");
  });

  it("is a splice of the note's lines", () => {
    fc.assert(
      fc.property(fc.array(fc.string({ maxLength: 4 }).filter((l) => !l.includes("\n")), { minLength: 1, maxLength: 8 }), fc.nat(8), fc.nat(4), fc.string({ maxLength: 10 }), (lines, at, count, text) => {
        const start = Math.min(at, lines.length);
        const out = replaceLines(lines.join("\n"), start, count, text).split("\n");
        const expected = [...lines];
        expected.splice(start, count, ...text.split("\n"));
        return out.join("\n") === expected.join("\n");
      }),
    );
  });
});
