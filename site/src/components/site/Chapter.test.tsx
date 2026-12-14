/**
 * Tests for Chapter: its number, name, title with the accent, points and
 * keys; the tabs as a tablist with one panel shown; and moving between tabs
 * by click, arrow keys, Home and End (wrapping), with focus following.
 */
import { fireEvent, render, screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { CHAPTERS } from "../../lib/chapters";
import { Chapter } from "./Chapter";

const chapter = CHAPTERS[0] as (typeof CHAPTERS)[number];

describe("Chapter", () => {
  it("shows the chapter's words, with the accent in the serif", () => {
    const { container } = render(<Chapter chapter={chapter} flip />);
    expect(screen.getByRole("heading", { level: 3, name: chapter.title })).toBeInTheDocument();
    expect(container.querySelector(".accent")).toHaveTextContent(chapter.accent);
    expect(container.querySelector("section")).toHaveAttribute("id", chapter.id);
    for (const point of chapter.points) expect(screen.getByText(point.text)).toBeInTheDocument();
    expect(screen.getByText("⌘4")).toHaveClass("kbd");
  });

  it("shows one panel at a time and changes it by click and keys", () => {
    render(<Chapter chapter={chapter} />);
    const tabs = within(screen.getByRole("tablist")).getAllByRole("tab");
    expect(tabs).toHaveLength(chapter.shots.length);
    const visible = () => screen.getAllByRole("tabpanel").filter((p) => !p.hidden);
    expect(tabs[0]).toHaveAttribute("aria-selected", "true");
    expect(visible()).toHaveLength(1);

    fireEvent.click(tabs[2] as HTMLElement);
    expect(tabs[2]).toHaveAttribute("aria-selected", "true");
    expect(visible()[0]).toHaveAttribute("aria-labelledby", (tabs[2] as HTMLElement).id);

    fireEvent.keyDown(tabs[2] as HTMLElement, { key: "ArrowRight" });
    expect(tabs[3]).toHaveAttribute("aria-selected", "true");
    expect(document.activeElement).toBe(tabs[3]);
    fireEvent.keyDown(tabs[3] as HTMLElement, { key: "ArrowDown" });
    expect(tabs[0]).toHaveAttribute("aria-selected", "true");
    fireEvent.keyDown(tabs[0] as HTMLElement, { key: "ArrowLeft" });
    expect(tabs[3]).toHaveAttribute("aria-selected", "true");
    fireEvent.keyDown(tabs[3] as HTMLElement, { key: "Home" });
    expect(tabs[0]).toHaveAttribute("aria-selected", "true");
    fireEvent.keyDown(tabs[0] as HTMLElement, { key: "End" });
    expect(tabs[3]).toHaveAttribute("aria-selected", "true");
    fireEvent.keyDown(tabs[3] as HTMLElement, { key: "ArrowUp" });
    expect(tabs[2]).toHaveAttribute("aria-selected", "true");
    fireEvent.keyDown(tabs[2] as HTMLElement, { key: "a" });
    expect(tabs[2]).toHaveAttribute("aria-selected", "true");
  });
});
