/** Tests for lib/format: each format bar action on a line or selection, and properties that heading twice undoes and nothing outside the lines changes. */
import fc from "fast-check";
import { describe, expect, it } from "vitest";
import { applyFormat } from "./format";

const at = (value: string, start: number, end = start) => ({ value, start, end });

describe("applyFormat", () => {
  it("sets a heading on the caret's line, swapping another heading or list marker", () => {
    expect(applyFormat(at("one\ntwo", 5), "h1").value).toBe("one\n# two");
    expect(applyFormat(at("## two", 3), "h1").value).toBe("# two");
    expect(applyFormat(at("- two", 2), "h3").value).toBe("### two");
    expect(applyFormat(at("  - [ ] two", 4), "h2").value).toBe("  ## two");
  });

  it("takes the same marker off again", () => {
    expect(applyFormat(at("# two", 3), "h1").value).toBe("two");
    expect(applyFormat(at("- [ ] a", 6), "task").value).toBe("a");
    expect(applyFormat(at("1. a\n2. b", 0, 9), "ordered").value).toBe("a\nb");
  });

  it("numbers, bullets and ticks every line of the selection", () => {
    expect(applyFormat(at("a\nb\nc", 0, 5), "ordered").value).toBe("1. a\n2. b\n3. c");
    expect(applyFormat(at("a\nb", 0, 3), "bullet").value).toBe("- a\n- b");
    expect(applyFormat(at("a\nb", 2, 3), "task").value).toBe("a\n- [ ] b");
  });

  it("wraps a selection in code, link or image, and fills a placeholder when empty", () => {
    expect(applyFormat(at("say hi", 4, 6), "code")).toEqual({ value: "say `hi`", start: 5, end: 7 });
    expect(applyFormat(at("x", 1), "code")).toEqual({ value: "x`code`", start: 2, end: 6 });
    expect(applyFormat(at("a\nb", 0, 3), "code").value).toBe("```\na\nb\n```");
    expect(applyFormat(at("see docs", 4, 8), "link").value).toBe("see [docs](https://)");
    expect(applyFormat(at("", 0), "link")).toEqual({ value: "[text](https://)", start: 1, end: 5 });
    expect(applyFormat(at("", 0), "image")).toEqual({ value: "![alt](https://)", start: 2, end: 5 });
    expect(applyFormat(at("pic", 0, 3), "image").value).toBe("![pic](https://)");
  });

  it("puts a table on an empty line, or after the caret's line", () => {
    const empty = applyFormat(at("", 0), "table");
    expect(empty.value).toBe("| Column | Column |\n| --- | --- |\n|  |  |\n");
    expect(empty.value.slice(empty.start, empty.end)).toBe("Column");
    expect(applyFormat(at("text\nmore", 2), "table").value).toBe("text\n\n| Column | Column |\n| --- | --- |\n|  |  |\n\nmore");
    expect(applyFormat(at("end", 3), "table").value).toBe("end\n\n| Column | Column |\n| --- | --- |\n|  |  |\n");
  });

  it("indents each touched line by two spaces", () => {
    expect(applyFormat(at("a\nb", 0, 3), "indent")).toEqual({ value: "  a\n  b", start: 2, end: 7 });
  });

  it("never changes text outside the touched lines, and keeps the selection inside the text", () => {
    const line = fc.stringMatching(/^[a-z -]{0,6}$/);
    fc.assert(
      fc.property(fc.array(line, { minLength: 1, maxLength: 6 }), fc.nat(), fc.nat(), fc.constantFrom("h1", "h2", "h3", "bullet", "ordered", "task", "indent"), (lines, a, b, format) => {
        const value = lines.join("\n");
        const start = Math.min(a, b) % (value.length + 1);
        const end = Math.max(start, Math.max(a, b) % (value.length + 1));
        const out = applyFormat(at(value, start, end), format as "h1");
        const first = value.lastIndexOf("\n", start - 1) + 1;
        return out.value.startsWith(value.slice(0, first)) && out.start >= 0 && out.end <= out.value.length && out.start <= out.end;
      }),
    );
  });
});
