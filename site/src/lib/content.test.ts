/**
 * Guards on the home page's content data: the chapters (unique ids, shots
 * with alt text and sizes, accents found in their titles), the spec sheet
 * and its ledger, and the questions (unique ids, answers, links to pages
 * that exist).
 */
import { describe, expect, it } from "vitest";
import { splitAccent } from "./accent";
import { CHAPTERS } from "./chapters";
import { QUESTIONS } from "./faq";
import { CANNOT_SEE, CAN_SEE } from "./privacy";
import { AS_OF, LEDGER, SPECS } from "./specs";

describe("CHAPTERS", () => {
  it("are numbered in order, with unique ids", () => {
    expect(CHAPTERS.map((c) => c.number)).toEqual(CHAPTERS.map((_, i) => String(i + 1).padStart(2, "0")));
    expect(new Set(CHAPTERS.map((c) => c.id)).size).toBe(CHAPTERS.length);
  });

  it("set their accent in their title, with points and shots", () => {
    for (const chapter of CHAPTERS) {
      expect(splitAccent(chapter.title, chapter.accent)[1]).toBe(chapter.accent);
      expect(chapter.points.length).toBeGreaterThan(2);
      expect(chapter.shots.length).toBeGreaterThan(1);
      expect(new Set(chapter.shots.map((s) => s.tab)).size).toBe(chapter.shots.length);
      for (const { shot } of chapter.shots) {
        expect(shot.name).toMatch(/^[a-z][a-z0-9-]*$/);
        expect(shot.alt.length).toBeGreaterThan(10);
        expect(shot.width).toBeGreaterThan(0);
        expect(shot.height).toBeGreaterThan(0);
      }
    }
  });
});

describe("SPECS", () => {
  it("name each part once, with a sentence and terms", () => {
    expect(new Set(SPECS.map((s) => s.part)).size).toBe(SPECS.length);
    for (const spec of SPECS) {
      expect(spec.detail).toMatch(/\.$/);
      expect(spec.terms.length).toBeGreaterThan(0);
    }
    expect(LEDGER.length).toBeGreaterThan(2);
    expect(AS_OF).toMatch(/\d{4}/);
  });
});

describe("QUESTIONS", () => {
  it("have unique ids, a question and an answer, and link only to real pages", () => {
    expect(new Set(QUESTIONS.map((q) => q.id)).size).toBe(QUESTIONS.length);
    for (const q of QUESTIONS) {
      expect(q.question).toMatch(/\?$/);
      expect(q.answer.length).toBeGreaterThan(40);
      if (q.more) expect(["/price", "/privacy", "/help", "/download", "/releases"]).toContain(q.more.to);
    }
  });
});

describe("privacy lists", () => {
  it("say what the server can and can't see", () => {
    expect(CANNOT_SEE).toContain("Note titles or text");
    expect(CAN_SEE.map(([term]) => term)).toContain("The network");
  });
});
