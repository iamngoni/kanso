/**
 * The note list, at the app's metrics (crates/kanso-app/src/note_list.rs): a
 * header with the view's name and count, a search field with its ⇧⌘F key,
 * the notes under Pinned, Today, Yesterday and each older day, and a foot
 * with New note and sort. A row has its status glyph, title, task progress,
 * pin and time ("09:41" today, then the day), and two lines of its text. In
 * server view the titles and text are shown as the server holds them.
 */
import { ArrowUpDown, ChevronDown, ListFilter, Pin, Plus, Search, SquareKanban } from "lucide-react";
import type { Ref } from "react";
import { cn } from "../../lib/cn";
import { snippet, tasks, title } from "../../lib/markdown";
import type { Note } from "../../lib/notes";
import { rowTime } from "../../lib/when";
import { StatusGlyph } from "./StatusGlyph";

export interface NoteListProps {
  heading: string;
  sections: readonly { name: string | null; notes: readonly Note[] }[];
  selected: string;
  query: string;
  server: boolean;
  now: Date;
  sealed: (text: string) => string;
  onSelect: (id: string) => void;
  onQuery: (query: string) => void;
  onNew: () => void;
  searchRef?: Ref<HTMLInputElement>;
}

export function ListHeader({ heading, count, chevron = true }: { heading: string; count: number; chevron?: boolean }) {
  return (
    <div className="flex h-[52px] shrink-0 items-center gap-1.5 pr-2.5 pl-4">
      <h2 className="flex min-w-0 flex-1 items-center gap-1.5 text-[15px] font-semibold text-fg">
        <span className="truncate">{heading}</span>
        {chevron && <ChevronDown aria-hidden="true" className="size-[14px] shrink-0 text-fg-3" />}
        <span className="ml-1 text-[12px] font-normal text-fg-3">{count}</span>
      </h2>
      <span aria-hidden="true" className="flex items-center gap-3 pr-1 text-fg-2">
        <SquareKanban className="size-[15px]" strokeWidth={1.6} />
        <ListFilter className="size-[15px]" strokeWidth={1.6} />
      </span>
    </div>
  );
}

export function NoteList({ heading, sections, selected, query, server, now, sealed, onSelect, onQuery, onNew, searchRef }: NoteListProps) {
  const count = sections.reduce((n, s) => n + s.notes.length, 0);
  return (
    <div className="flex h-full flex-col bg-list">
      <ListHeader heading={heading} count={count} />
      <div className="shrink-0 px-3 pb-2">
        <label className="flex h-8 items-center gap-2 rounded-md border border-line bg-editor px-2.5 text-fg-3 dark:bg-line/30">
          <Search className="size-[14px] shrink-0" />
          <input
            ref={searchRef}
            value={query}
            onChange={(e) => onQuery(e.target.value)}
            placeholder="Search notes…"
            aria-label="Search notes"
            className="min-w-0 flex-1 bg-transparent text-[14px] text-fg outline-none placeholder:text-fg-3"
          />
          <kbd className="flex h-5 min-w-5 items-center rounded border border-line bg-editor px-[5px] font-[inherit] text-[11.5px] text-fg-2">⇧⌘F</kbd>
        </label>
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto pb-2" role="list" aria-label="Notes">
        {count === 0 && <p className="px-4 py-6 text-center text-[13px] text-fg-3">No notes here.</p>}
        {sections.map((section) => (
          <div key={section.name ?? "results"} role="presentation">
            {section.name && (
              <div role="presentation" className="flex h-[30px] flex-col justify-end px-[18px] pt-2">
                <span className="text-[12px] leading-4 font-medium text-fg-3">{section.name}</span>
                <span className="mt-[5px] h-px bg-line" />
              </div>
            )}
            {section.notes.map((note) => {
              const done = tasks(note.body);
              const finished = done.filter((t) => t.checked).length;
              const name = title(note.body);
              const text = snippet(note.body);
              const current = note.id === selected;
              return (
                <div key={note.id} role="listitem" className="px-2 py-px">
                  <button
                    type="button"
                    aria-current={current ? "true" : undefined}
                    onClick={() => onSelect(note.id)}
                    className={cn(
                      "flex h-20 w-full cursor-pointer gap-2 rounded-md px-2.5 py-[9px] text-left transition-colors",
                      current ? "bg-row" : "hover:bg-row-hover",
                    )}
                  >
                    <span className="flex w-3.5 shrink-0 justify-center pt-1">{note.status && <StatusGlyph status={note.status} className="size-3" />}</span>
                    <span className="flex min-w-0 flex-1 flex-col">
                      <span className="flex items-center gap-1.5">
                        <span className={cn("min-w-0 flex-1 truncate text-[13.5px] leading-5 font-semibold text-fg", server && "font-mono text-[11.5px] font-normal")}>
                          {server ? sealed(name) : name}
                        </span>
                        {done.length > 0 && !server && (
                          <span
                            className={cn(
                              "flex h-4 shrink-0 items-center rounded-full border px-[5px] text-[11px] leading-[14px] tabular-nums",
                              finished === done.length ? "border-ok/45 text-ok" : "border-line text-fg-3",
                            )}
                          >
                            {finished}/{done.length}
                          </span>
                        )}
                        {note.pinned && <Pin aria-label="Pinned" className={cn("size-3 shrink-0", current ? "text-fg-2" : "text-fg-3")} />}
                        <span className={cn("shrink-0 text-[12px] tabular-nums", current ? "text-fg-2" : "text-fg-3")}>{rowTime(note.edited, now)}</span>
                      </span>
                      <span className={cn("mt-1 line-clamp-2 text-[12.5px] leading-[18px] text-fg-2", server && "font-mono text-[11px] break-all")}>
                        {server ? sealed(text) : text}
                      </span>
                    </span>
                  </button>
                </div>
              );
            })}
          </div>
        ))}
      </div>
      <ListFooter>
        <button
          type="button"
          onClick={onNew}
          disabled={server}
          className="flex h-6 cursor-pointer items-center gap-1.5 rounded-md px-2 text-[13px] text-fg-2 transition-colors hover:bg-row-hover hover:text-fg disabled:cursor-not-allowed disabled:opacity-40"
        >
          <Plus className="size-[14px]" /> New note
        </button>
        <ChevronDown aria-hidden="true" className="size-[13px] text-fg-3" />
        <span className="flex-1" />
        <ArrowUpDown aria-hidden="true" className="mr-1 size-[15px] text-fg-2" strokeWidth={1.6} />
      </ListFooter>
    </div>
  );
}

export function ListFooter({ children }: { children: React.ReactNode }) {
  return <div className="flex h-9 shrink-0 items-center gap-1 border-t border-line px-2">{children}</div>;
}
