/**
 * The home page's questions (lib/faq), as disclosures: each opens in place,
 * with a link to the longer answer when there is one. Native <details>, so
 * they work before any script and with find-in-page.
 */
import { Link } from "@tanstack/react-router";
import { Plus } from "lucide-react";
import { QUESTIONS } from "../../lib/faq";
import { cn } from "../../lib/cn";

export function Faq({ className }: { className?: string }) {
  return (
    <div className={cn("border-b border-line", className)}>
      {QUESTIONS.map((q) => (
        <details key={q.id} id={`faq-${q.id}`} className="group border-t border-line">
          <summary className="flex cursor-pointer list-none items-center justify-between gap-6 py-5 text-[1.0625rem] font-medium text-fg [&::-webkit-details-marker]:hidden">
            {q.question}
            <Plus className="size-4 shrink-0 text-fg-3 transition-transform duration-300 group-open:rotate-45" aria-hidden="true" />
          </summary>
          <div className="max-w-[44rem] pb-6 text-fg-2">
            <p>{q.answer}</p>
            {q.more && (
              <Link to={q.more.to} {...(q.more.hash ? { hash: q.more.hash } : {})} className="ink-link mt-3 inline-block text-[0.9375rem] text-fg">
                {q.more.label}
              </Link>
            )}
          </div>
        </details>
      ))}
    </div>
  );
}
