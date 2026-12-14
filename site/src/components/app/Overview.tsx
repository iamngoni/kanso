/**
 * Overview, as the app opens on it: the date and a greeting, a line on the
 * day's tasks, the tasks due today or late (tick them here), and the notes
 * to pick up where you left off.
 */
import { Bell } from "lucide-react";
import { cn } from "../../lib/cn";
import { snippet, title } from "../../lib/markdown";
import { type Note, dayFrom } from "../../lib/notes";
import { editedSince } from "../../lib/when";
import { groupOf, taskRows } from "./TasksView";

export interface OverviewProps {
  notes: readonly Note[];
  today: Date;
  onToggle: (id: string, line: number) => void;
  onOpen: (id: string) => void;
}

export function greeting(hour: number): string {
  if (hour < 12) return "Good morning";
  if (hour < 18) return "Good afternoon";
  return "Good evening";
}

const WORDS = ["No", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine"];
const word = (n: number) => WORDS[n] ?? String(n);

/** The line under the greeting: how many tasks today, and how many are late. */
export function summary(total: number, late: number): string {
  if (total === 0) return "Nothing due today.";
  const tasks = `${word(total)} ${total === 1 ? "task" : "tasks"} today`;
  if (late === 0) return `${tasks}.`;
  if (late === total) return `${tasks}, ${total === 1 ? "and it's" : "all of them"} late.`;
  return `${tasks}, ${word(late).toLowerCase()} of them late.`;
}

function daysLate(due: string, today: Date): number {
  const [y, m, d] = due.split("-").map(Number);
  const then = new Date(y as number, (m as number) - 1, d);
  const now = new Date(today.getFullYear(), today.getMonth(), today.getDate());
  return Math.round((now.getTime() - then.getTime()) / 86_400_000);
}

export function Overview({ notes, today, onToggle, onOpen }: OverviewProps) {
  const now = dayFrom(today, 0);
  const due = taskRows(notes).filter((t) => {
    const g = groupOf(t, now);
    return g === "Overdue" || g === "Today";
  });
  const late = due.filter((t) => groupOf(t, now) === "Overdue").length;
  const recent = [...notes].sort((a, b) => a.edited - b.edited).slice(0, 3);
  const date = today.toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" });

  return (
    <div className="mx-auto max-w-[38rem] px-6 py-10 font-[family-name:var(--font-ui)] @min-[45rem]:px-10" data-testid="overview">
      <p className="text-[11.5px] font-semibold tracking-wide text-fg-3 uppercase">{date}</p>
      <h2 className="mt-2 text-[2rem] leading-tight font-bold tracking-tight text-fg">{greeting(today.getHours())}</h2>
      <p className="mt-3 text-[15px] text-fg-2">{summary(due.length, late)}</p>

      <section className="mt-8 border-t border-line pt-6">
        <h3 className="text-[14px] font-semibold text-fg">
          Today <span className="ml-1 font-normal text-fg-3">{due.length}</span>
        </h3>
        {due.length === 0 ? (
          <p className="mt-3 text-[13px] text-fg-3">Nothing due. Give a task a date with @ and it shows up here.</p>
        ) : (
          <ul className="mt-3 grid gap-3">
            {due.map((row) => {
              const lateBy = row.due ? daysLate(row.due, today) : 0;
              return (
                <li key={`${row.id}:${row.line}`} className="grid grid-cols-[4rem_auto_1fr] items-start gap-x-2.5 text-[14px]">
                  <span className={cn("pt-px text-right text-[12.5px]", lateBy > 0 ? "font-semibold text-warn" : "text-fg-3")}>
                    {lateBy > 0 ? `${lateBy}d late` : "Today"}
                  </span>
                  <button
                    type="button"
                    role="checkbox"
                    aria-checked={false}
                    aria-label={`Mark as done: ${row.text}`}
                    onClick={() => onToggle(row.id, row.line)}
                    className="mt-[3px] size-[15px] cursor-pointer rounded-full border-[1.5px] border-fg-3 hover:border-accent"
                  />
                  <button type="button" onClick={() => onOpen(row.id)} className="min-w-0 cursor-pointer text-left">
                    <span className="block text-fg">{row.text}</span>
                    <span className="block text-[12.5px] text-fg-3">{row.note}</span>
                  </button>
                </li>
              );
            })}
          </ul>
        )}
      </section>

      <section className="mt-8 border-t border-line pt-6">
        <h3 className="text-[14px] font-semibold text-fg">Pick up where you left off</h3>
        <ul className="mt-3 grid gap-4">
          {recent.map((note) => (
            <li key={note.id}>
              <button type="button" onClick={() => onOpen(note.id)} className="block w-full cursor-pointer text-left">
                <span className="flex items-baseline gap-3">
                  <span className="min-w-0 flex-1 truncate text-[14px] font-semibold text-fg">{title(note.body)}</span>
                  <span className="shrink-0 text-[12px] text-fg-3">
                    {note.notebook} · {editedSince(note.edited, today)}
                  </span>
                </span>
                <span className="mt-0.5 line-clamp-2 text-[13px] text-fg-2">{snippet(note.body)}</span>
              </button>
            </li>
          ))}
        </ul>
      </section>
      <p className="mt-8 flex items-center gap-1.5 text-[12px] text-fg-3">
        <Bell className="size-3.5" aria-hidden="true" /> In the app, tasks with a time remind you when they're due.
      </p>
    </div>
  );
}
