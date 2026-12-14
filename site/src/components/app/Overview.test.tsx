/** Tests for Overview: the greeting by hour, the day's summary in words, the empty day, and its callbacks. */
import { fireEvent, render, screen } from "@testing-library/react";
import fc from "fast-check";
import { describe, expect, it, vi } from "vitest";
import { type Note, dayFrom } from "../../lib/notes";
import { Overview, greeting, summary } from "./Overview";

const TODAY = new Date(2026, 9, 20, 15);

describe("greeting", () => {
  it.each([
    [0, "Good morning"],
    [11, "Good morning"],
    [12, "Good afternoon"],
    [17, "Good afternoon"],
    [18, "Good evening"],
    [23, "Good evening"],
  ])("at %i is %s", (hour, text) => expect(greeting(hour)).toBe(text));
});

describe("summary", () => {
  it.each([
    [0, 0, "Nothing due today."],
    [1, 0, "One task today."],
    [1, 1, "One task today, and it's late."],
    [3, 3, "Three tasks today, all of them late."],
    [4, 2, "Four tasks today, two of them late."],
    [12, 1, "12 tasks today, one of them late."],
  ])("of %i with %i late reads %j", (total, late, text) => expect(summary(total, late)).toBe(text));

  it("is one sentence for any count", () => {
    fc.assert(
      fc.property(fc.nat(40), fc.nat(40), (a, b) => {
        const [late, total] = a <= b ? [a, b] : [b, a];
        const text = summary(total, late);
        return /^[A-Z0-9].*\.$/.test(text) && (late === 0 || total === 0 || text.includes("late"));
      }),
    );
  });
});

describe("Overview", () => {
  const notes: Note[] = [
    { id: "a", notebook: "Home", edited: 10, body: `# Chores\n\n- [ ] Bins @${dayFrom(TODAY, 0)}\n- [x] Done @${dayFrom(TODAY, -1)}` },
    { id: "b", notebook: "Work", edited: 1, body: "# Notes\n\nSome text." },
  ];

  it("lists today's tasks, picks up recent notes, and says good afternoon", () => {
    const onToggle = vi.fn();
    const onOpen = vi.fn();
    render(<Overview notes={notes} today={TODAY} onToggle={onToggle} onOpen={onOpen} />);
    expect(screen.getByRole("heading", { name: "Good afternoon" })).toBeInTheDocument();
    expect(screen.getByText("One task today.")).toBeInTheDocument();
    expect(screen.queryByText("Done")).toBeNull();
    fireEvent.click(screen.getByRole("checkbox", { name: "Mark as done: Bins" }));
    expect(onToggle).toHaveBeenCalledWith("a", 2);
    fireEvent.click(screen.getByText("Bins"));
    expect(onOpen).toHaveBeenLastCalledWith("a");
    fireEvent.click(screen.getByText("Notes"));
    expect(onOpen).toHaveBeenLastCalledWith("b");
    expect(screen.getByText("Work · 1 min ago")).toBeInTheDocument();
  });

  it("says when nothing is due", () => {
    render(<Overview notes={[notes[1] as Note]} today={TODAY} onToggle={vi.fn()} onOpen={vi.fn()} />);
    expect(screen.getByText("Nothing due today.")).toBeInTheDocument();
    expect(screen.getByText(/Give a task a date with @/)).toBeInTheDocument();
  });
});
