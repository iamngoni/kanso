/** A note's status as the app draws it (theme.rs): Active, On hold, Completed, Dropped, each a Lucide glyph in its colour. */
import { CircleCheck, CircleDot, CirclePause, CircleX } from "lucide-react";
import type { Status } from "../../lib/notes";

const GLYPHS = {
  active: { Icon: CircleDot, tone: "text-accent" },
  "on-hold": { Icon: CirclePause, tone: "text-warn" },
  completed: { Icon: CircleCheck, tone: "text-ok" },
  dropped: { Icon: CircleX, tone: "text-fg-3" },
} as const;

export function StatusGlyph({ status, className = "size-[15px]" }: { status: Status; className?: string }) {
  const { Icon, tone } = GLYPHS[status];
  return <Icon aria-hidden="true" className={`${className} ${tone}`} strokeWidth={1.7} />;
}
