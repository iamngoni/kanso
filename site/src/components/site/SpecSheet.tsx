/**
 * Under the hood, as a spec sheet (lib/specs): each part of Kanso, what it
 * does in a sentence, and the exact primitives in the mono face. Then the
 * size of the work, dated, in a single ruled line rather than big numbers.
 */
import { AS_OF, LEDGER, SPECS } from "../../lib/specs";
import { cn } from "../../lib/cn";
import { Reveal } from "./Reveal";

export function SpecSheet({ className }: { className?: string }) {
  return (
    <div className={className}>
      <dl className="ledger grid">
        {SPECS.map((spec, i) => (
          <Reveal key={spec.part} step={i % 4} className="grid gap-x-8 gap-y-2 py-5 md:grid-cols-[10rem_minmax(0,1fr)_minmax(0,1fr)]">
            <dt className="font-mono text-[0.8125rem] text-fg-3">
              <span className="text-fg-3/70 tabular-nums">{String(i + 1).padStart(2, "0")}</span>&ensp;{spec.part}
            </dt>
            <dd className="text-fg">{spec.detail}</dd>
            <dd className="flex flex-wrap content-start gap-1.5">
              {spec.terms.map((term) => (
                <span key={term} className="rounded-[6px] bg-sidebar px-2 py-0.5 font-mono text-[0.75rem] text-fg-2 ring-1 ring-line">
                  {term}
                </span>
              ))}
            </dd>
          </Reveal>
        ))}
      </dl>
      <div className={cn("mt-12 grid grid-cols-2 gap-px overflow-hidden rounded-[12px] bg-line ring-1 ring-line sm:grid-cols-3 lg:grid-cols-5")}>
        {LEDGER.map((item) => (
          <div key={item.label} className="bg-app px-5 py-5">
            <p className="text-[1.6rem] font-semibold tracking-[-0.03em] text-fg tabular-nums">{item.value}</p>
            <p className="mono-note mt-1">{item.label}</p>
          </div>
        ))}
      </div>
      <p className="mono-note mt-3">Counted in the repository, {AS_OF}.</p>
    </div>
  );
}
