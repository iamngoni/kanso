/**
 * Tests for splitAccent: the three parts always join back into the text,
 * the middle is the accent whenever the accent is in the text (its last
 * occurrence), and an absent or empty accent leaves the text whole.
 */
import fc from "fast-check";
import { describe, expect, it } from "vitest";
import { splitAccent } from "./accent";

describe("splitAccent", () => {
  it("splits around the accent words", () => {
    expect(splitAccent("Sealed before it leaves.", "before it leaves.")).toEqual(["Sealed ", "before it leaves.", ""]);
    expect(splitAccent("Your day, gathered from your notes.", "gathered")).toEqual(["Your day, ", "gathered", " from your notes."]);
  });

  it("leaves the text whole when the accent is missing or empty", () => {
    expect(splitAccent("Plain", "absent")).toEqual(["Plain", "", ""]);
    expect(splitAccent("Plain", "")).toEqual(["Plain", "", ""]);
  });

  it("always joins back into the text (property)", () => {
    fc.assert(
      fc.property(fc.string(), fc.string(), (text, accent) => {
        expect(splitAccent(text, accent).join("")).toBe(text);
      }),
    );
  });

  it("picks out the accent's last occurrence whenever it is there (property)", () => {
    fc.assert(
      fc.property(fc.string(), fc.string({ minLength: 1 }), fc.string(), (before, accent, after) => {
        const text = before + accent + after;
        const [head, words, tail] = splitAccent(text, accent);
        expect(words).toBe(accent);
        expect(head.length).toBe(text.lastIndexOf(accent));
        expect(tail.includes(accent)).toBe(false);
      }),
    );
  });
});
