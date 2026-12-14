/**
 * The format bar over Edit mode, as the app has it: H1, H2, H3, then lists,
 * tasks, code, link, image, table and indent. Each button changes the line
 * or selection in the editor (lib/format) and puts the selection back.
 */
import { Code, Heading1, Heading2, Heading3, Image, IndentIncrease, Link, List, ListChecks, ListOrdered, Table } from "lucide-react";
import type { ReactNode, RefObject } from "react";
import { type Format, applyFormat } from "../../lib/format";

const GROUPS: readonly (readonly { format: Format; label: string; icon: ReactNode }[])[] = [
  [
    { format: "h1", label: "Heading 1", icon: <Heading1 /> },
    { format: "h2", label: "Heading 2", icon: <Heading2 /> },
    { format: "h3", label: "Heading 3", icon: <Heading3 /> },
  ],
  [
    { format: "bullet", label: "Bulleted list", icon: <List /> },
    { format: "ordered", label: "Numbered list", icon: <ListOrdered /> },
    { format: "task", label: "Task list", icon: <ListChecks /> },
    { format: "code", label: "Code", icon: <Code /> },
    { format: "link", label: "Link", icon: <Link /> },
    { format: "image", label: "Image", icon: <Image /> },
    { format: "table", label: "Table", icon: <Table /> },
    { format: "indent", label: "Indent", icon: <IndentIncrease /> },
  ],
];

export interface FormatBarProps {
  area: RefObject<HTMLTextAreaElement | null>;
  value: string;
  onChange: (value: string) => void;
}

export function FormatBar({ area, value, onChange }: FormatBarProps) {
  const run = (format: Format) => {
    const el = area.current;
    const next = applyFormat({ value, start: el?.selectionStart ?? value.length, end: el?.selectionEnd ?? value.length }, format);
    onChange(next.value);
    requestAnimationFrame(() => {
      el?.focus({ preventScroll: true });
      el?.setSelectionRange(next.start, next.end);
    });
  };
  return (
    <div role="toolbar" aria-label="Format" className="flex h-8 items-center gap-0.5 px-6">
      {GROUPS.map((group, g) => (
        <div key={g} className="flex items-center gap-0.5">
          {g > 0 && <span aria-hidden="true" className="mx-1.5 h-4 w-px bg-line" />}
          {group.map((b) => (
            <button
              key={b.format}
              type="button"
              aria-label={b.label}
              title={b.label}
              // Keep the editor's selection: a click would otherwise take the focus first.
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => run(b.format)}
              className="grid size-6 cursor-pointer place-items-center rounded-md text-fg-2 hover:bg-row-hover hover:text-fg [&_svg]:size-[14px] [&_svg]:stroke-[1.8]"
            >
              {b.icon}
            </button>
          ))}
        </div>
      ))}
    </div>
  );
}
