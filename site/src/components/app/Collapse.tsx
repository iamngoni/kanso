/**
 * A section that folds: its height eases open and shut (a grid row going
 * between 0fr and 1fr) and its content stays until the fold has finished.
 */
import type { ReactNode } from "react";
import { useReveal } from "./motion";

export function Collapse({ open, children, className }: { open: boolean; children: ReactNode; className?: string }) {
  const { mounted, shown } = useReveal(open, 220);
  if (!mounted) return null;
  return (
    <div className="m-collapse" data-shown={shown} inert={!open}>
      <div className={className}>{children}</div>
    </div>
  );
}
