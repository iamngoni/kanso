/** Tests for lib/due: the chip's words and tone for each kind of due date, as the app's tasks.rs decides them. */
import fc from "fast-check";
import { describe, expect, it } from "vitest";
import { DUE_TONES, dueChip, shortDay } from "./due";
import { dayFrom } from "./notes";

const TODAY = new Date(2026, 9, 20);
const day = (n: number) => dayFrom(TODAY, n);

describe("dueChip", () => {
  it.each([
    [day(-2), undefined, false, "Overdue · Sun 18 Oct", "overdue"],
    [day(0), "15:00", false, "Today 15:00", "today"],
    [day(0), undefined, false, "Today", "today"],
    [day(1), undefined, false, "Tomorrow", "plain"],
    [day(1), "09:30", false, "Tomorrow 09:30", "plain"],
    [day(6), undefined, false, "Mon 26 Oct", "plain"],
    [day(-2), "08:00", true, "Sun 18 Oct 08:00", "done"],
  ] as const)("%s %s done=%s reads %j, %s", (due, time, checked, label, tone) => {
    expect(dueChip(due, time, checked, TODAY)).toEqual({ label, tone });
  });

  it("is done whenever the task is, and has a tone with colours", () => {
    fc.assert(
      fc.property(fc.integer({ min: -400, max: 400 }), fc.boolean(), (n, checked) => {
        const chip = dueChip(day(n), undefined, checked, TODAY);
        return (chip.tone === "done") === checked && DUE_TONES[chip.tone].length > 0;
      }),
    );
  });

  it("writes the short day the app uses", () => {
    expect(shortDay("2026-05-26")).toBe("Tue 26 May");
  });
});
