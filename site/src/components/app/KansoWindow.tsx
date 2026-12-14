/**
 * Kanso, sketched in the browser: the app's window at its own metrics
 * (crates/kanso-app/src/layout.rs: a 220pt sidebar, a 320pt note list, 52pt
 * header bands and 36pt foot bands), working on the tour's library. It opens
 * notes in Live mode and also edits (with the format bar), previews and
 * splits like the app; it has the Overview, Tasks in the list column,
 * statuses, pins, tags, an outline with backlinks, [[links]], ⇧⌘F and ⌘P.
 * The views only the app can run (Canvases, Schedule, Open Loops, Shared
 * with me) show what they look like there. In server view it shows the whole
 * library the way the sync server holds it. On a narrow screen the list
 * folds away behind a button.
 */
import {
  Clock,
  CircleDot,
  Ellipsis,
  Eye,
  Link2,
  List,
  Lock,
  Mic,
  PanelRight,
  PenLine,
  Pin,
  Plus,
  RefreshCw,
  Columns2,
  Sparkle,
  X,
} from "lucide-react";
import { type ReactNode, useCallback, useEffect, useLayoutEffect, useMemo, useReducer, useRef, useState } from "react";
import { flushSync } from "react-dom";
import { cn } from "../../lib/cn";
import {
  type Destination,
  type Elsewhere,
  type Filter,
  type Mode,
  backlinks,
  initialState,
  reducer,
  sections,
  selectedNote,
  visibleNotes,
} from "../../lib/library";
import { headings, snippet, tagsOf, tasks, title, wordCount } from "../../lib/markdown";
import { NOTEBOOKS, type Note, STATUSES, library, tagColor } from "../../lib/notes";
import { editedSince } from "../../lib/when";
import { type Caret, Editor } from "./Editor";
import { FormatBar } from "./FormatBar";
import { LiveEditor } from "./LiveEditor";
import { useMotion, useReveal } from "./motion";
import { NoteList } from "./NoteList";
import { Overview } from "./Overview";
import { Palette } from "./Palette";
import { Preview } from "./Preview";
import { Sidebar } from "./Sidebar";
import { CloseError, TrafficLights, WindowContext } from "./WindowControls";
import { StatusGlyph } from "./StatusGlyph";
import { TasksView } from "./TasksView";
import { useSealed } from "./useSealed";

/** Below this width (in px) the window shows one pane at a time. */
export const COMPACT_WIDTH = 720;

const MODES: readonly { mode: Mode; label: string; icon: ReactNode; wide?: boolean }[] = [
  { mode: "edit", label: "Edit", icon: <PenLine /> },
  { mode: "live", label: "Live", icon: <Sparkle /> },
  { mode: "preview", label: "Preview", icon: <Eye /> },
  { mode: "split", label: "Split", icon: <Columns2 />, wide: true },
];

/** The app's views the demo can't run, with what they are and a picture of them in the app. */
export const ELSEWHERE: Readonly<Record<Elsewhere, { title: string; body: string; shot?: string }>> = {
  canvases: {
    title: "Canvases",
    body: "A canvas lays notes, pictures and drawings out on an endless board. Canvases are drawn by the app, so they're there once you download it.",
    shot: "canvas-embed",
  },
  schedule: {
    title: "Schedule",
    body: "Schedule puts your dated tasks on a calendar, by month or by week, and moving one to another day changes its date in the note.",
    shot: "schedule-month",
  },
  loops: {
    title: "Open Loops",
    body: "Things your notes say you'll do or are waiting on, without being a checkbox: “I'll send Sam the deck”, “waiting on Rudo for the quote”. Kanso finds them as you write, on your computer.",
  },
  shared: {
    title: "Shared with me",
    body: "Notes and notebooks other people share with you land here, end-to-end encrypted, and you write in them together, live. Sharing needs an account, so it's in the app.",
  },
};

/** What the header's app-only buttons do in the app. */
const HINTS = {
  mic: "Voice input: talk and Kanso writes it down, with a speech model on your computer.",
  record: "Record audio into the note (⇧⌘R).",
  history: "History: every earlier version of the note, and what changed since.",
  more: "Lock, publish, export and more, in the app.",
} as const;

/** A stable, meaningless id for a note, as the server would list it. */
export function opaqueId(id: string): string {
  let h = 0x811c9dc5;
  for (const char of id) h = Math.imul(h ^ (char.codePointAt(0) as number), 0x01000193) >>> 0;
  return h.toString(16).padStart(8, "0");
}

export function headingFor(filter: Filter): string {
  switch (filter.kind) {
    case "overview":
      return "Overview";
    case "all":
      return "All Notes";
    case "tasks":
      return "Tasks";
    case "recent":
      return "Recent";
    case "pinned":
      return "Pinned";
    case "trash":
      return "Trash";
    case "notebook":
      return filter.name;
    case "tag":
      return `#${filter.name}`;
    case "status":
      return STATUSES.find((s) => s.id === filter.status)?.label ?? "Status";
    case "elsewhere":
      return ELSEWHERE[filter.view].title;
  }
}

export interface KansoWindowProps {
  /** Now, for due dates and the list's times; injectable for tests. */
  today?: Date;
  className?: string;
}

export function KansoWindow({ today: given, className }: KansoWindowProps) {
  const [today] = useState(() => given ?? new Date());
  const [state, dispatch] = useReducer(reducer, today, (t: Date) => initialState(library(t)));
  const [caret, setCaret] = useState<Caret>({ line: 1, column: 1 });
  const [compact, setCompact] = useState(false);
  const [drawer, setDrawer] = useState(false);
  const [inspector, setInspector] = useState(false);
  const [hint, setHint] = useState<string | null>(null);
  const [expanded, setExpanded] = useState(false);
  const [closeError, setCloseError] = useState<number | null>(null);
  const closes = useRef(0);
  const motion = useMotion();
  // Green and yellow grow the window to the page and back: the browser's view
  // transition morphs it between the two boxes where it can.
  const zoom = useCallback(
    (to: boolean) => {
      const start = (document as Document & { startViewTransition?: (update: () => void) => unknown }).startViewTransition;
      if (!motion || !start) return setExpanded(to);
      start.call(document, () => flushSync(() => setExpanded(to)));
    },
    [motion],
  );
  const controls = useMemo(
    () => ({
      expanded,
      onZoom: () => zoom(true),
      onMinimize: () => zoom(false),
      onClose: () => setCloseError(closes.current++),
    }),
    [expanded, zoom],
  );
  const root = useRef<HTMLElement>(null);
  const scroller = useRef<HTMLDivElement>(null);
  const search = useRef<HTMLInputElement>(null);
  const note = selectedNote(state);
  const shown = visibleNotes(state);
  const elsewhere = state.filter.kind === "elsewhere" ? state.filter.view : null;
  const wide = state.filter.kind === "overview" || elsewhere !== null;

  useEffect(() => {
    const el = root.current;
    if (!el || typeof ResizeObserver === "undefined") return;
    const observer = new ResizeObserver(([entry]) => setCompact((entry?.contentRect.width ?? Infinity) < COMPACT_WIDTH));
    observer.observe(el);
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if (!(event.metaKey || event.ctrlKey) || event.altKey) return;
      const key = event.key.toLowerCase();
      const inside = root.current?.contains(document.activeElement) ?? false;
      if (event.shiftKey) {
        if (key === "f" && inside) {
          event.preventDefault();
          search.current?.focus();
        }
        return;
      }
      if (key === "k" || (key === "p" && inside)) {
        event.preventDefault();
        dispatch({ type: "palette", open: true });
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  // Filling the page: the page underneath stops scrolling, and Escape puts the window back.
  useEffect(() => {
    if (!expanded) return;
    const before = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape" && !event.defaultPrevented) zoom(false);
    };
    window.addEventListener("keydown", onKey);
    return () => {
      document.body.style.overflow = before;
      window.removeEventListener("keydown", onKey);
    };
  }, [expanded, zoom]);

  useEffect(() => {
    if (hint === null) return;
    const t = setTimeout(() => setHint(null), 3200);
    return () => clearTimeout(t);
  }, [hint]);

  // Server view seals every name and note the window shows.
  const texts = useMemo(() => {
    if (!state.server) return [];
    const out = new Set<string>(NOTEBOOKS);
    for (const n of state.notes) {
      out.add(title(n.body));
      out.add(snippet(n.body));
      out.add(n.body);
      for (const tag of tagsOf(n.body)) out.add(tag);
      for (const t of tasks(n.body)) out.add(t.text);
    }
    return [...out];
  }, [state.server, state.notes]);
  // Everything that comes and goes eases in and back out.
  const hintText = useRef("");
  if (hint !== null) hintText.current = hint;
  const hintReveal = useReveal(hint !== null);
  const drawerReveal = useReveal(drawer, 240);
  const paletteReveal = useReveal(state.palette);
  const lastError = useRef(0);
  if (closeError !== null) lastError.current = closeError;
  const errorReveal = useReveal(closeError !== null);
  const sealing = useSealed(state.server, texts);
  const sealed = (text: string) => sealing.sealed.get(text) ?? "·".repeat(Math.min(24, Math.max(8, text.length)));

  const mode: Mode = compact && state.mode === "split" ? "live" : state.mode;
  const open = (id: string) => {
    dispatch({ type: "select", id });
    if (wide || state.filter.kind === "trash") dispatch({ type: "filter", filter: { kind: "all" } });
    setDrawer(false);
    scroller.current?.scrollTo({ top: 0 });
  };
  const goTo = (d: Destination) => {
    open(d.id);
    if (d.anchor) {
      const anchor = d.anchor;
      if (state.mode === "edit") dispatch({ type: "mode", mode: compact ? "preview" : "split" });
      requestAnimationFrame(() => root.current?.querySelector(`#note-${CSS.escape(anchor)}`)?.scrollIntoView({ block: "start" }));
    }
  };
  const onWiki = (target: string) => {
    dispatch({ type: "open-wiki", target });
    scroller.current?.scrollTo({ top: 0 });
  };
  const toggleTask = (line: number) => note && dispatch({ type: "toggle-task", id: note.id, line });
  const newNote = () => {
    dispatch({ type: "new-note" });
    setDrawer(false);
  };

  const list =
    state.filter.kind === "tasks" ? (
      <TasksView
        notes={state.notes}
        today={today}
        selected={state.selected}
        sealed={state.server ? sealed : undefined}
        onToggle={(id, line) => dispatch({ type: "toggle-task", id, line })}
        onOpen={(id) => {
          dispatch({ type: "select", id });
          setDrawer(false);
        }}
      />
    ) : (
      <NoteList
        heading={headingFor(state.filter)}
        sections={sections(state, shown, today)}
        selected={state.selected}
        query={state.query}
        server={state.server}
        now={today}
        sealed={sealed}
        searchRef={search}
        onSelect={open}
        onQuery={(query) => dispatch({ type: "query", query })}
        onNew={newNote}
      />
    );

  const showNote = !wide && state.filter.kind !== "trash" && note !== undefined;
  const showInspector = inspector && !compact && showNote && !state.server;
  const links = note ? backlinks(state.notes, note) : [];
  const inspectorReveal = useReveal(showInspector, 240);

  // The chosen mode's backing slides between the buttons instead of jumping.
  const modesRef = useRef<HTMLDivElement>(null);
  const [pill, setPill] = useState<{ left: number; width: number } | null>(null);
  useLayoutEffect(() => {
    const group = modesRef.current;
    if (!group) return setPill(null);
    const measure = () => {
      const on = group.querySelector<HTMLElement>('[aria-pressed="true"]');
      // Measured in layout pixels, undoing any scale the window is animating through.
      const box = on?.getBoundingClientRect();
      const frame = group.getBoundingClientRect();
      const scale = group.offsetWidth > 0 ? frame.width / group.offsetWidth : 1;
      setPill(box && box.width > 0 ? { left: (box.left - frame.left) / scale - group.clientLeft, width: box.width / scale } : null);
    };
    measure();
    if (typeof ResizeObserver === "undefined") return;
    const observer = new ResizeObserver(measure);
    observer.observe(group);
    for (const button of group.querySelectorAll("button")) observer.observe(button);
    return () => observer.disconnect();
  }, [mode, compact, showNote, state.server]);
  // A new view, note, mode or server view fades in rather than cutting.
  const view = `${state.filter.kind}:${elsewhere ?? ""}:${state.server ? "server" : mode}:${note?.id ?? ""}`;

  return (
    <WindowContext.Provider value={controls}>
    {expanded && <div aria-hidden="true" className="h-[clamp(34rem,84vh,52rem)]" />}
    <section
      ref={root}
      aria-label="Kanso, running in your browser"
      data-expanded={expanded}
      style={{ viewTransitionName: "kanso-window" }}
      className={cn(
        "kanso-app @container isolate overflow-hidden bg-editor font-[family-name:var(--font-ui)] shadow-window",
        expanded ? "fixed inset-0 z-[100] h-dvh rounded-none" : "relative h-[clamp(34rem,84vh,52rem)] rounded-[12px]",
        className,
      )}
    >
      <div
        className={cn(
          "grid h-full grid-cols-[minmax(0,1fr)]",
          wide
            ? "@min-[64rem]:grid-cols-[220px_minmax(0,1fr)]"
            : "@min-[45rem]:grid-cols-[320px_minmax(0,1fr)] @min-[64rem]:grid-cols-[220px_320px_minmax(0,1fr)]",
        )}
      >
        <div className="hidden min-h-0 border-r border-line @min-[64rem]:block">
          <Sidebar
            notes={state.notes}
            filter={state.filter}
            server={state.server}
            today={today}
            sealed={sealed}
            onFilter={(filter) => dispatch({ type: "filter", filter })}
            onNew={newNote}
          />
        </div>
        {!wide && (
          <div className="relative hidden min-h-0 flex-col border-r border-line @min-[45rem]:flex">
            <div className="absolute top-5 left-4 @min-[64rem]:hidden">
              <TrafficLights />
            </div>
            <div className="min-h-0 flex-1 @max-[64rem]:[&_h2]:pl-16">{list}</div>
          </div>
        )}

        <div className="relative flex min-h-0 min-w-0 flex-col bg-editor">
          <header className="flex h-[52px] shrink-0 items-center gap-1 pr-3 pl-7 text-[13px]">
            <button
              type="button"
              onClick={() => setDrawer(true)}
              aria-label="Show notes"
              className={cn(
                "-ml-3 grid size-7 cursor-pointer place-items-center rounded-md text-fg-2 hover:bg-row-hover",
                wide ? "@min-[64rem]:hidden" : "@min-[45rem]:hidden",
              )}
            >
              <List className="size-4" />
            </button>
            <p className="flex min-w-0 flex-1 items-center truncate text-fg-2">
              {wide ? (
                <span className="text-[14px] font-semibold text-fg">{headingFor(state.filter)}</span>
              ) : (
                note && (
                  <>
                    <span className="truncate">{state.server ? sealed(note.notebook).slice(0, 12) : note.notebook}</span>
                    <span className="mx-2 text-fg-3">/</span>
                    <span className="truncate text-fg">{state.server ? sealed(title(note.body)).slice(0, 16) : title(note.body)}</span>
                  </>
                )
              )}
            </p>
            {state.filter.kind === "overview" && <OverviewRange />}
            {showNote && note && (
              <>
                <span className="mr-2 hidden shrink-0 text-[12px] leading-5 text-fg-3 @min-[88rem]:inline">Edited {editedSince(note.edited, today)}</span>
                {links.length > 0 && !state.server && (
                  <button
                    type="button"
                    onClick={() => setInspector(true)}
                    aria-label={`${links.length} ${links.length === 1 ? "note links" : "notes link"} here`}
                    className="mr-1 hidden h-6 shrink-0 cursor-pointer items-center gap-1 rounded-md px-1.5 text-[12.5px] text-fg-2 hover:bg-row-hover @min-[76rem]:flex"
                  >
                    <Link2 className="size-[14px]" /> {links.length}
                  </button>
                )}
                <div ref={modesRef} role="group" aria-label="Show the note as" className="relative isolate flex h-6 shrink-0 overflow-hidden rounded-md border border-line">
                  {pill && (
                    <span
                      aria-hidden="true"
                      className="absolute inset-y-0 left-0 -z-10 bg-selected transition-[transform,width] duration-[260ms] ease-[var(--ease-out-quint)]"
                      style={{ width: pill.width, transform: `translateX(${pill.left}px)` }}
                    />
                  )}
                  {MODES.filter((m) => !(compact && m.wide)).map((m, i) => (
                    <button
                      key={m.mode}
                      type="button"
                      aria-pressed={mode === m.mode}
                      disabled={state.server}
                      onClick={() => dispatch({ type: "mode", mode: m.mode })}
                      className={cn(
                        "flex cursor-pointer items-center gap-1.5 px-2 text-[12.5px] text-fg-2 transition-colors hover:text-fg disabled:cursor-not-allowed disabled:opacity-50 [&_svg]:size-3.5",
                        i > 0 && "border-l border-line",
                        mode === m.mode && "font-medium text-fg",
                        mode === m.mode && !pill && "bg-selected",
                      )}
                    >
                      <span className="@min-[36rem]:hidden">{m.icon}</span>
                      <span className="hidden @min-[36rem]:inline">{m.label}</span>
                    </button>
                  ))}
                </div>
                <IconButton
                  label={note.pinned ? "Unpin note" : "Pin note"}
                  pressed={note.pinned === true}
                  disabled={state.server}
                  onClick={() => dispatch({ type: "pin", id: note.id })}
                  className={cn("ml-1", note.pinned && "text-accent")}
                >
                  <Pin />
                </IconButton>
                <span className="hidden items-center gap-1 @min-[70rem]:flex">
                  <IconButton label="Voice input" onClick={() => setHint(HINTS.mic)}>
                    <Mic />
                  </IconButton>
                  <IconButton label="Record audio" onClick={() => setHint(HINTS.record)} className="text-bad">
                    <CircleDot />
                  </IconButton>
                  <IconButton label="History" onClick={() => setHint(HINTS.history)}>
                    <Clock />
                  </IconButton>
                  <IconButton label="More" onClick={() => setHint(HINTS.more)}>
                    <Ellipsis />
                  </IconButton>
                </span>
                <IconButton label="Outline and backlinks" pressed={inspector} onClick={() => setInspector((v) => !v)} className="hidden @min-[64rem]:grid">
                  <PanelRight />
                </IconButton>
              </>
            )}
            <button
              type="button"
              aria-pressed={state.server}
              onClick={() => dispatch({ type: "server", on: !state.server })}
              className={cn(
                "ml-2 flex h-6 shrink-0 cursor-pointer items-center gap-1.5 rounded-md px-2 text-[12.5px] font-medium transition-colors",
                state.server ? "bg-btn text-btn-fg" : "text-fg-2 ring-1 ring-line hover:bg-row-hover",
              )}
            >
              <Lock className="size-3.5" />
              <span>Server view</span>
            </button>
          </header>
          {hintReveal.mounted && (
            <p role="status" data-shown={hintReveal.shown} className="m-pop absolute top-12 right-3 z-10 max-w-[20rem] rounded-lg border border-line bg-elevated px-3 py-2 text-[12.5px] text-fg-2 shadow-lg">
              {hintText.current}
            </p>
          )}

          <div className="flex min-h-0 flex-1">
            <div ref={scroller} className="relative min-h-0 min-w-0 flex-1 overflow-y-auto">
              <div key={view} className="m-enter min-h-full">
              {state.filter.kind === "overview" ? (
                <Overview notes={state.notes} today={today} onToggle={(id, line) => dispatch({ type: "toggle-task", id, line })} onOpen={open} />
              ) : elsewhere ? (
                <ElsewherePane view={elsewhere} />
              ) : state.filter.kind === "trash" ? (
                <p className="mt-24 text-center text-[13px] text-fg-3">Trash is empty.</p>
              ) : state.server && note ? (
                <ServerPane note={note} now={today} sealed={sealed} size={sealing.sizes.get(note.body)} fingerprint={sealing.fingerprint} onRekey={sealing.rekey} />
              ) : note ? (
                <NotePage
                  note={note}
                  mode={mode}
                  onEdit={(body) => dispatch({ type: "edit", id: note.id, body })}
                  onAddTag={(tag) => dispatch({ type: "add-tag", id: note.id, tag })}
                  onCaret={setCaret}
                  onToggleTask={toggleTask}
                  onOpenWiki={onWiki}
                />
              ) : null}
              </div>
            </div>
            {inspectorReveal.mounted && note && (
              <div data-shown={inspectorReveal.shown} className="m-width flex shrink-0" style={{ width: inspectorReveal.shown ? 264 : 0 }}>
              <Inspector
                note={note}
                links={links}
                onHeading={(id) => root.current?.querySelector(`#note-${CSS.escape(id)}`)?.scrollIntoView({ block: "start" })}
                onOpen={open}
              />
              </div>
            )}
          </div>

          <footer className="flex h-9 shrink-0 items-center gap-4 border-t border-line px-7 text-[12px] text-fg-3 tabular-nums">
            {showNote && note && !state.server ? (
              <span>
                Ln {caret.line}, Col {caret.column} · {wordCount(note.body).toLocaleString("en")} words
                <span className="hidden @min-[30rem]:inline"> · {note.body.length.toLocaleString("en")} chars</span>
              </span>
            ) : (
              <span>{state.server ? "Sealed in this tab with AES-256-GCM" : `${state.notes.length} notes`}</span>
            )}
            {showNote && <span className="ml-auto hidden @min-[36rem]:inline">Markdown</span>}
          </footer>
        </div>
      </div>

      {drawerReveal.mounted && (
        <div className="absolute inset-0 z-20 flex" data-testid="drawer" inert={!drawer}>
          <div data-shown={drawerReveal.shown} className="m-slide flex w-[min(20rem,85%)] flex-col border-r border-line bg-list shadow-xl">
            <div className="flex items-center gap-1 px-2 pt-2">
              {(
                [
                  [{ kind: "overview" }, "Overview"],
                  [{ kind: "all" }, "All"],
                  [{ kind: "pinned" }, "Pinned"],
                  [{ kind: "tasks" }, "Tasks"],
                ] as const
              ).map(([filter, label]) => (
                <button
                  key={label}
                  type="button"
                  aria-pressed={state.filter.kind === filter.kind}
                  onClick={() => {
                    dispatch({ type: "filter", filter });
                    if (filter.kind === "overview") setDrawer(false);
                  }}
                  className={cn("cursor-pointer rounded-md px-2.5 py-1 text-[12px] text-fg-2", state.filter.kind === filter.kind && "bg-row text-fg")}
                >
                  {label}
                </button>
              ))}
              <button
                type="button"
                onClick={() => setDrawer(false)}
                aria-label="Hide notes"
                className="ml-auto grid size-7 cursor-pointer place-items-center rounded-md text-fg-2 hover:bg-row-hover"
              >
                <X className="size-4" />
              </button>
            </div>
            <div className="min-h-0 flex-1">{wide ? null : list}</div>
          </div>
          <button type="button" aria-label="Hide notes" data-shown={drawerReveal.shown} className="m-fade flex-1 cursor-default bg-fg/10" onClick={() => setDrawer(false)} />
        </div>
      )}

      {paletteReveal.mounted && (
        <Palette
          notes={state.notes}
          shown={paletteReveal.shown}
          onOpen={(d) => {
            dispatch({ type: "palette", open: false });
            goTo(d);
          }}
          onClose={() => dispatch({ type: "palette", open: false })}
        />
      )}
      {errorReveal.mounted && <CloseError index={lastError.current} shown={errorReveal.shown} onDismiss={() => setCloseError(null)} />}
    </section>
    </WindowContext.Provider>
  );
}

function IconButton({
  label,
  onClick,
  children,
  pressed,
  disabled = false,
  className,
}: {
  label: string;
  onClick: () => void;
  children: ReactNode;
  pressed?: boolean;
  disabled?: boolean;
  className?: string | undefined;
}) {
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      {...(pressed === undefined ? {} : { "aria-pressed": pressed })}
      disabled={disabled}
      onClick={onClick}
      className={cn(
        "grid size-6 shrink-0 cursor-pointer place-items-center rounded-md text-fg-2 hover:bg-row-hover disabled:cursor-not-allowed disabled:opacity-50 [&_svg]:size-[14px] [&_svg]:stroke-[1.8]",
        pressed && "bg-row",
        className,
      )}
    >
      {children}
    </button>
  );
}

function OverviewRange() {
  return (
    <span aria-hidden="true" className="mr-1 flex h-6 overflow-hidden rounded-md border border-line text-[12.5px] text-fg-2">
      <span className="bg-selected px-2.5 leading-[22px] font-medium text-fg">Today</span>
      <span className="border-l border-line px-2.5 leading-[22px]">This week</span>
    </span>
  );
}

function ElsewherePane({ view }: { view: Elsewhere }) {
  const e = ELSEWHERE[view];
  return (
    <div className="mx-auto max-w-[44rem] px-8 py-10" data-testid="elsewhere">
      <h2 className="text-[22px] font-semibold text-fg">{e.title}</h2>
      <p className="mt-2 text-[14.5px] leading-relaxed text-fg-2">{e.body}</p>
      {e.shot && (
        <picture>
          <source media="(prefers-color-scheme: dark)" srcSet={`/shots/dark-${e.shot}.webp`} />
          <img
            src={`/shots/light-${e.shot}.webp`}
            alt={`${e.title} in the Kanso app.`}
            width={2400}
            height={1500}
            loading="lazy"
            className="mt-6 aspect-[1.36] w-full rounded-lg object-cover object-right ring-1 ring-line"
          />
        </picture>
      )}
      <a href="/download" className="mt-6 inline-flex h-8 items-center rounded-md bg-btn px-3 text-[13px] font-medium text-btn-fg">
        Download Kanso
      </a>
    </div>
  );
}

function NotePage({
  note,
  mode,
  onEdit,
  onAddTag,
  onCaret,
  onToggleTask,
  onOpenWiki,
}: {
  note: Note;
  mode: Mode;
  onEdit: (body: string) => void;
  onAddTag: (tag: string) => void;
  onCaret: (caret: Caret) => void;
  onToggleTask: (line: number) => void;
  onOpenWiki: (target: string) => void;
}) {
  const name = title(note.body);
  const label = `${name}, Markdown`;
  const area = useRef<HTMLTextAreaElement | null>(null);
  const head = (
    <div className="px-7 pb-2">
      <h2 className="flex h-10 items-center text-[28px] leading-9 font-semibold tracking-[-0.01em] text-fg">
        <span className="truncate">{name}</span>
      </h2>
      <ChipRow note={note} onAdd={onAddTag} />
    </div>
  );
  const editor = (look: "page" | "split") => (
    <Editor
      key={`${note.id}:${look}`}
      value={note.body}
      onChange={onEdit}
      onCaret={onCaret}
      label={label}
      look={look}
      areaRef={(el) => {
        area.current = el;
      }}
    />
  );
  if (mode === "split") {
    return (
      <div className="flex min-h-full flex-col pt-1">
        {head}
        <div className="grid flex-1 grid-cols-2">
          <div className="border-r border-line py-4 pr-5 pl-3">{editor("split")}</div>
          <div className="px-7 py-4">
            <Preview source={note.body} onToggleTask={onToggleTask} onOpenWiki={onOpenWiki} />
          </div>
        </div>
      </div>
    );
  }
  return (
    <div className="pt-1 pb-10">
      {head}
      {mode === "edit" && <FormatBar area={area} value={note.body} onChange={onEdit} />}
      <div className="max-w-[52rem] px-7 pt-5">
        {mode === "edit" ? (
          editor("page")
        ) : mode === "live" ? (
          <LiveEditor key={note.id} value={note.body} onChange={onEdit} onCaret={onCaret} onToggleTask={onToggleTask} onOpenWiki={onOpenWiki} label={label} />
        ) : (
          <Preview source={note.body} onToggleTask={onToggleTask} onOpenWiki={onOpenWiki} />
        )}
      </div>
    </div>
  );
}

function ChipRow({ note, onAdd }: { note: Note; onAdd: (tag: string) => void }) {
  const [adding, setAdding] = useState(false);
  const [draft, setDraft] = useState("");
  const done = () => {
    if (draft.trim() !== "") onAdd(draft);
    setDraft("");
    setAdding(false);
  };
  const status = STATUSES.find((s) => s.id === note.status);
  return (
    <div className="mt-1 flex flex-wrap items-center gap-1.5 pb-1.5 text-[12.5px]">
      {status && (
        <span className="flex h-5 items-center gap-1 rounded-md bg-fill px-1.5 text-fg-2">
          <StatusGlyph status={status.id} className="size-3" />
          {status.label}
        </span>
      )}
      {tagsOf(note.body).map((tag) => (
        <span key={tag} className="rounded-md bg-fill px-2 py-0.5 text-fg-2">
          <span className={`tag-${tagColor(tag)}`}>#</span>
          {tag}
        </span>
      ))}
      {adding ? (
        <input
          autoFocus
          value={draft}
          aria-label="New tag"
          placeholder="tag"
          onChange={(e) => setDraft(e.target.value)}
          onBlur={done}
          onKeyDown={(e) => {
            if (e.key === "Enter") done();
            if (e.key === "Escape") {
              setDraft("");
              setAdding(false);
            }
          }}
          className="h-[22px] w-24 rounded-md border border-line bg-transparent px-1.5 text-fg outline-none focus:border-accent"
        />
      ) : (
        <button type="button" onClick={() => setAdding(true)} className="flex cursor-pointer items-center gap-1 rounded-md px-1 py-0.5 text-fg-3 hover:bg-row-hover hover:text-fg-2">
          <Plus className="size-3.5" /> Add tag
        </button>
      )}
    </div>
  );
}

function Inspector({ note, links, onHeading, onOpen }: { note: Note; links: readonly Note[]; onHeading: (id: string) => void; onOpen: (id: string) => void }) {
  const outline = headings(note.body);
  return (
    <aside aria-label="Inspector" className="w-[264px] shrink-0 overflow-y-auto border-l border-line bg-list px-4 py-3 text-[13px]">
      <h3 className="text-[12px] font-medium text-fg-3">Outline</h3>
      <ul className="mt-1.5 grid gap-0.5">
        {outline.map((h) => (
          <li key={h.id} style={{ paddingLeft: `${(h.level - 1) * 0.75}rem` }}>
            <button type="button" onClick={() => onHeading(h.id)} className="w-full cursor-pointer truncate rounded-md px-1.5 py-0.5 text-left text-fg-2 hover:bg-row-hover hover:text-fg">
              {h.text}
            </button>
          </li>
        ))}
      </ul>
      <h3 className="mt-5 text-[12px] font-medium text-fg-3">
        Backlinks <span className="font-normal">{links.length}</span>
      </h3>
      {links.length === 0 ? (
        <p className="mt-1.5 px-1.5 text-fg-3">No notes link here yet.</p>
      ) : (
        <ul className="mt-1.5 grid gap-1">
          {links.map((n) => (
            <li key={n.id}>
              <button type="button" onClick={() => onOpen(n.id)} className="w-full cursor-pointer rounded-md px-1.5 py-1 text-left hover:bg-row-hover">
                <span className="block truncate font-medium text-fg">{title(n.body)}</span>
                <span className="block truncate text-[12px] text-fg-3">{n.notebook}</span>
              </button>
            </li>
          ))}
        </ul>
      )}
    </aside>
  );
}

function ServerPane({
  note,
  now,
  sealed,
  size,
  fingerprint,
  onRekey,
}: {
  note: Note;
  now: Date;
  sealed: (text: string) => string;
  size: number | undefined;
  fingerprint: string | null;
  onRekey: () => void;
}) {
  return (
    <div className="max-w-[46rem] px-7 py-6 text-[13px]" data-testid="server-pane">
      <p className="flex items-center gap-2 text-[11px] font-semibold tracking-wide text-accent uppercase">
        <Lock className="size-3.5" /> What the server stores for this note
      </p>
      <dl className="mt-4 grid grid-cols-[auto_1fr] gap-x-6 gap-y-1.5 text-fg-2">
        <dt className="text-fg-3">Note</dt>
        <dd className="font-mono text-[12px]">n_{opaqueId(note.id)}</dd>
        <dt className="text-fg-3">Notebook</dt>
        <dd className="font-mono text-[12px]">b_{opaqueId(note.notebook)}</dd>
        <dt className="text-fg-3">Edited</dt>
        <dd>{editedSince(note.edited, now)}</dd>
        <dt className="text-fg-3">Size</dt>
        <dd>{size === undefined ? "…" : `${size.toLocaleString("en")} bytes`}</dd>
      </dl>
      <p className="mt-5 font-mono text-[12px] leading-relaxed break-all text-fg" data-testid="ciphertext">
        {sealed(note.body)}
      </p>
      <div className="mt-6 flex flex-wrap items-center gap-x-4 gap-y-2 border-t border-line pt-4 text-[12px] text-fg-3">
        <span>
          Key <span className="font-mono text-fg-2">{fingerprint ?? "…"}</span>, made in this tab and never sent
        </span>
        <button type="button" onClick={onRekey} className="ml-auto flex cursor-pointer items-center gap-1.5 rounded-md px-2 py-1 text-fg-2 ring-1 ring-line hover:bg-row-hover">
          <RefreshCw className="size-3.5" /> New key
        </button>
      </div>
      <p className="mt-6 text-fg-3">Turn off Server view to read and edit the note.</p>
    </div>
  );
}
