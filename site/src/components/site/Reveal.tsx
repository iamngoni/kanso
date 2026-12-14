/**
 * Shows its children as they scroll into view: a short rise and fade, once.
 * Without IntersectionObserver (or before hydration) the content is simply
 * there; under prefers-reduced-motion the CSS shows it without moving.
 */
import { type ElementType, type ReactNode, useEffect, useRef, useState } from "react";
import { cn } from "../../lib/cn";

export interface RevealProps {
  children: ReactNode;
  className?: string | undefined;
  /** Delays this one by `step` × 90 ms, for a row that arrives in turn. */
  step?: number;
  as?: ElementType;
}

export function Reveal({ children, className, step = 0, as: Tag = "div" }: RevealProps) {
  const ref = useRef<HTMLElement>(null);
  // Shown until the observer says otherwise, so a page without scripts has
  // everything on it.
  const [shown, setShown] = useState(true);

  useEffect(() => {
    const el = ref.current;
    if (!el || typeof IntersectionObserver === "undefined") return;
    const rect = el.getBoundingClientRect();
    if (rect.top < window.innerHeight) return; // already on screen: leave it be
    setShown(false);
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some((e) => e.isIntersecting)) {
          setShown(true);
          observer.disconnect();
        }
      },
      { rootMargin: "0px 0px -8% 0px" },
    );
    observer.observe(el);
    return () => observer.disconnect();
  }, []);

  return (
    <Tag ref={ref} data-shown={shown} className={cn("reveal", className)} style={{ "--step": step } as React.CSSProperties}>
      {children}
    </Tag>
  );
}
