/**
 * Tests for Sidebar and TrafficLights: the views with counts and the overdue
 * badge, notebooks, tags with counts, the active row, filter callbacks, the
 * new-note button, the server toggle, and sealed names in server view.
 */
import { fireEvent, render, screen, within } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { Sidebar, TrafficLights, overdueCount, same } from "./Sidebar";
import type { Filter } from "../../lib/library";
import type { Note } from "../../lib/notes";

const TODAY = new Date(2026, 9, 20);

const notes: Note[] = [
  { id: "a", notebook: "Start here", edited: 1, pinned: true, body: "# A\n\n- [ ] one @2026-10-18\n- [x] two #work" },
  { id: "b", notebook: "Privacy", edited: 2, body: "# B\n\n- [ ] three #work/sub" },
  { id: "c", notebook: "Privacy", edited: 20_000, body: "# C #home" },
];

const setup = (over: { filter?: Filter; server?: boolean } = {}) => {
  const onFilter = vi.fn();
  const onNew = vi.fn();
  render(
    <Sidebar
      notes={notes}
      filter={over.filter ?? { kind: "all" }}
      server={over.server ?? false}
      today={TODAY}
      sealed={(t) => `k${t}-0123456789abcdef`}
      onFilter={onFilter}
      onNew={onNew}
    />,
  );
  return { onFilter, onNew, nav: within(screen.getByRole("navigation", { name: "Library" })) };
};

describe("Sidebar", () => {
  it("shows the views with counts: overview, all notes, pinned, recent, and tasks with the overdue count", () => {
    const { nav } = setup();
    expect(nav.getByRole("button", { name: "Overview" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "All Notes3" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "Pinned1" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "Recent2" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "Tasks1" })).toBeInTheDocument();
    expect(nav.getByTitle("1 overdue")).toBeInTheDocument();
  });

  it("counts overdue tasks only, and shows no badge when there are none", () => {
    expect(overdueCount(notes, TODAY)).toBe(1);
    expect(overdueCount(notes, new Date(2026, 9, 1))).toBe(0);
    render(
      <Sidebar notes={notes.slice(1)} filter={{ kind: "all" }} server={false} today={TODAY} sealed={(t) => t} onFilter={vi.fn()} onNew={vi.fn()} />,
    );
    expect(screen.getAllByRole("button", { name: "Tasks" })).toHaveLength(1);
  });

  it("asks for a new note, except in server view", () => {
    const { nav, onNew } = setup();
    fireEvent.click(nav.getByRole("button", { name: "Write a new note" }));
    expect(onNew).toHaveBeenCalledOnce();
  });

  it("disables the new-note button in server view", () => {
    const { nav } = setup({ server: true });
    expect(nav.getByRole("button", { name: "Write a new note" })).toBeDisabled();
  });

  it("lists every notebook with how many notes it holds", () => {
    const { nav } = setup();
    expect(nav.getByRole("button", { name: "Start here1" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "Privacy2" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "Personal0" })).toBeInTheDocument();
  });

  it("lists tags with their note counts", () => {
    const { nav } = setup();
    expect(nav.getByRole("button", { name: "#home1" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "#work1" })).toBeInTheDocument();
    expect(nav.getByRole("button", { name: "#work/sub1" })).toBeInTheDocument();
  });

  it("asks for the filter of whatever is clicked", () => {
    const { nav, onFilter } = setup();
    fireEvent.click(nav.getByRole("button", { name: "All Notes3" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "all" });
    fireEvent.click(nav.getByRole("button", { name: "Pinned1" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "pinned" });
    fireEvent.click(nav.getByRole("button", { name: "Tasks1" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "tasks" });
    fireEvent.click(nav.getByRole("button", { name: "Overview" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "overview" });
    fireEvent.click(nav.getByRole("button", { name: "Recent2" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "recent" });
    fireEvent.click(nav.getByRole("button", { name: "Privacy2" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "notebook", name: "Privacy" });
    fireEvent.click(nav.getByRole("button", { name: "#work1" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "tag", name: "work" });
  });

  it.each<[Filter, string]>([
    [{ kind: "all" }, "All Notes3"],
    [{ kind: "pinned" }, "Pinned1"],
    [{ kind: "tasks" }, "Tasks1"],
    [{ kind: "overview" }, "Overview"],
    [{ kind: "notebook", name: "Privacy" }, "Privacy2"],
  ])("marks only the row of %j as current", (filter, label) => {
    const { nav } = setup({ filter });
    const current = nav.getAllByRole("button").filter((b) => b.getAttribute("aria-current") === "true");
    expect(current.map((b) => b.getAttribute("aria-label") ?? b.textContent?.replace(/\s+/g, " ").trim())).toEqual([label]);
  });

  it("does not mark a different notebook as current when another is", () => {
    const { nav } = setup({ filter: { kind: "notebook", name: "Privacy" } });
    expect(nav.getByRole("button", { name: "Start here1" })).not.toHaveAttribute("aria-current");
  });

  it("presses the current tag only", () => {
    const { nav } = setup({ filter: { kind: "tag", name: "work" } });
    expect(nav.getByRole("button", { name: "#work1" })).toHaveAttribute("aria-pressed", "true");
    expect(nav.getByRole("button", { name: "#home1" })).toHaveAttribute("aria-pressed", "false");
    expect(nav.getByRole("button", { name: "All Notes3" })).not.toHaveAttribute("aria-current");
  });

  it("shows the account and its sync status at the foot", () => {
    const { nav } = setup();
    expect(nav.getByText("You")).toBeInTheDocument();
    expect(nav.getByText("Synced just now")).toBeInTheDocument();
  });

  it("lists the app-only views, asking for them by name", () => {
    const { nav, onFilter } = setup();
    for (const [label, view] of [
      ["Canvases0", "canvases"],
      ["Schedule", "schedule"],
      ["Open Loops0", "loops"],
      ["Shared with me0", "shared"],
    ] as const) {
      fireEvent.click(nav.getByRole("button", { name: label }));
      expect(onFilter).toHaveBeenLastCalledWith({ kind: "elsewhere", view });
    }
    fireEvent.click(nav.getByRole("button", { name: "Trash0" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "trash" });
  });

  it("folds the statuses away until Status is opened, then filters by one", () => {
    const { nav, onFilter } = setup({ filter: { kind: "status", status: "active" } });
    expect(nav.queryByRole("button", { name: /^Active/ })).toBeNull();
    fireEvent.click(nav.getByRole("button", { name: "Status" }));
    expect(nav.getByRole("button", { name: "Status" })).toHaveAttribute("aria-expanded", "true");
    expect(nav.getByRole("button", { name: "Active0" })).toHaveAttribute("aria-current", "true");
    fireEvent.click(nav.getByRole("button", { name: "On hold0" }));
    expect(onFilter).toHaveBeenLastCalledWith({ kind: "status", status: "on-hold" });
    fireEvent.click(nav.getByRole("button", { name: "Status" }));
    expect(nav.queryByRole("button", { name: /^Completed/ })).toBeNull();
  });

  it("tells filters apart by name, status and view", () => {
    expect(same({ kind: "elsewhere", view: "loops" }, { kind: "elsewhere", view: "shared" })).toBe(false);
    expect(same({ kind: "status", status: "active" }, { kind: "status", status: "active" })).toBe(true);
    expect(same({ kind: "all" }, { kind: "trash" })).toBe(false);
  });

  it("shows notebook and tag names as the server holds them in server view, not the real ones", () => {
    const { nav } = setup({ server: true });
    expect(nav.queryByText("Privacy")).toBeNull();
    expect(nav.getByText("kPrivacy-0123456789abcdef")).toBeInTheDocument();
    expect(nav.queryByText("#work")).toBeNull();
    expect(nav.getByRole("button", { name: "#kwork-01231" })).toBeInTheDocument(); // first ten characters of the sealed name
  });

  it("shows real names outside server view", () => {
    const { nav } = setup();
    expect(nav.queryByText(/0123456789/)).toBeNull();
  });

  it("draws the window's traffic lights as decoration", () => {
    const { container } = render(<TrafficLights />);
    expect(container.firstElementChild).toHaveAttribute("aria-hidden", "true");
    expect(container.querySelectorAll("span")).toHaveLength(3);
  });
});
