/**
 * Times the way the app's note list and editor say them, ported from
 * crates/kanso-app/src/grouping.rs: list headers are Pinned, Today,
 * Yesterday and each older day ("May 25", or "May 25, 2025" in another
 * year); rows show "09:41" today and the day otherwise; the editor's header
 * says "just now", "5 min ago", "3 h ago", then the day. Notes in the demo
 * store when they were edited as minutes before `now`.
 */

const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
const DAY_MS = 86_400_000;

/** The local day number of a time, for comparing days. */
function dayNumber(at: Date): number {
  return Math.round(new Date(at.getFullYear(), at.getMonth(), at.getDate()).getTime() / DAY_MS);
}

/** The moment `minutes` before `now`. */
export function minutesBefore(now: Date, minutes: number): Date {
  return new Date(now.getTime() - minutes * 60_000);
}

/** "Today", "Yesterday", "May 25", or "May 25, 2025" in another year. */
export function dayLabel(at: Date, now: Date): string {
  const diff = dayNumber(now) - dayNumber(at);
  if (diff === 0) return "Today";
  if (diff === 1) return "Yesterday";
  const date = `${MONTHS[at.getMonth()]} ${at.getDate()}`;
  return at.getFullYear() === now.getFullYear() ? date : `${date}, ${at.getFullYear()}`;
}

/** A list row's time: "09:41" today, otherwise the day. */
export function rowTime(minutesAgo: number, now: Date): string {
  const at = minutesBefore(now, minutesAgo);
  if (dayLabel(at, now) !== "Today") return dayLabel(at, now);
  return `${String(at.getHours()).padStart(2, "0")}:${String(at.getMinutes()).padStart(2, "0")}`;
}

/** The editor header's "Edited …": just now, N min ago, N h ago, then the day. */
export function editedSince(minutesAgo: number, now: Date): string {
  if (minutesAgo < 1) return "just now";
  if (minutesAgo < 60) return `${Math.floor(minutesAgo)} min ago`;
  if (minutesAgo < 24 * 60) return `${Math.floor(minutesAgo / 60)} h ago`;
  const label = dayLabel(minutesBefore(now, minutesAgo), now);
  return label === "Today" ? "today" : label === "Yesterday" ? "yesterday" : label;
}
