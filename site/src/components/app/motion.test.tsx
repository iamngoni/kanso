import { act, render, renderHook, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { Collapse } from "./Collapse";
import { useMotion, useReveal } from "./motion";

function wantMotion(on: boolean) {
  const listeners = new Set<() => void>();
  const query = {
    matches: on,
    addEventListener: (_: string, fn: () => void) => listeners.add(fn),
    removeEventListener: (_: string, fn: () => void) => listeners.delete(fn),
  };
  vi.stubGlobal("matchMedia", () => query);
  return {
    set(next: boolean) {
      query.matches = next;
      act(() => listeners.forEach((fn) => fn()));
    },
    listeners,
  };
}

afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
});

describe("useMotion", () => {
  it("is off where the page can't ask (no matchMedia)", () => {
    vi.stubGlobal("matchMedia", undefined);
    expect(renderHook(() => useMotion()).result.current).toBe(false);
  });

  it("follows the reader's reduced motion setting as it changes", () => {
    const media = wantMotion(true);
    const { result, unmount } = renderHook(() => useMotion());
    expect(result.current).toBe(true);
    media.set(false);
    expect(result.current).toBe(false);
    unmount();
    expect(media.listeners.size).toBe(0);
  });
});

describe("useReveal", () => {
  it("simply follows open without motion", () => {
    vi.stubGlobal("matchMedia", undefined);
    const { result, rerender } = renderHook(({ open }) => useReveal(open), { initialProps: { open: false } });
    expect(result.current).toEqual({ mounted: false, shown: false });
    rerender({ open: true });
    expect(result.current).toEqual({ mounted: true, shown: true });
  });

  it("mounts closed, shows a frame later, and unmounts once it has eased out", () => {
    vi.useFakeTimers();
    wantMotion(true);
    const { result, rerender } = renderHook(({ open }) => useReveal(open, 200), { initialProps: { open: false } });
    rerender({ open: true });
    expect(result.current).toEqual({ mounted: true, shown: false });
    act(() => vi.advanceTimersByTime(50));
    expect(result.current).toEqual({ mounted: true, shown: true });
    rerender({ open: false });
    expect(result.current).toEqual({ mounted: true, shown: false });
    act(() => vi.advanceTimersByTime(199));
    expect(result.current.mounted).toBe(true);
    act(() => vi.advanceTimersByTime(1));
    expect(result.current).toEqual({ mounted: false, shown: false });
  });

  it("drops a pending show when closed again before it lands", () => {
    vi.useFakeTimers();
    wantMotion(true);
    const { result, rerender } = renderHook(({ open }) => useReveal(open), { initialProps: { open: false } });
    rerender({ open: true });
    rerender({ open: false });
    act(() => vi.advanceTimersByTime(500));
    expect(result.current).toEqual({ mounted: false, shown: false });
  });
});

describe("Collapse", () => {
  it("renders nothing shut and its content open, marking the state", () => {
    vi.stubGlobal("matchMedia", undefined);
    const { rerender, container } = render(<Collapse open={false}>inside</Collapse>);
    expect(screen.queryByText("inside")).toBeNull();
    rerender(
      <Collapse open className="grid">
        inside
      </Collapse>,
    );
    expect(screen.getByText("inside")).toHaveClass("grid");
    expect(container.firstElementChild).toHaveAttribute("data-shown", "true");
  });

  it("keeps the content, inert, while it folds away", () => {
    vi.useFakeTimers();
    wantMotion(true);
    const { rerender, container } = render(<Collapse open>inside</Collapse>);
    rerender(<Collapse open={false}>inside</Collapse>);
    expect(container.firstElementChild).toHaveAttribute("data-shown", "false");
    expect(container.firstElementChild).toHaveAttribute("inert");
    act(() => vi.advanceTimersByTime(220));
    expect(screen.queryByText("inside")).toBeNull();
  });
});
