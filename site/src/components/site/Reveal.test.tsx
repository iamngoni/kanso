/**
 * Tests for Reveal: shown at once without IntersectionObserver or when it
 * starts on screen; hidden below the fold until the observer sees it, then
 * shown and no longer observed; the step delay and the element it renders.
 */
import { act, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { Reveal } from "./Reveal";

let callback: IntersectionObserverCallback | null = null;
const disconnect = vi.fn();
class FakeObserver {
  constructor(cb: IntersectionObserverCallback) {
    callback = cb;
  }
  observe = vi.fn();
  disconnect = disconnect;
}

afterEach(() => {
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
  callback = null;
});

const belowFold = () => vi.spyOn(HTMLElement.prototype, "getBoundingClientRect").mockReturnValue({ top: 5000 } as DOMRect);

describe("Reveal", () => {
  it("is shown when there's no IntersectionObserver", () => {
    vi.stubGlobal("IntersectionObserver", undefined);
    render(<Reveal>Hello</Reveal>);
    expect(screen.getByText("Hello")).toHaveAttribute("data-shown", "true");
  });

  it("stays shown when it starts on screen", () => {
    vi.stubGlobal("IntersectionObserver", FakeObserver);
    render(<Reveal>On screen</Reveal>);
    expect(screen.getByText("On screen")).toHaveAttribute("data-shown", "true");
    expect(callback).toBeNull();
  });

  it("hides below the fold until it scrolls into view", () => {
    vi.stubGlobal("IntersectionObserver", FakeObserver);
    belowFold();
    const { unmount } = render(
      <Reveal as="section" step={2} className="x">
        Later
      </Reveal>,
    );
    const el = screen.getByText("Later");
    expect(el.tagName).toBe("SECTION");
    expect(el).toHaveClass("reveal", "x");
    expect(el.style.getPropertyValue("--step")).toBe("2");
    expect(el).toHaveAttribute("data-shown", "false");
    act(() => callback?.([{ isIntersecting: false } as IntersectionObserverEntry], {} as IntersectionObserver));
    expect(el).toHaveAttribute("data-shown", "false");
    act(() => callback?.([{ isIntersecting: true } as IntersectionObserverEntry], {} as IntersectionObserver));
    expect(el).toHaveAttribute("data-shown", "true");
    expect(disconnect).toHaveBeenCalled();
    unmount();
  });
});
