/**
 * The home page's feature chapters: what Kanso does, grouped the way people
 * use it, each with real screenshots from the app's snapshot harness
 * (crates/kanso-app/src/snapshots.rs, in public/shots). The claims follow
 * README.md and change with it.
 */
import type { ShotSource } from "../components/Shot";

/** A screenshot shown in a chapter, with the tab that shows it. */
export interface ChapterShot {
  readonly tab: string;
  readonly shot: ShotSource;
}

export interface Chapter {
  readonly id: string;
  readonly number: string;
  readonly name: string;
  readonly title: string;
  /** The word in the title set in the serif italic. */
  readonly accent: string;
  readonly body: string;
  readonly points: readonly { readonly text: string; readonly keys?: string }[];
  readonly shots: readonly ChapterShot[];
}

const W = { width: 2400, height: 1500 } as const;

export const CHAPTERS: readonly Chapter[] = [
  {
    id: "write",
    number: "01",
    name: "Write",
    title: "Markdown that gets out of the way.",
    accent: "out of the way.",
    body: "Write in plain Markdown and see it drawn as you go. Brackets pair, lists continue, links paste as links, and nothing asks for your attention.",
    points: [
      { text: "Live preview hides the marks except on the line you're on", keys: "⌘4" },
      { text: "Focus mode, typewriter scrolling and a word goal per note" },
      { text: "Mermaid diagrams, math and Excalidraw drawings in the note's theme" },
      { text: "Vim keys, if your fingers know them" },
      { text: "Dictation that runs on your device, in 25 languages" },
    ],
    shots: [
      { tab: "Live preview", shot: { name: "live-rich", alt: "A note in live preview: headings, lists, a table, math and a drawing, with the Markdown marks hidden.", ...W, crop: true } },
      { tab: "Focus", shot: { name: "focus-word-goal", alt: "Focus mode: only the page, with a word goal in the corner.", ...W } },
      { tab: "Vim", shot: { name: "vim-normal", alt: "The editor in Vim's normal mode.", ...W } },
      { tab: "Quick open", shot: { name: "palette-headings", alt: "Quick open listing notes and the headings inside them.", ...W } },
    ],
  },
  {
    id: "connect",
    number: "02",
    name: "Connect",
    title: "Notes that know what they're about.",
    accent: "about.",
    body: "Type [[ to link one note to another. Kanso shows what links back, with the sentence around it, and finds the mentions you haven't linked yet.",
    points: [
      { text: "Wiki-links with autocomplete, backlinks with their context", keys: "[[" },
      { text: "Unlinked mentions, and related notes found by meaning on your device" },
      { text: "A graph of how everything connects" },
      { text: "Every version of a note, and what changed between them" },
    ],
    shots: [
      { tab: "Links", shot: { name: "wiki-autocomplete", alt: "Typing a wiki-link, with matching notes offered.", ...W } },
      { tab: "Graph", shot: { name: "graph", alt: "The graph view: notes as dots joined by their links.", ...W } },
      { tab: "Outline", shot: { name: "inspector-outline", alt: "The inspector beside a note, with its outline and links.", ...W } },
      { tab: "History", shot: { name: "history", alt: "A note's history, with the changes since an earlier version highlighted.", ...W } },
    ],
  },
  {
    id: "plan",
    number: "03",
    name: "Plan",
    title: "Your day, gathered from your notes.",
    accent: "gathered",
    body: "A task is a line that starts with - [ ]. Give it a date in plain words, fri 3pm every week, and it shows up in Overview, Tasks and the Schedule, beside the note it came from.",
    points: [
      { text: "Overview brings today's events, reminders and tasks together" },
      { text: "Dates and repeats typed in plain words" },
      { text: "A Schedule by month or week, where dragging moves a date" },
      { text: "Today's note in a Journal, and boards for anything with a status", keys: "⌘D" },
    ],
    shots: [
      { tab: "Overview", shot: { name: "overview", alt: "Overview: today's tasks, two of them late, and the notes to pick up again.", ...W } },
      { tab: "Tasks", shot: { name: "tasks", alt: "Tasks from every note: overdue, today and upcoming.", ...W } },
      { tab: "Schedule", shot: { name: "schedule-month", alt: "The Schedule by month, with tasks on their days.", ...W } },
      { tab: "Board", shot: { name: "task-board", alt: "A board of tasks in columns by status.", ...W } },
    ],
  },
  {
    id: "draw",
    number: "04",
    name: "Draw & read",
    title: "Room to think in more than words.",
    accent: "more than words.",
    body: "Sketch inside a note, lay ideas out on an endless canvas, and read PDFs beside your notes, highlighting as you go.",
    points: [
      { text: "Excalidraw drawings inside a note, in its theme" },
      { text: "Canvases of cards, arrows and ink" },
      { text: "A PDF reader with highlights and ink, in a sandboxed process" },
      { text: "Present any note as slides" },
    ],
    shots: [
      { tab: "Drawing", shot: { name: "drawing", alt: "A sketch drawn inside a note.", ...W } },
      { tab: "Canvas", shot: { name: "canvas-embed", alt: "A canvas embedded in a note.", ...W } },
      { tab: "PDF", shot: { name: "pdf-highlights", alt: "A PDF open beside a note, with passages highlighted.", width: 2400, height: 1137 } },
    ],
  },
  {
    id: "share",
    number: "05",
    name: "Share",
    title: "Share a note, not your notebook.",
    accent: "not your notebook.",
    body: "Write together in real time, comment and mention, or publish a page anyone can read. Sharing stays end-to-end encrypted, and a locked note stays locked.",
    points: [
      { text: "Live editing with cursors, comments and @mentions" },
      { text: "Shared notebooks with View, Comment, Edit and Owner" },
      { text: "Publish a note as a web page whose key never reaches the server" },
      { text: "Lock a note or a notebook; open it with Touch ID or Windows Hello" },
    ],
    shots: [
      { tab: "Comments", shot: { name: "comments", alt: "A shared note with comments beside it.", ...W } },
      { tab: "Publish", shot: { name: "publish-published", alt: "The publish sheet, showing the note's link.", ...W } },
      { tab: "Lock", shot: { name: "lock-dialog", alt: "Locking a note with a password.", ...W } },
    ],
  },
  {
    id: "agents",
    number: "06",
    name: "Ask & automate",
    title: "Your notes, on speaking terms with your tools.",
    accent: "speaking terms",
    body: "Ask your notes a question and see which notes the answer came from. Give an agent a key to your library, and say exactly what it may read and change.",
    points: [
      { text: "Ask, with the notes it used named under every answer" },
      { text: "Bring your own model, or run one on your machine" },
      { text: "A local API and MCP server, with a key per agent" },
      { text: "Quick capture from anywhere", keys: "⌃⌥Space" },
    ],
    shots: [
      { tab: "Ask", shot: { name: "ask-receipts", alt: "Ask: an answer with the notes it used listed under it.", ...W } },
      { tab: "API keys", shot: { name: "settings-api", alt: "Settings › Local API, with a key for each agent.", ...W, light: false } },
      { tab: "Voice", shot: { name: "voice-writing", alt: "Dictation writing words into a note as they're spoken.", ...W, light: false } },
    ],
  },
];
