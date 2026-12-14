/**
 * A due date's chip, the way the app writes and colours it
 * (kanso-engine/src/tasks.rs and crates/kanso-app/src/due.rs): overdue in
 * red with its day, today in the link colour, tomorrow and later in grey,
 * and a done task's date struck through.
 */
import { dayFrom } from "./notes";

export type DueTone = "overdue" | "today" | "plain" | "done";

/** "Tue 26 May": the short day the app's chips use. */
export function shortDay(due: string): string {
  const [y, m, d] = due.split("-").map(Number);
  return new Date(y as number, (m as number) - 1, d).toLocaleDateString("en-GB", { weekday: "short", day: "numeric", month: "short" });
}

export function dueChip(due: string, time: string | undefined, checked: boolean, today: Date): { label: string; tone: DueTone } {
  const at = time ? ` ${time}` : "";
  const now = dayFrom(today, 0);
  if (checked) return { label: `${shortDay(due)}${at}`, tone: "done" };
  if (due < now) return { label: `Overdue · ${shortDay(due)}`, tone: "overdue" };
  if (due === now) return { label: `Today${at}`, tone: "today" };
  if (due === dayFrom(today, 1)) return { label: `Tomorrow${at}`, tone: "plain" };
  return { label: `${shortDay(due)}${at}`, tone: "plain" };
}

/** The chip's colours, as Tailwind classes. */
export const DUE_TONES: Readonly<Record<DueTone, string>> = {
  overdue: "bg-bad/16 text-bad",
  today: "bg-link/16 text-link",
  plain: "bg-fill text-fg-2",
  done: "bg-fill/60 text-fg-3 line-through",
};
