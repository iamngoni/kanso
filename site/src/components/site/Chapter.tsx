/**
 * One of the home page's feature chapters: its number and name, a title with
 * one word in the serif italic, what it does, and the app's own screenshots
 * behind tabs. The tabs are a real tablist (arrow keys move between them),
 * and every shot stays in the page so changing tab doesn't wait for a load.
 */
import { type KeyboardEvent, useId, useRef, useState } from "react";
import type { Chapter as ChapterData } from "../../lib/chapters";
import { cn } from "../../lib/cn";
import { Shot } from "../Shot";
import { Accented } from "./Accented";
import { Reveal } from "./Reveal";

export interface ChapterProps {
  chapter: ChapterData;
  /** Puts the screenshots on the left. */
  flip?: boolean;
}

export function Chapter({ chapter, flip = false }: ChapterProps) {
  const [active, setActive] = useState(0);
  const tabs = useRef<(HTMLButtonElement | null)[]>([]);
  const base = useId();
  const count = chapter.shots.length;

  const onKey = (event: KeyboardEvent<HTMLButtonElement>) => {
    const move = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[event.key];
    let next: number | undefined;
    if (move !== undefined) next = (active + move + count) % count;
    else if (event.key === "Home") next = 0;
    else if (event.key === "End") next = count - 1;
    if (next === undefined) return;
    event.preventDefault();
    setActive(next);
    tabs.current[next]?.focus();
  };

  return (
    <section id={chapter.id} aria-labelledby={`${base}-title`} className="page scroll-mt-20 py-[clamp(3.5rem,8vw,7rem)]">
      <div className={cn("grid items-start gap-x-14 gap-y-10 lg:grid-cols-12")}>
        <Reveal className={cn("lg:sticky lg:top-24 lg:col-span-4", flip && "lg:order-2 lg:col-start-9")}>
          <p className="eyebrow">
            <b>{chapter.number}</b> {chapter.name}
          </p>
          <h3 id={`${base}-title`} className="heading mt-5 text-[clamp(1.7rem,1.3rem+1.4vw,2.5rem)]">
            <Accented text={chapter.title} accent={chapter.accent} />
          </h3>
          <p className="mt-4 text-fg-2">{chapter.body}</p>
          <ul className="mt-7 grid gap-0 text-[0.9375rem]">
            {chapter.points.map((point) => (
              <li key={point.text} className="flex items-baseline justify-between gap-4 border-t border-line py-2.5 last:border-b">
                <span className="text-fg">{point.text}</span>
                {point.keys && <span className="kbd shrink-0">{point.keys}</span>}
              </li>
            ))}
          </ul>
        </Reveal>

        <Reveal step={1} className={cn("lg:col-span-8", flip && "lg:order-1 lg:col-start-1")}>
          <div role="tablist" aria-label={`${chapter.name}: screenshots`} className="mb-4 flex flex-wrap gap-1.5">
            {chapter.shots.map((item, i) => (
              <button
                key={item.tab}
                ref={(el) => {
                  tabs.current[i] = el;
                }}
                type="button"
                role="tab"
                id={`${base}-tab-${i}`}
                aria-selected={i === active}
                aria-controls={`${base}-panel-${i}`}
                tabIndex={i === active ? 0 : -1}
                onClick={() => setActive(i)}
                onKeyDown={onKey}
                className={cn(
                  "cursor-pointer rounded-full px-3.5 py-1.5 text-[0.875rem] transition-colors duration-200",
                  i === active ? "bg-fg text-app" : "text-fg-2 ring-1 ring-line hover:text-fg hover:ring-fg-3",
                )}
              >
                {item.tab}
              </button>
            ))}
          </div>
          <div className="crop grid">
            {chapter.shots.map((item, i) => (
              <div
                key={item.tab}
                role="tabpanel"
                id={`${base}-panel-${i}`}
                aria-labelledby={`${base}-tab-${i}`}
                hidden={i !== active}
                className="[grid-area:1/1] data-[on=true]:animate-[fade-up_500ms_var(--ease-out-quint)_both]"
                data-on={i === active}
              >
                <Shot
                  shot={item.shot}
                  figure={`Fig. ${chapter.number}.${i + 1}`}
                  caption={item.shot.alt}
                  imageClassName="aspect-[16/10] object-cover object-top-left shadow-window ring-0"
                />
              </div>
            ))}
          </div>
        </Reveal>
      </div>
    </section>
  );
}
