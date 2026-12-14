/**
 * Release notes: the last twenty releases from GitHub, newest first, each
 * with the notes it was published with. The desktop apps and the iPhone,
 * iPad and Android apps share version numbers, so one list covers them all.
 * When GitHub can't be read, the page says so and links to its releases.
 */
import { createFileRoute } from "@tanstack/react-router";
import { ReleaseBody } from "../components/ReleaseBody";
import { PageHeader } from "../components/site/PageHeader";
import { WhatsNewVideo } from "../components/WhatsNewVideo";
import { RELEASES_URL, formatDate } from "../lib/release";
import type { ReleaseNote } from "../lib/releases";
import { getReleaseNotes } from "../server/fns";

export const Route = createFileRoute("/releases")({
  loader: () => getReleaseNotes(),
  head: () => ({
    meta: [
      { title: "Release notes — Kanso" },
      { name: "description", content: "What changed in each version of Kanso, on the desktop, iPhone, iPad and Android." },
    ],
    links: [{ rel: "canonical", href: "https://kansoapp.app/releases" }],
  }),
  component: ReleasesPage,
});

function ReleasesPage() {
  const releases = Route.useLoaderData();
  return <ReleaseNotes releases={releases} />;
}

export function ReleaseNotes({ releases }: { releases: readonly ReleaseNote[] | null }) {
  const available = releases !== null && releases.length > 0;
  return (
    <section className="page pt-[clamp(3.5rem,9vw,7rem)] pb-[clamp(5rem,12vw,9rem)]">
      <PageHeader number="§" label="Release notes" title="What's new in Kanso." accent="new">
        {available ? (
          <>
            Kanso on your computer, iPhone, iPad and Android shares one version number, so these notes cover them all.
            Older versions are on{" "}
            <a href={RELEASES_URL} className="ink-link">
              GitHub
            </a>
            .
          </>
        ) : (
          <>
            The release notes couldn't be loaded just now. Every release is on{" "}
            <a href={RELEASES_URL} className="ink-link">
              Kanso's releases page on GitHub
            </a>
            .
          </>
        )}
      </PageHeader>

      {available && (
        <div className="relative mt-[clamp(3rem,7vw,5rem)] grid gap-16">
          <span aria-hidden="true" className="absolute top-2 bottom-0 left-[5px] w-px bg-line md:left-[calc(12rem+5px)]" />
          {releases.map((release, i) => (
            <article key={release.version} aria-labelledby={`v${release.version}`} className="relative grid gap-x-12 gap-y-4 pl-8 md:grid-cols-[12rem_minmax(0,46rem)] md:pl-0">
              <span aria-hidden="true" className={`absolute top-2.5 left-0 size-[11px] rounded-full ring-4 ring-app md:left-[12rem] ${i === 0 ? "bg-dot" : "bg-fg-3"}`} />
              <div className="md:sticky md:top-24 md:self-start md:pr-6 md:text-right">
                <h2 id={`v${release.version}`} className="font-mono text-[1.25rem] font-medium tracking-tight text-fg">
                  {release.version}
                </h2>
                <p className="mt-1 text-[0.875rem] text-fg-3">
                  <time dateTime={release.publishedAt}>{formatDate(release.publishedAt)}</time>
                  {" · "}
                  <a href={release.pageUrl} className="ink-link">
                    On GitHub
                  </a>
                </p>
              </div>
              <div className="min-w-0 md:pl-8">
              {/* A release that carries a video leads with it, as the apps' What's new sheet does. */}
              {release.videoUrl && <WhatsNewVideo url={release.videoUrl} version={release.version} className="mb-6" />}
              <ReleaseBody body={release.body} />
              </div>
            </article>
          ))}
        </div>
      )}
    </section>
  );
}
