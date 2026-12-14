/**
 * Kanso beside Obsidian, Notion, Bear and Apple Notes, from lib/compare: a
 * real table (it scrolls sideways on a phone, with the first column held),
 * Kanso's column picked out, and the date the other columns were checked
 * with their sources underneath.
 */
import { Check, Minus, X } from "lucide-react";
import { APPS, CHECKED_ON, type Cell, ROWS, SOURCES } from "../../lib/compare";
import { cn } from "../../lib/cn";

function Mark({ cell }: { cell: Cell | null }) {
  if (cell === null) return <span className="text-fg-3" aria-label="Not documented">—</span>;
  const icon =
    cell.tone === "yes" ? (
      <Check className="size-3.5 text-ok" aria-hidden="true" />
    ) : cell.tone === "no" ? (
      <X className="size-3.5 text-bad" aria-hidden="true" />
    ) : (
      <Minus className="size-3.5 text-warn" aria-hidden="true" />
    );
  return (
    <span className="flex items-start gap-2">
      <span className="mt-[0.3em] shrink-0">{icon}</span>
      <span>{cell.text}</span>
    </span>
  );
}

export function CompareTable({ className }: { className?: string }) {
  return (
    <div className={className}>
      <div className="-mx-[clamp(1rem,4vw,3rem)] overflow-x-auto px-[clamp(1rem,4vw,3rem)] [scrollbar-width:thin]">
        <table className="w-full min-w-[54rem] border-collapse text-left text-[0.875rem]">
          <caption className="sr-only">Kanso compared with Obsidian, Notion, Bear and Apple Notes</caption>
          <thead>
            <tr>
              <th scope="col" className="sticky left-0 z-10 w-[14rem] bg-app py-3 pr-4 font-mono text-[0.75rem] font-medium tracking-wide text-fg-3 uppercase">
                Checked {CHECKED_ON}
              </th>
              {APPS.map((app) => (
                <th
                  key={app}
                  scope="col"
                  className={cn("px-4 py-3 text-[0.9375rem] font-semibold", app === "Kanso" ? "rounded-t-[12px] bg-sidebar text-fg" : "text-fg-2")}
                >
                  {app}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {ROWS.map((row, i) => (
              <tr key={row.label} className="align-top">
                <th scope="row" className="sticky left-0 z-10 border-t border-line bg-app py-3 pr-4 font-medium text-fg">
                  {row.label}
                </th>
                {APPS.map((app) => (
                  <td
                    key={app}
                    className={cn(
                      "border-t border-line px-4 py-3 text-fg-2",
                      app === "Kanso" && "bg-sidebar text-fg",
                      app === "Kanso" && i === ROWS.length - 1 && "rounded-b-[12px]",
                    )}
                  >
                    <Mark cell={row.cells[app]} />
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <p className="mt-6 max-w-[52rem] text-[0.8125rem] leading-relaxed text-fg-3">
        Checked against each app's own pricing, help and security pages on {CHECKED_ON}. Prices are in US dollars, billed yearly where that's cheaper. A dash
        means we couldn't find it documented. Sources:{" "}
        {SOURCES.map((source, i) => (
          <span key={source.url}>
            <a href={source.url} className="ink-link" rel="noreferrer">
              {source.app} {SOURCES.slice(0, i + 1).filter((s) => s.app === source.app).length}
            </a>
            {i < SOURCES.length - 1 ? ", " : "."}
          </span>
        ))}
      </p>
    </div>
  );
}
