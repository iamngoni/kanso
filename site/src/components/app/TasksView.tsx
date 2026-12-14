/**
 * Tasks, in the list column as the app shows them: every checkbox from every
 * note, under Overdue, Today, Upcoming, No date and Done, each heading
 * folding away. A row shows the task, its note and notebook, and its due
 * chip. Ticking one here ticks it in its note; clicking it, or Return,
 * opens the note beside; Space ticks the focused one, as the foot says.
 */
import { Check, ChevronDown } from "lucide-react";
import { Collapse } from "./Collapse";
import { useState } from "react";
import { cn } from "../../lib/cn";
import { tasks, title } from "../../lib/markdown";
import { type Note, dayFrom } from "../../lib/notes";
import { DueChip } from "./DueChip";
import { ListFooter, ListHeader } from "./NoteList";


export interface TaskRow {
  readonly id: string;
  readonly note: string;
  readonly notebook: string;
  readonly line: number;
  readonly text: string;
  readonly due: string | null;
  readonly time?: string;
  readonly checked: boolean;
}

export type Group = "Overdue" | "Today" | "Upcoming" | "No date" | "Done";
export const GROUPS: readonly Group[] = ["Overdue", "Today", "Upcoming", "No date", "Done"];

/** Which heading a task sits under, given today's date as `YYYY-MM-DD`. */
export function groupOf(task: Pick<TaskRow, "due" | "checked">, today: string): Group {
  if (task.checked) return "Done";
  if (task.due === null) return "No date";
  if (task.due < today) return "Overdue";
  if (task.due === today) return "Today";
  return "Upcoming";
}

export function taskRows(notes: readonly Note[]): TaskRow[] {
  return notes.flatMap((note) => tasks(note.body).map((t) => ({ id: note.id, note: title(note.body), notebook: note.notebook, ...t })));
}

export interface TasksViewProps {
  notes: readonly Note[];
  today: Date;
  /** The note open beside the list, to mark its tasks. */
  selected?: string;
  onToggle: (id: string, line: number) => void;
  onOpen: (id: string) => void;
  /** In server view, how the server holds a piece of text. */
  sealed?: ((text: string) => string) | undefined;
}

export function TasksView({ notes, today, selected, onToggle, onOpen, sealed }: TasksViewProps) {
  const show = (text: string, max: number) => (sealed ? sealed(text).slice(0, max) : text);
  const now = dayFrom(today, 0);
  const rows = taskRows(notes);
  const [folded, setFolded] = useState<ReadonlySet<Group>>(() => new Set<Group>(["Done"]));
  const open = rows.filter((r) => !r.checked).length;
  return (
    <div className="flex h-full flex-col bg-list" data-testid="tasks-view">
      <ListHeader heading="Tasks" count={open} chevron={false} />
      <div className="min-h-0 flex-1 overflow-y-auto px-2 pb-3">
        {GROUPS.map((group) => {
          const inGroup = rows.filter((r) => groupOf(r, now) === group);
          if (inGroup.length === 0) return null;
          const shut = folded.has(group);
          return (
            <section key={group}>
              <h3>
                <button
                  type="button"
                  aria-expanded={!shut}
                  onClick={() =>
                    setFolded((prev) => {
                      const next = new Set(prev);
                      if (shut) next.delete(group);
                      else next.add(group);
                      return next;
                    })
                  }
                  className={cn(
                    "flex h-[30px] w-full cursor-pointer items-center gap-1.5 rounded-md px-2.5 pt-1 text-left text-[13px]",
                    group === "Overdue" ? "text-bad" : "text-fg-2",
                  )}
                >
                  <ChevronDown className={cn("size-[13px] transition-transform", shut && "-rotate-90")} />
                  {group} <span className={group === "Overdue" ? "" : "text-fg-3"}>{inGroup.length}</span>
                </button>
              </h3>
              <Collapse open={!shut}>
                <ul className="grid grid-cols-[minmax(0,1fr)]">
                  {inGroup.map((row) => (
                    <li
                      key={`${row.id}:${row.line}`}
                      tabIndex={0}
                      onKeyDown={(event) => {
                        if (event.target !== event.currentTarget) return;
                        if (event.key === " " && !sealed) {
                          event.preventDefault();
                          onToggle(row.id, row.line);
                        } else if (event.key === "Enter") onOpen(row.id);
                      }}
                      className={cn(
                        "flex min-w-0 items-start gap-2.5 rounded-md px-2.5 py-2 outline-none focus-visible:ring-1 focus-visible:ring-accent",
                        row.id === selected ? "bg-row" : "hover:bg-row-hover",
                      )}
                    >
                      <button
                        type="button"
                        role="checkbox"
                        aria-checked={row.checked}
                        aria-label={`${row.checked ? "Mark as not done" : "Mark as done"}: ${row.text}`}
                        disabled={sealed !== undefined}
                        onClick={() => onToggle(row.id, row.line)}
                        className={cn(
                          "mt-[2px] grid size-4 shrink-0 cursor-pointer place-items-center rounded-full border-[1.5px] transition-colors",
                          row.checked ? "border-link bg-link text-editor" : "border-fg-3 hover:border-link",
                        )}
                      >
                        {row.checked && <Check className="size-2.5" strokeWidth={3.5} />}
                      </button>
                      <button type="button" tabIndex={-1} onClick={() => onOpen(row.id)} className="min-w-0 flex-1 cursor-pointer text-left">
                        <span className="flex items-center gap-2">
                          <span
                            className={cn(
                              "min-w-0 flex-1 truncate text-[14px] leading-5",
                              sealed && "font-mono text-[11.5px]",
                              row.checked ? "text-fg-3 line-through" : "text-fg",
                            )}
                          >
                            {show(row.text, 22)}
                          </span>
                          {row.due && <DueChip due={row.due} time={row.time} checked={row.checked} today={today} className="text-[12px]" />}
                        </span>
                        <span className="block truncate text-[12.5px] leading-[18px] text-fg-3">
                          {show(row.note, 12)} · {show(row.notebook, 10)}
                        </span>
                      </button>
                    </li>
                  ))}
                </ul>
              </Collapse>
            </section>
          );
        })}
      </div>
      <ListFooter>
        <span className="px-2 text-[12px] text-fg-3">Space ticks off · Return opens the note</span>
      </ListFooter>
    </div>
  );
}
