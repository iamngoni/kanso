/**
 * Motion for the demo window: whether the reader wants it, and a way for
 * anything that comes and goes (dialogs, popovers, the drawer, folding
 * sections, the inspector) to animate in and back out instead of popping.
 *
 * `useReveal(open)` gives `mounted` (render it at all) and `shown` (put it in
 * its open state). Opening mounts it closed and shows it a frame later, so
 * its CSS transition runs; closing hides it, then unmounts once the
 * transition is done. With reduced motion (or no matchMedia, as in tests)
 * both simply follow `open`.
 */
import { useEffect, useState, useSyncExternalStore } from "react";

const QUERY = "(prefers-reduced-motion: no-preference)";

/** True when the reader hasn't asked for reduced motion and the page can tell. */
export function useMotion(): boolean {
  return useSyncExternalStore(
    (notify) => {
      const query = window.matchMedia?.(QUERY);
      query?.addEventListener("change", notify);
      return () => query?.removeEventListener("change", notify);
    },
    () => window.matchMedia?.(QUERY).matches ?? false,
    () => false,
  );
}

/** How long the closing transitions run, in ms (kept in step with app.css). */
export const LEAVE_MS = 200;

export function useReveal(open: boolean, ms: number = LEAVE_MS): { mounted: boolean; shown: boolean } {
  const motion = useMotion();
  const [mounted, setMounted] = useState(open);
  const [shown, setShown] = useState(open);

  useEffect(() => {
    if (!motion) return;
    if (open) {
      setMounted(true);
      let second = 0;
      const first = requestAnimationFrame(() => {
        second = requestAnimationFrame(() => setShown(true));
      });
      return () => {
        cancelAnimationFrame(first);
        cancelAnimationFrame(second);
      };
    }
    setShown(false);
    const timer = setTimeout(() => setMounted(false), ms);
    return () => clearTimeout(timer);
  }, [open, motion, ms]);

  if (!motion) return { mounted: open, shown: open };
  return { mounted: mounted || open, shown: shown && open };
}
