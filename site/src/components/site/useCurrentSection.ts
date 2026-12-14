/**
 * Which of the given sections is being read: the last one whose top has
 * passed a line a quarter of the way down the window. For a contents list
 * that follows the reader. Null until the page has scrolled to one.
 */
import { useEffect, useState } from "react";

export function useCurrentSection(ids: readonly string[]): string | null {
  const [current, setCurrent] = useState<string | null>(null);
  const key = ids.join(" ");

  useEffect(() => {
    const list = key.split(" ");
    const update = () => {
      const line = window.innerHeight / 4;
      let found: string | null = null;
      for (const id of list) {
        const el = document.getElementById(id);
        if (el && el.getBoundingClientRect().top <= line) found = id;
      }
      setCurrent(found);
    };
    update();
    window.addEventListener("scroll", update, { passive: true });
    window.addEventListener("resize", update);
    return () => {
      window.removeEventListener("scroll", update);
      window.removeEventListener("resize", update);
    };
  }, [key]);

  return current;
}
