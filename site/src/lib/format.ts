/**
 * The format bar over the app's Edit mode: headings, lists, tasks, code,
 * links, images, tables and indents, each applied to the line or selection
 * the caret is in. Every function takes the text and selection and returns
 * the new ones, like lib/editing.
 */
import type { TextState } from "./editing";

export type Format = "h1" | "h2" | "h3" | "bullet" | "ordered" | "task" | "code" | "link" | "image" | "table" | "indent";

const PREFIX = /^(\s*)(#{1,6}\s+|[-*+]\s+\[[ xX]\]\s+|[-*+]\s+|\d{1,9}[.)]\s+)?/;

/** The lines the selection touches, as offsets into the text. */
function lineSpan(value: string, start: number, end: number): { from: number; to: number } {
  const from = value.lastIndexOf("\n", start - 1) + 1;
  const newline = value.indexOf("\n", Math.max(start, end - (end > start ? 1 : 0)));
  return { from, to: newline === -1 ? value.length : newline };
}

/** Each touched line with its old block prefix swapped for `make(i)`; the same prefix again takes it off. */
function prefixLines(state: TextState, make: (i: number) => string): TextState {
  const { value, start, end } = state;
  const { from, to } = lineSpan(value, start, end);
  const lines = value.slice(from, to).split("\n");
  const wanted = lines.map((_, i) => make(i));
  const already = lines.every((line, i) => {
    const m = PREFIX.exec(line);
    return (m?.[2] ?? "") === wanted[i] || (m?.[2] ?? "").replace(/\d+/, "1") === (wanted[i] as string).replace(/\d+/, "1");
  });
  const next = lines.map((line, i) => {
    const m = PREFIX.exec(line) as RegExpExecArray;
    const indent = m[1] ?? "";
    const rest = line.slice(m[0].length);
    return `${indent}${already ? "" : wanted[i]}${rest}`;
  });
  const text = next.join("\n");
  const delta = text.length - (to - from);
  const first = (next[0] as string).length - (lines[0] as string).length;
  return { value: value.slice(0, from) + text + value.slice(to), start: Math.max(from, start + first), end: Math.max(from, end + delta) };
}

/** Wraps the selection in `before` and `after`, or puts `empty` there with `pick` selected. */
function wrap(state: TextState, before: string, after: string, empty: string, pick: [number, number]): TextState {
  const { value, start, end } = state;
  const chosen = value.slice(start, end);
  if (chosen === "") {
    return { value: value.slice(0, start) + empty + value.slice(end), start: start + pick[0], end: start + pick[1] };
  }
  const text = `${before}${chosen}${after}`;
  return { value: value.slice(0, start) + text + value.slice(end), start: start + before.length, end: start + before.length + chosen.length };
}

const TABLE = "| Column | Column |\n| --- | --- |\n|  |  |\n";

export function applyFormat(state: TextState, format: Format): TextState {
  switch (format) {
    case "h1":
      return prefixLines(state, () => "# ");
    case "h2":
      return prefixLines(state, () => "## ");
    case "h3":
      return prefixLines(state, () => "### ");
    case "bullet":
      return prefixLines(state, () => "- ");
    case "ordered":
      return prefixLines(state, (i) => `${i + 1}. `);
    case "task":
      return prefixLines(state, () => "- [ ] ");
    case "code": {
      const chosen = state.value.slice(state.start, state.end);
      if (chosen.includes("\n")) return wrap(state, "```\n", "\n```", "", [0, 0]);
      return wrap(state, "`", "`", "`code`", [1, 5]);
    }
    case "link":
      return wrap(state, "[", "](https://)", "[text](https://)", [1, 5]);
    case "image":
      return wrap(state, "![", "](https://)", "![alt](https://)", [2, 5]);
    case "table": {
      const { value, start } = state;
      const lineStart = value.lastIndexOf("\n", start - 1) + 1;
      const onEmptyLine = value.slice(lineStart, start).trim() === "" && (value[start] ?? "\n") === "\n";
      const lead = onEmptyLine ? "" : "\n\n";
      const at = onEmptyLine ? start : value.indexOf("\n", start) === -1 ? value.length : value.indexOf("\n", start);
      const text = `${lead}${TABLE}`;
      return { value: value.slice(0, at) + text + value.slice(at), start: at + lead.length + 2, end: at + lead.length + 8 };
    }
    case "indent": {
      const { value, start, end } = state;
      const { from, to } = lineSpan(value, start, end);
      const lines = value.slice(from, to).split("\n");
      const text = lines.map((l) => `  ${l}`).join("\n");
      return { value: value.slice(0, from) + text + value.slice(to), start: start + 2, end: end + 2 * lines.length };
    }
  }
}
