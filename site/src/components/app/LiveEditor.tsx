/**
 * Live mode: the note reads as its page, and the piece you click turns back
 * into its Markdown to edit, then into page again when you click away or
 * press Escape. Pieces are runs of lines between blank lines (lib/markdown's
 * liveBlocks); while one is open it keeps its own lines, even as you type
 * blank lines into it, so the caret never jumps to another piece.
 */
import { type MouseEvent, useState } from "react";
import { type LineRange, liveBlocks } from "../../lib/markdown";
import { type Caret, Editor } from "./Editor";
import { Preview } from "./Preview";

export interface LiveEditorProps {
  value: string;
  onChange: (value: string) => void;
  onCaret?: (caret: Caret) => void;
  onToggleTask: (line: number) => void;
  onOpenWiki: (target: string) => void;
  label: string;
}

interface Open {
  readonly start: number;
  readonly count: number;
}

/** The note with lines `start` to `start + count` replaced by `text`. */
export function replaceLines(value: string, start: number, count: number, text: string): string {
  const lines = value.split("\n");
  return [...lines.slice(0, start), ...text.split("\n"), ...lines.slice(start + count)].join("\n");
}

/** Whether a click landed on something that acts by itself, like a checkbox or a link. */
function interactive(event: MouseEvent): boolean {
  return (event.target as HTMLElement).closest("button, a, input, textarea") !== null;
}

export function LiveEditor({ value, onChange, onCaret, onToggleTask, onOpenWiki, label }: LiveEditorProps) {
  const [open, setOpen] = useState<Open | null>(null);
  const lines = value.split("\n");
  const ranges = liveBlocks(value);

  const piece = (range: LineRange) => {
    const source = lines.slice(range.start, range.end).join("\n");
    return (
      <div
        key={`p${range.start}`}
        data-testid="live-block"
        className="-mx-2 cursor-text rounded-md px-2 transition-colors hover:bg-row-hover/60"
        onClick={(event) => {
          if (interactive(event)) return;
          setOpen({ start: range.start, count: range.end - range.start });
        }}
      >
        <Preview source={source} onToggleTask={(line) => onToggleTask(range.start + line)} onOpenWiki={onOpenWiki} />
      </div>
    );
  };

  if (open === null) {
    return (
      <div className="flex min-h-full flex-col gap-[0.85em] pb-24" data-testid="live">
        {ranges.map(piece)}
        <button
          type="button"
          aria-label="Write at the end"
          className="block h-16 w-full cursor-text"
          onClick={() => {
            const last = ranges[ranges.length - 1];
            setOpen(last ? { start: last.start, count: last.end - last.start } : { start: 0, count: lines.length });
          }}
        />
      </div>
    );
  }

  const before = liveBlocks(lines.slice(0, open.start).join("\n"));
  const text = lines.slice(open.start, open.start + open.count).join("\n");
  const afterStart = open.start + open.count;
  const after = liveBlocks(lines.slice(afterStart).join("\n")).map((r) => ({ start: r.start + afterStart, end: r.end + afterStart }));

  return (
    <div className="flex min-h-full flex-col gap-[0.85em] pb-24" data-testid="live">
      {open.start > 0 ? before.map(piece) : null}
      <div className="m-enter -mx-2 rounded-md bg-row/60 px-2 py-0.5" data-testid="live-open">
        <Editor
          key={open.start}
          value={text}
          label={label}
          autoFocus
          prose
          onChange={(next) => {
            onChange(replaceLines(value, open.start, open.count, next));
            setOpen({ start: open.start, count: next.split("\n").length });
          }}
          {...(onCaret ? { onCaret: (c: Caret) => onCaret({ line: c.line + open.start, column: c.column }) } : {})}
          onBlur={() => setOpen(null)}
          onEscape={() => setOpen(null)}
        />
      </div>
      {after.map(piece)}
    </div>
  );
}
