/**
 * The window's sidebar, at the app's metrics (crates/kanso-app/src/sidebar.rs):
 * the window buttons, the library's name with a compose button, its views
 * (Overview to Shared with me, with the Tasks overdue badge), the notebooks,
 * the tags with their colours, the statuses, Trash, and the account and sync
 * status at the foot. In server view the names are shown as the server holds
 * them: sealed.
 */
import {
  ArrowUpDown,
  BookOpen,
  CalendarDays,
  ChevronRight,
  CircleCheck,
  CircleDot,
  Clock,
  Code,
  Compass,
  FileText,
  Flag,
  Notebook as NotebookIcon,
  NotebookText,
  PanelLeft,
  PenTool,
  Pin,
  Plug,
  Plus,
  Settings,
  ShieldCheck,
  SquarePen,
  Users,
} from "lucide-react";
import { type ReactNode, useState } from "react";
import { cn } from "../../lib/cn";
import { type Elsewhere, type Filter, RECENT_MINUTES, allTags } from "../../lib/library";
import { NOTEBOOKS, type Note, STATUSES, dayFrom, tagColor } from "../../lib/notes";
import { Collapse } from "./Collapse";
import { StatusGlyph } from "./StatusGlyph";
import { groupOf, taskRows } from "./TasksView";
import { TrafficLights } from "./WindowControls";

export { TrafficLights };

export interface SidebarProps {
  notes: readonly Note[];
  filter: Filter;
  server: boolean;
  today: Date;
  /** How the server holds a name, in server view. */
  sealed: (text: string) => string;
  onFilter: (filter: Filter) => void;
  onNew: () => void;
}

const NOTEBOOK_ICONS: Record<string, ReactNode> = {
  "Start here": <Flag />,
  "Inside Kanso": <BookOpen />,
  Privacy: <ShieldCheck />,
  "For developers": <Code />,
  Personal: <NotebookIcon />,
};

const AFTER_TASKS: readonly { view: Elsewhere; label: string; icon: ReactNode; count: boolean }[] = [
  { view: "schedule", label: "Schedule", icon: <CalendarDays />, count: false },
  { view: "loops", label: "Open Loops", icon: <CircleDot />, count: true },
  { view: "shared", label: "Shared with me", icon: <Users />, count: true },
];

export function same(a: Filter, b: Filter): boolean {
  if (a.kind !== b.kind) return false;
  if ("name" in a) return a.name === (b as typeof a).name;
  if ("status" in a) return a.status === (b as typeof a).status;
  if ("view" in a) return a.view === (b as typeof a).view;
  return true;
}

export function overdueCount(notes: readonly Note[], today: Date): number {
  const now = dayFrom(today, 0);
  return taskRows(notes).filter((t) => groupOf(t, now) === "Overdue").length;
}

function SectionLabel({ children, actions }: { children: ReactNode; actions?: ReactNode }) {
  return (
    <div className="mt-3.5 flex h-[26px] items-center pr-3 pl-[18px] text-[12px] font-medium text-fg-3">
      <span className="flex-1">{children}</span>
      {actions && (
        <span aria-hidden="true" className="flex items-center gap-2.5 [&_svg]:size-[14px]">
          {actions}
        </span>
      )}
    </div>
  );
}

export function Sidebar({ notes, filter, server, today, sealed, onFilter, onNew }: SidebarProps) {
  const overdue = overdueCount(notes, today);
  const [statusOpen, setStatusOpen] = useState(false);
  const row = (target: Filter, icon: ReactNode, label: string, count?: ReactNode, indent = false) => {
    const active = same(filter, target);
    return (
      <button
        key={JSON.stringify(target)}
        type="button"
        aria-current={active ? "true" : undefined}
        onClick={() => onFilter(target)}
        className={cn(
          "mx-2 flex h-7 w-[calc(100%-16px)] cursor-pointer items-center gap-2.5 rounded-md pr-2.5 text-left text-[13.5px] text-fg transition-colors",
          indent ? "pl-6" : "pl-2.5",
          active ? "bg-side-active" : "hover:bg-side-hover",
        )}
      >
        {icon && <span className="text-fg-2 [&_svg]:size-[15px] [&_svg]:stroke-[1.6]">{icon}</span>}
        <span className="min-w-0 flex-1 truncate">{label}</span>
        {count !== undefined && <span className="text-[12px] text-fg-3 tabular-nums">{count}</span>}
      </button>
    );
  };

  return (
    <nav aria-label="Library" className="flex h-full flex-col bg-sidebar">
      <div className="flex h-[52px] shrink-0 items-center justify-between pr-3 pl-4">
        <TrafficLights />
        <PanelLeft aria-hidden="true" className="size-[15px] text-fg-2" strokeWidth={1.6} />
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto pb-3">
        <div className="mx-2 flex h-8 items-center gap-2.5 pr-1 pl-2.5">
          <NotebookText aria-hidden="true" className="size-4 text-fg-2" strokeWidth={1.6} />
          <span className="flex-1 text-[15px] font-semibold text-fg">Kanso</span>
          <button
            type="button"
            onClick={onNew}
            disabled={server}
            aria-label="Write a new note"
            className="grid size-6 cursor-pointer place-items-center rounded-md text-fg-2 hover:bg-side-hover disabled:cursor-not-allowed disabled:opacity-40"
          >
            <SquarePen className="size-[15px]" strokeWidth={1.6} />
          </button>
        </div>
        <div className="mt-1.5 grid">
          {row({ kind: "overview" }, <Compass />, "Overview")}
          {row({ kind: "all" }, <FileText />, "All Notes", notes.length)}
          {row({ kind: "pinned" }, <Pin />, "Pinned", notes.filter((n) => n.pinned).length)}
          {row({ kind: "recent" }, <Clock />, "Recent", notes.filter((n) => n.edited < RECENT_MINUTES).length)}
          {row({ kind: "elsewhere", view: "canvases" }, <PenTool />, "Canvases", 0)}
          {row(
            { kind: "tasks" },
            <CircleCheck />,
            "Tasks",
            overdue > 0 ? (
              <span className="flex h-[17px] items-center rounded-full bg-bad/16 px-1.5 text-[11px] font-semibold text-bad" title={`${overdue} overdue`}>
                {overdue}
              </span>
            ) : undefined,
          )}
          {AFTER_TASKS.map((e) => row({ kind: "elsewhere", view: e.view }, e.icon, e.label, e.count ? 0 : undefined))}
        </div>
        <SectionLabel
          actions={
            <>
              <ArrowUpDown />
              <Plus />
            </>
          }
        >
          Notebooks
        </SectionLabel>
        <div className="grid">
          {NOTEBOOKS.map((name) =>
            row(
              { kind: "notebook", name },
              NOTEBOOK_ICONS[name] ?? <NotebookIcon />,
              server ? sealed(name) : name,
              notes.filter((n) => n.notebook === name).length,
              true,
            ),
          )}
        </div>
        <SectionLabel actions={<Plus />}>Tags</SectionLabel>
        <div className="mt-1 flex flex-wrap gap-1.5 px-[18px]">
          {allTags(notes).map((tag) => {
            const on = filter.kind === "tag" && filter.name === tag.name;
            return (
              <button
                key={tag.name}
                type="button"
                aria-pressed={on}
                onClick={() => onFilter({ kind: "tag", name: tag.name })}
                className={cn(
                  "flex h-6 max-w-full cursor-pointer items-center truncate rounded-md border px-[7px] text-[12px] text-fg-2 transition-colors hover:bg-side-hover",
                  on ? "border-side-active bg-side-active" : "border-line",
                )}
              >
                <span className={`tag-${tagColor(tag.name)}`}>#</span>
                {server ? sealed(tag.name).slice(0, 10) : tag.name}
                <span className="ml-[5px] text-fg-3">{tag.count}</span>
              </button>
            );
          })}
        </div>
        <button
          type="button"
          aria-expanded={statusOpen}
          onClick={() => setStatusOpen((v) => !v)}
          className="mt-3.5 flex h-[26px] w-full cursor-pointer items-center pr-3 pl-[18px] text-left text-[12px] font-medium text-fg-3 hover:text-fg-2"
        >
          <span className="flex-1">Status</span>
          <ChevronRight className={cn("size-[14px] transition-transform duration-200", statusOpen && "rotate-90")} />
        </button>
        <Collapse open={statusOpen} className="grid">
          {STATUSES.map((s) =>
            row({ kind: "status", status: s.id }, <StatusGlyph status={s.id} />, s.label, notes.filter((n) => n.status === s.id).length),
          )}
        </Collapse>
        <div className="mt-3.5 grid">{row({ kind: "trash" }, null, "Trash", 0)}</div>
      </div>
      <div className="flex h-9 shrink-0 items-center gap-1.5 border-t border-line pr-1.5 pl-3">
        <span className="grid size-6 shrink-0 place-items-center rounded-full bg-fill text-[10.5px] font-semibold text-fg-2">Y</span>
        <span className="min-w-0 flex-1 pl-0.5">
          <span className="block truncate text-[12.5px] leading-[15px] font-medium text-fg">You</span>
          <span className="flex items-center gap-1 text-[11.5px] leading-[14px] text-fg-2">
            <span className="size-1.5 shrink-0 rounded-full bg-ok" />
            <span className="truncate">Synced just now</span>
          </span>
        </span>
        <span aria-hidden="true" className="grid size-5 place-items-center text-fg-2">
          <Plug className="size-[15px]" strokeWidth={1.6} />
        </span>
        <span aria-hidden="true" className="grid size-6 place-items-center text-fg-2">
          <Settings className="size-[15px]" strokeWidth={1.6} />
        </span>
      </div>
    </nav>
  );
}
