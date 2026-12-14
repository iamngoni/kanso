/**
 * The Markdown editor: a textarea laid exactly over a coloured copy of its
 * text, so it types like a textarea and reads like the app's editor. The
 * keys the app treats kindly (pairs, Return in lists, Tab, Backspace) go
 * through lib/editing first. It reports the caret's line and column.
 */
import { type KeyboardEvent, useEffect, useLayoutEffect, useRef, useState } from "react";
import { type TextState, onBackspace, onEnter, onTab, onType } from "../../lib/editing";
import { scopeClass } from "../../lib/codeHighlight";
import { cn } from "../../lib/cn";
import { highlight } from "../../lib/markdown";
import { useHighlighter } from "./useHighlighter";

export interface Caret {
  readonly line: number;
  readonly column: number;
}

export interface EditorProps {
  value: string;
  onChange: (value: string) => void;
  onCaret?: (caret: Caret) => void;
  label: string;
  /** Number the lines in a gutter on the left, as the app's Edit mode does. */
  gutter?: boolean;
  /** Take the focus on mount, with the caret where `caret` says (the end by default). */
  autoFocus?: boolean;
  caret?: number;
  onBlur?: () => void;
  onEscape?: () => void;
  /** Set the Markdown in the page's own type, for Live mode, rather than the editor's monospace. */
  prose?: boolean;
  /**
   * The app's looks: "page" is Edit mode (the page's type, Markdown left in),
   * "split" is Split's source (monospace, numbered, the caret's line lit).
   */
  look?: "source" | "page" | "split";
  /** Hands the textarea to a caller that edits around the selection, like the format bar. */
  areaRef?: (el: HTMLTextAreaElement | null) => void;
}

export function caretAt(value: string, index: number): Caret {
  const before = value.slice(0, index);
  const line = before.split("\n").length;
  return { line, column: index - before.lastIndexOf("\n") };
}

export function Editor({ value, onChange, onCaret, label, gutter: numbered = false, autoFocus = false, caret, onBlur, onEscape, prose = false, look = "source", areaRef }: EditorProps) {
  const area = useRef<HTMLTextAreaElement>(null);
  const pending = useRef<{ start: number; end: number } | null>(null);
  const gutter = numbered || look === "split";
  const [line, setLine] = useState(0);
  const track = (c: Caret) => {
    setLine(c.line - 1);
    if (onCaret) onCaret(c);
  };

  useEffect(() => {
    const el = area.current;
    if (!autoFocus || !el) return;
    el.focus({ preventScroll: true });
    const at = Math.min(caret ?? el.value.length, el.value.length);
    el.setSelectionRange(at, at);
    track(caretAt(el.value, at));
  }, []);

  useLayoutEffect(() => {
    const el = area.current;
    if (el && pending.current) {
      el.setSelectionRange(pending.current.start, pending.current.end);
      pending.current = null;
    }
  });

  const report = () => {
    const el = area.current;
    if (el) track(caretAt(el.value, el.selectionStart));
  };

  const apply = (next: TextState | null, event: KeyboardEvent): void => {
    if (next === null) return;
    event.preventDefault();
    if (next.value !== value) {
      // The caret is restored once React has rewritten the textarea's text.
      pending.current = { start: next.start, end: next.end };
      onChange(next.value);
    } else {
      // Nothing re-renders, so move the caret now; leaving it pending would
      // pull it back on the next, unrelated keystroke.
      area.current?.setSelectionRange(next.start, next.end);
    }
    track(caretAt(next.value, next.start));
  };

  const onKeyDown = (event: KeyboardEvent<HTMLTextAreaElement>) => {
    if (event.key === "Escape" && onEscape) {
      event.preventDefault();
      onEscape();
      return;
    }
    if (event.nativeEvent.isComposing || event.metaKey || event.ctrlKey || event.altKey) return;
    const el = event.currentTarget;
    const state = { value: el.value, start: el.selectionStart, end: el.selectionEnd };
    if (event.key === "Enter" && !event.shiftKey) apply(onEnter(state), event);
    else if (event.key === "Tab") apply(onTab(state, event.shiftKey), event);
    else if (event.key === "Backspace") apply(onBackspace(state), event);
    else if (event.key.length === 1) apply(onType(state, event.key), event);
  };

  const lookClass = prose ? "source-prose" : look === "page" ? "source-page" : look === "split" ? "source-split" : undefined;
  useHighlighter(/^\s*(```|~~~)/m.test(value));
  const lines = highlight(value);

  return (
    <div className={cn("grid min-h-full", gutter && "pl-11")}>
      <pre aria-hidden="true" className={cn("source pointer-events-none m-0 [grid-area:1/1] text-fg", lookClass)}>
        {lines.map((spans, i) => (
          <span key={i} className={gutter ? cn("relative block", look === "split" && i === line && "active-line") : undefined}>
            {gutter && (
              <span
                className={cn("absolute top-0 -left-11 w-7 text-right tabular-nums select-none", look === "split" && i === line ? "text-fg-2" : "text-fg-3/70")}
                data-line={i + 1}
              >
                {i + 1}
              </span>
            )}
            {spans.map((span, k) => (
              <span key={k} className={span.scope ? scopeClass(span.scope) : span.tone === "plain" ? undefined : `tone-${span.tone}`}>
                {span.text}
              </span>
            ))}
            {(gutter || i === lines.length - 1) && spans.every((sp) => sp.text === "") ? " " : null}
            {!gutter && i < lines.length - 1 ? "\n" : null}
          </span>
        ))}
      </pre>
      <textarea
        ref={(el) => {
          area.current = el;
          areaRef?.(el);
        }}
        aria-label={label}
        value={value}
        spellCheck={false}
        autoCapitalize="sentences"
        onChange={(e) => {
          onChange(e.target.value);
          track(caretAt(e.target.value, e.target.selectionStart));
        }}
        onKeyDown={onKeyDown}
        onSelect={report}
        onClick={report}
        onBlur={onBlur}
        className={cn("source m-0 resize-none overflow-hidden border-0 bg-transparent p-0 text-transparent caret-accent outline-none [grid-area:1/1] selection:bg-accent/25 selection:text-transparent focus-visible:outline-none", lookClass)}
      />
    </div>
  );
}
