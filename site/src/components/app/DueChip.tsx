/** A due date as the app's chip: a calendar glyph and the day, coloured by how soon it is (lib/due). */
import { CalendarDays } from "lucide-react";
import { cn } from "../../lib/cn";
import { DUE_TONES, dueChip } from "../../lib/due";

export function DueChip({ due, time, checked = false, today, className }: { due: string; time?: string | undefined; checked?: boolean; today: Date; className?: string }) {
  const chip = dueChip(due, time, checked, today);
  return (
    <span className={cn("inline-flex h-[1.55em] shrink-0 items-center gap-[0.3em] rounded-[0.45em] px-[0.5em] align-[0.1em] text-[0.8em] font-medium whitespace-nowrap", DUE_TONES[chip.tone], className)}>
      <CalendarDays aria-hidden="true" className="size-[1em]" strokeWidth={1.8} />
      {chip.label}
    </span>
  );
}
