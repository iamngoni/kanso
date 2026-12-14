/**
 * The home page's comparison with other notes apps. Every cell is checked
 * against the vendor's own pricing, help or security page (the sources are
 * in SOURCES), and the date it was checked is CHECKED_ON. A cell we couldn't
 * confirm is null and shows as a dash, never as a guess. Kanso's column comes
 * from README.md and docs/ACCOUNTS.md.
 */

export const APPS = ["Kanso", "Obsidian", "Notion", "Bear", "Apple Notes"] as const;
export type App = (typeof APPS)[number];

/** A cell: plain text, with `yes` / `no` marking it for the icon and colour. */
export interface Cell {
  readonly text: string;
  readonly tone?: "yes" | "no" | "partly";
}

export interface Row {
  readonly label: string;
  readonly cells: Readonly<Record<App, Cell | null>>;
}

export const CHECKED_ON = "13 December 2026";

const yes = (text: string): Cell => ({ text, tone: "yes" });
const no = (text: string): Cell => ({ text, tone: "no" });
const partly = (text: string): Cell => ({ text, tone: "partly" });

export const ROWS: readonly Row[] = [
  {
    label: "Where notes live",
    cells: {
      Kanso: yes("On your device, in an encrypted library"),
      Obsidian: yes("Markdown files on your device"),
      Notion: no("Notion's servers"),
      Bear: yes("On your device"),
      "Apple Notes": yes("On your device and in iCloud"),
    },
  },
  {
    label: "Computers",
    cells: {
      Kanso: yes("macOS, Windows, Linux"),
      Obsidian: yes("macOS, Windows, Linux"),
      Notion: partly("macOS, Windows"),
      Bear: partly("macOS"),
      "Apple Notes": partly("macOS"),
    },
  },
  {
    label: "Phones",
    cells: {
      Kanso: yes("iPhone, iPad, Android"),
      Obsidian: yes("iPhone, iPad, Android"),
      Notion: yes("iPhone, iPad, Android"),
      Bear: partly("iPhone, iPad"),
      "Apple Notes": partly("iPhone, iPad"),
    },
  },
  {
    label: "Sync included",
    cells: {
      Kanso: yes("Yes, free"),
      Obsidian: no("Paid, from $4 a month"),
      Notion: yes("Yes"),
      Bear: no("With Pro, $3.99 a month"),
      "Apple Notes": yes("Yes, with iCloud"),
    },
  },
  {
    label: "Sync is end-to-end encrypted",
    cells: {
      Kanso: yes("Always"),
      Obsidian: yes("By default"),
      Notion: no("No"),
      Bear: partly("Only with Advanced Data Protection"),
      "Apple Notes": partly("Only with Advanced Data Protection"),
    },
  },
  {
    label: "Works fully offline",
    cells: {
      Kanso: yes("Yes"),
      Obsidian: yes("Yes"),
      Notion: partly("Pages you mark for offline"),
      Bear: yes("Yes"),
      "Apple Notes": yes("Yes"),
    },
  },
  {
    label: "Native desktop app",
    cells: {
      Kanso: yes("Yes, Rust, drawn by the GPU"),
      Obsidian: no("No, Electron"),
      Notion: null,
      Bear: yes("Yes"),
      "Apple Notes": yes("Yes"),
    },
  },
  {
    label: "Lock a note with a password",
    cells: {
      Kanso: yes("Yes, with Touch ID or Windows Hello"),
      Obsidian: no("No"),
      Notion: no("No"),
      Bear: yes("Yes, with Pro"),
      "Apple Notes": yes("Yes"),
    },
  },
  {
    label: "Live editing with others",
    cells: {
      Kanso: yes("Yes, end-to-end encrypted"),
      Obsidian: no("No"),
      Notion: yes("Yes"),
      Bear: null,
      "Apple Notes": yes("Yes"),
    },
  },
  {
    label: "Open source",
    cells: {
      Kanso: yes("Yes, AGPL-3.0"),
      Obsidian: no("No"),
      Notion: no("No"),
      Bear: no("No"),
      "Apple Notes": no("No"),
    },
  },
  {
    label: "Price",
    cells: {
      Kanso: yes("Free"),
      Obsidian: partly("Free; Sync from $4 a month"),
      Notion: partly("Free; Plus $10 a seat a month"),
      Bear: partly("Free; Pro $3.99 a month"),
      "Apple Notes": yes("Free"),
    },
  },
];

/** Where each competitor's cells come from. */
export const SOURCES: readonly { readonly app: App; readonly url: string }[] = [
  { app: "Obsidian", url: "https://obsidian.md/pricing" },
  { app: "Obsidian", url: "https://obsidian.md/help/sync/security" },
  { app: "Obsidian", url: "https://obsidian.md/help/sync/collaborate" },
  { app: "Notion", url: "https://www.notion.com/pricing" },
  { app: "Notion", url: "https://www.notion.com/help/security-and-privacy" },
  { app: "Notion", url: "https://www.notion.com/help/guides/working-offline-in-notion-everything-you-need-to-know" },
  { app: "Bear", url: "https://bear.app/faq/features-and-price-of-bear-pro/" },
  { app: "Bear", url: "https://bear.app/faq/syncing-privacy/" },
  { app: "Apple Notes", url: "https://support.apple.com/en-us/102651" },
  { app: "Apple Notes", url: "https://support.apple.com/en-us/102537" },
];

/** How many rows each app answers with a `yes`: for the summary under the table. */
export function yesCount(app: App, rows: readonly Row[] = ROWS): number {
  return rows.filter((row) => row.cells[app]?.tone === "yes").length;
}
