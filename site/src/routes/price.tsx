/**
 * Price: what Kanso costs (nothing), what sync includes and its limits, and a
 * promise to say so here first if that ever changes. The sync limits come from
 * src/lib/quota.ts, which mirrors docs/ACCOUNTS.md ("Quotas and capacity").
 */
import { createFileRoute } from "@tanstack/react-router";
import { PageHeader } from "../components/site/PageHeader";
import { QUOTA_FILES_BYTES, QUOTA_NOTES_BYTES, QUOTA_UPLOAD_PER_DAY_BYTES, formatSize } from "../lib/quota";
import { REPOSITORY_URL } from "../lib/release";

export const Route = createFileRoute("/price")({
  head: () => ({
    meta: [
      { title: "What Kanso costs — Kanso" },
      { name: "description", content: "Kanso is free software under the AGPL-3.0. No subscription, no trial and no paid tier. Sync is included, with stated limits." },
    ],
    links: [{ rel: "canonical", href: "https://kansoapp.app/price" }],
  }),
  component: Price,
});

const h2 = "heading";

/** The receipt: everything Kanso is, and what each costs. */
export const RECEIPT: readonly (readonly [string, string])[] = [
  ["Kanso for macOS, Windows and Linux", "Every feature, every update"],
  ["Kanso Pocket for iPhone, iPad and Android", "The same app, on the same core"],
  ["End-to-end encrypted sync", "Every device you own"],
  ["Shared notes and notebooks", "Live editing, comments, roles"],
  ["Publishing", "Sealed pages, keys in the link"],
];

export function Price() {
  const limits = [
    ["Notes", `${formatSize(QUOTA_NOTES_BYTES)} per account`],
    ["Files", `${formatSize(QUOTA_FILES_BYTES)} per account`],
    ["Uploads", `${formatSize(QUOTA_UPLOAD_PER_DAY_BYTES)} a day`],
  ];
  return (
    <article className="page pt-[clamp(3.5rem,9vw,7rem)] pb-[clamp(5rem,12vw,9rem)]">
      <PageHeader number="§" label="Price" title="What Kanso costs" accent="costs">
        <strong className="font-semibold text-fg">Nothing.</strong> Kanso is free software under the AGPL-3.0. There's no subscription, no trial and no paid
        tier, on the desktop or the phone.
      </PageHeader>

      <figure aria-label="What you get, and what it costs" className="crop mt-[clamp(3rem,7vw,5rem)] max-w-[44rem] rounded-[14px] bg-elevated p-6 ring-1 ring-line sm:p-9">
        <p className="mono-note flex justify-between uppercase">
          <span>Kanso</span>
          <span>Per month · per year · for good</span>
        </p>
        <ul className="mt-6 grid">
          {RECEIPT.map(([item, detail]) => (
            <li key={item} className="flex items-baseline gap-3 border-t border-dashed border-line py-3.5">
              <span className="min-w-0">
                <span className="block text-fg">{item}</span>
                <span className="block text-[0.875rem] text-fg-3">{detail}</span>
              </span>
              <span aria-hidden="true" className="flex-1" />
              <span className="font-mono text-fg tabular-nums">0.00</span>
            </li>
          ))}
        </ul>
        <p className="flex items-baseline justify-between border-t-2 border-fg pt-4">
          <span className="font-medium text-fg">Total</span>
          <span className="font-mono text-[1.75rem] font-medium text-fg tabular-nums">0.00</span>
        </p>
      </figure>

      <div className="mt-[clamp(3.5rem,8vw,6rem)] grid gap-14 lg:grid-cols-12">
        <section aria-labelledby="sync" className="lg:col-span-7">
          <h2 id="sync" className={h2}>
            Sync is included
          </h2>
          <p className="mt-4 text-fg-2">
            Notes and files are end-to-end encrypted before they leave your device. Each account can hold up to {formatSize(QUOTA_NOTES_BYTES)} of notes and{" "}
            {formatSize(QUOTA_FILES_BYTES)} of files, and upload up to {formatSize(QUOTA_UPLOAD_PER_DAY_BYTES)} a day. Shared notebooks count against their
            owner's space.
          </p>
          <dl className="ledger mt-8 grid">
            {limits.map(([term, detail]) => (
              <div key={term} className="grid gap-1 py-4 sm:grid-cols-[11rem_1fr] sm:gap-6">
                <dt className="font-mono text-[0.875rem] text-fg-3">{term}</dt>
                <dd className="text-fg">{detail}</dd>
              </div>
            ))}
          </dl>
        </section>

        <div className="grid content-start gap-14 lg:col-span-4 lg:col-start-9">
          <section aria-labelledby="self-host">
            <h2 id="self-host" className={h2}>
              You can run your own sync server
            </h2>
            <p className="mt-4 text-fg-2">
              The server is in the same repository, under the same licence.{" "}
              <a href={REPOSITORY_URL} className="ink-link">
                Source code
              </a>
            </p>
          </section>
          <section aria-labelledby="change">
            <h2 id="change" className={h2}>
              If this ever changes
            </h2>
            <p className="mt-4 text-fg-2">It will say so here first, and nothing you already have will stop working.</p>
          </section>
        </div>
      </div>
    </article>
  );
}
