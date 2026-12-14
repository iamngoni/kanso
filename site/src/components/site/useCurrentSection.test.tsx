/** Tests for useCurrentSection: the last section past the line is current, none before any is, it follows scrolling, and it stops listening on unmount. */
import { act, renderHook } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { useCurrentSection } from "./useCurrentSection";

const tops: Record<string, number> = {};
const add = (id: string, top: number) => {
  const el = document.createElement("section");
  el.id = id;
  el.getBoundingClientRect = () => ({ top: tops[id] ?? top }) as DOMRect;
  tops[id] = top;
  document.body.append(el);
};

afterEach(() => {
  document.body.innerHTML = "";
  vi.restoreAllMocks();
});

describe("useCurrentSection", () => {
  it("follows the reader down the page", () => {
    Object.defineProperty(window, "innerHeight", { value: 800, configurable: true });
    add("a", 500);
    add("b", 900);
    const { result, unmount } = renderHook(() => useCurrentSection(["a", "b", "missing"]));
    expect(result.current).toBeNull();
    tops.a = 100;
    act(() => void window.dispatchEvent(new Event("scroll")));
    expect(result.current).toBe("a");
    tops.b = 150;
    act(() => void window.dispatchEvent(new Event("resize")));
    expect(result.current).toBe("b");
    const remove = vi.spyOn(window, "removeEventListener");
    unmount();
    expect(remove).toHaveBeenCalledWith("scroll", expect.any(Function));
  });
});
