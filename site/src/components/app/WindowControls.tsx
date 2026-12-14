/**
 * The window's three buttons, working: green spreads the window over the
 * whole page (not the screen), yellow puts it back where it was on the
 * page, and red never closes it, but says why in a joke. As on a Mac, the
 * symbols show while the pointer is over the buttons.
 */
import { Minus, Plus, X } from "lucide-react";
import { createContext, useContext } from "react";

export interface WindowActions {
  readonly expanded: boolean;
  onClose: () => void;
  onMinimize: () => void;
  onZoom: () => void;
}

export const WindowContext = createContext<WindowActions | null>(null);

/** What red says, in turn. Each is the app refusing to quit, politely. */
export const CLOSE_ERRORS: readonly { title: string; body: string }[] = [
  { title: "Kanso can't quit right now", body: "It's having too nice a time. Try again after one more note." },
  { title: "Error 418: I'm a notebook", body: "Not a teapot, and not something that closes. Your notes asked it to stay." },
  { title: "Close failed successfully", body: "This window lives in a web page. Closing the tab works, if you can bear to." },
  { title: "Permission denied", body: "This window is end-to-end encrypted. Even the close button can't get in." },
  { title: "Kanso is busy being calm", body: "Closing would be stressful. Have you tried Server view instead?" },
];

const DOT = "group/dot relative grid size-3 cursor-pointer place-items-center rounded-full ring-1 ring-black/10 ring-inset";
const GLYPH = "size-2 stroke-[3.2] text-black/55 opacity-0 transition-opacity group-hover/lights:opacity-100";

export function TrafficLights() {
  const actions = useContext(WindowContext);
  if (!actions) {
    return (
      <div aria-hidden="true" className="flex gap-2">
        <span className="size-3 rounded-full bg-[#ff5f57] ring-1 ring-black/10 ring-inset" />
        <span className="size-3 rounded-full bg-[#febc2e] ring-1 ring-black/10 ring-inset" />
        <span className="size-3 rounded-full bg-[#28c840] ring-1 ring-black/10 ring-inset" />
      </div>
    );
  }
  return (
    <div className="group/lights flex gap-2" role="group" aria-label="Window">
      <button type="button" aria-label="Close window" title="Close" onClick={actions.onClose} className={`${DOT} bg-[#ff5f57]`}>
        <X className={GLYPH} />
      </button>
      <button
        type="button"
        aria-label="Back to the page"
        title="Minimize"
        disabled={!actions.expanded}
        onClick={actions.onMinimize}
        className={`${DOT} bg-[#febc2e] disabled:cursor-default`}
      >
        <Minus className={GLYPH} />
      </button>
      <button
        type="button"
        aria-label={actions.expanded ? "Window fills the page" : "Fill the page"}
        aria-pressed={actions.expanded}
        title="Fill the page"
        onClick={actions.onZoom}
        className={`${DOT} bg-[#28c840]`}
      >
        <Plus className={GLYPH} />
      </button>
    </div>
  );
}

export function CloseError({ index, shown = true, onDismiss }: { index: number; shown?: boolean; onDismiss: () => void }) {
  const error = CLOSE_ERRORS[index % CLOSE_ERRORS.length] as (typeof CLOSE_ERRORS)[number];
  return (
    <div className="m-fade absolute inset-0 z-40 grid place-items-start justify-center bg-fg/10 pt-[12vh]" data-shown={shown} data-testid="close-error">
      <div
        role="alertdialog"
        aria-modal="true"
        aria-labelledby="close-error-title"
        aria-describedby="close-error-body"
        data-shown={shown}
        className="m-sheet w-[min(19rem,90%)] rounded-xl border border-line bg-elevated p-5 text-center shadow-2xl"
        onKeyDown={(e) => {
          if (e.key === "Escape") onDismiss();
        }}
      >
        <img src="/icon-512.png" alt="" width={48} height={48} className="mx-auto size-12" />
        <h2 id="close-error-title" className="mt-3 text-[14px] font-semibold text-fg">
          {error.title}
        </h2>
        <p id="close-error-body" className="mt-1.5 text-[12.5px] leading-snug text-fg-2">
          {error.body}
        </p>
        <button
          type="button"
          autoFocus
          onClick={onDismiss}
          className="mt-4 h-7 w-full cursor-pointer rounded-md bg-accent text-[13px] font-medium text-white hover:opacity-90"
        >
          OK
        </button>
      </div>
    </div>
  );
}
