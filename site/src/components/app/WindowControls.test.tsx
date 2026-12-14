/** Tests for the window's buttons: decorative without a window, then fill the page, back to the page, and the close button's jokes. */
import { act, fireEvent, render, screen } from "@testing-library/react";
import { webcrypto } from "node:crypto";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { KansoWindow } from "./KansoWindow";
import { CLOSE_ERRORS, TrafficLights } from "./WindowControls";

beforeEach(() => {
  vi.stubGlobal("crypto", webcrypto);
  vi.stubGlobal("CSS", { escape: (s: string) => s });
  Element.prototype.scrollTo = vi.fn() as unknown as typeof Element.prototype.scrollTo;
});
afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
  delete (document as { startViewTransition?: unknown }).startViewTransition;
});

describe("TrafficLights", () => {
  it("is decoration when there's no window to work", () => {
    const { container } = render(<TrafficLights />);
    expect(container.firstElementChild).toHaveAttribute("aria-hidden", "true");
    expect(screen.queryByRole("button")).toBeNull();
  });
});

describe("the window's buttons", () => {
  const region = () => screen.getByRole("region", { name: "Kanso, running in your browser" });
  const lights = () => screen.getAllByRole("group", { name: "Window" })[0] as HTMLElement;
  const button = (name: string) => lights().querySelector(`[aria-label="${name}"]`) as HTMLButtonElement;

  it("green fills the page and stops it scrolling; yellow and Escape put it back", () => {
    render(<KansoWindow today={new Date(2026, 9, 20)} />);
    expect(button("Back to the page")).toBeDisabled();
    fireEvent.click(button("Fill the page"));
    expect(region()).toHaveAttribute("data-expanded", "true");
    expect(region()).toHaveClass("fixed");
    expect(document.body.style.overflow).toBe("hidden");
    expect(button("Window fills the page")).toHaveAttribute("aria-pressed", "true");
    fireEvent.click(button("Back to the page"));
    expect(region()).toHaveAttribute("data-expanded", "false");
    expect(document.body.style.overflow).toBe("");
    fireEvent.click(button("Fill the page"));
    fireEvent.keyDown(window, { key: "Escape" });
    expect(region()).toHaveAttribute("data-expanded", "false");
  });

  it("red never closes the window, telling a different joke each time", () => {
    render(<KansoWindow today={new Date(2026, 9, 20)} />);
    const seen: string[] = [];
    for (let i = 0; i < CLOSE_ERRORS.length + 1; i++) {
      fireEvent.click(button("Close window"));
      const alert = screen.getByRole("alertdialog");
      seen.push(alert.querySelector("h2")?.textContent ?? "");
      expect(screen.getByRole("button", { name: "OK" })).toHaveFocus();
      if (i % 2 === 0) fireEvent.click(screen.getByRole("button", { name: "OK" }));
      else fireEvent.keyDown(alert, { key: "Escape" });
      expect(screen.queryByRole("alertdialog")).toBeNull();
      expect(region()).toBeInTheDocument();
    }
    expect(seen.slice(0, CLOSE_ERRORS.length)).toEqual(CLOSE_ERRORS.map((e) => e.title));
    expect(seen.at(-1)).toBe(CLOSE_ERRORS[0]?.title);
  });

  describe("with motion", () => {
    beforeEach(() => {
      vi.stubGlobal("matchMedia", () => ({ matches: true, addEventListener() {}, removeEventListener() {} }));
    });

    it("grows and shrinks the window through a view transition where the browser has one", () => {
      const start = vi.fn((update: () => void) => update());
      (document as { startViewTransition?: unknown }).startViewTransition = start;
      render(<KansoWindow today={new Date(2026, 9, 20)} />);
      expect(region().style.viewTransitionName).toBe("kanso-window");
      fireEvent.click(button("Fill the page"));
      expect(start).toHaveBeenCalledTimes(1);
      expect(region()).toHaveAttribute("data-expanded", "true");
      fireEvent.keyDown(window, { key: "Escape" });
      expect(start).toHaveBeenCalledTimes(2);
      expect(region()).toHaveAttribute("data-expanded", "false");
    });

    it("still zooms without one", () => {
      render(<KansoWindow today={new Date(2026, 9, 20)} />);
      fireEvent.click(button("Fill the page"));
      expect(region()).toHaveAttribute("data-expanded", "true");
    });

    it("eases the joke in and back out before it goes", () => {
      vi.useFakeTimers();
      render(<KansoWindow today={new Date(2026, 9, 20)} />);
      fireEvent.click(button("Close window"));
      const backdrop = screen.getByTestId("close-error");
      expect(backdrop).toHaveAttribute("data-shown", "false");
      act(() => vi.advanceTimersByTime(50));
      expect(backdrop).toHaveAttribute("data-shown", "true");
      fireEvent.click(screen.getByRole("button", { name: "OK" }));
      expect(backdrop).toHaveAttribute("data-shown", "false");
      act(() => vi.advanceTimersByTime(250));
      expect(screen.queryByTestId("close-error")).toBeNull();
    });
  });
});
