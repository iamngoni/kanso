/**
 * The home page, set out like a plate in an engineer's notebook. It opens
 * with the app itself running in the browser (annotated), says what Kanso
 * stands for in one paragraph, then walks through what it does in six
 * chapters of real screenshots, the phone app, the sync path working in the
 * page, how it's built, how it compares, and the questions people ask.
 * Release data comes from `getSiteData`; without GitHub the buttons point to
 * its releases page instead.
 */
import { Link, createFileRoute } from "@tanstack/react-router";
import { ArrowUpRight, Check, X } from "lucide-react";
import { AndroidStore, AppStoreBadge } from "../components/AppStoreBadge";
import { DownloadCta } from "../components/DownloadCta";
import { Logo } from "../components/Logo";
import { KansoWindow } from "../components/app/KansoWindow";
import { Accented } from "../components/site/Accented";
import { Architecture } from "../components/site/Architecture";
import { Chapter } from "../components/site/Chapter";
import { CompareTable } from "../components/site/CompareTable";
import { Faq } from "../components/site/Faq";
import { Phone } from "../components/site/Phone";
import { Reveal } from "../components/site/Reveal";
import { SealDemo } from "../components/site/SealDemo";
import { SpecSheet } from "../components/site/SpecSheet";
import { CHAPTERS } from "../lib/chapters";
import { CANNOT_SEE, CAN_SEE } from "../lib/privacy";
import { ANDROID_URL, APP_STORE_URL } from "../lib/stores";
import { getSiteData } from "../server/fns";

export const Route = createFileRoute("/")({
  loader: () => getSiteData(),
  component: Home,
});

function Home() {
  const { release, platform } = Route.useLoaderData();
  return (
    <>
      <Hero version={release?.version ?? null}>
        <DownloadCta release={release} platform={platform} className="fade-up mt-9 [--step:3]" />
      </Hero>
      <Plainly />
      <Features />
      <Pocket />
      <Security />
      <UnderTheHood />
      <Compare />
      <Questions />
      <Closing>
        <DownloadCta release={release} platform={platform} className="mt-8 justify-center" />
      </Closing>
    </>
  );
}

/** A section's opening: label, title with its accent, and a lede. */
function SectionHead({
  id,
  number,
  label,
  title,
  accent,
  children,
  className,
}: {
  id: string;
  number: string;
  label: string;
  title: string;
  accent: string;
  children?: React.ReactNode;
  className?: string;
}) {
  return (
    <Reveal className={className}>
      <p className="eyebrow">
        <b>{number}</b> {label}
      </p>
      <h2 id={id} className="title mt-5 max-w-[20ch]">
        <Accented text={title} accent={accent} />
      </h2>
      {children && <div className="lede mt-5 max-w-[40rem]">{children}</div>}
    </Reveal>
  );
}

const CALLOUTS: readonly { n: string; at: string; text: React.ReactNode }[] = [
  { n: "1", at: "left-[9%]", text: "Overview, notes, tasks and tags, as the app lays them out" },
  { n: "2", at: "left-[46%]", text: "Live mode: click a paragraph and type in it" },
  { n: "3", at: "right-[3%]", text: "Server view: the same library as the server stores it" },
];

function Hero({ version, children }: { version: string | null; children: React.ReactNode }) {
  return (
    <section className="relative overflow-x-clip">
      <div aria-hidden="true" className="paper-grid pointer-events-none absolute inset-x-0 -top-14 h-[44rem]" />
      <div className="page relative pt-[clamp(2.5rem,7vw,5.5rem)]">
        <p className="eyebrow fade-up">
          <b>{version ? `v${version}` : "Kanso"}</b> macOS · Windows · Linux · iPhone · Android
        </p>
        <h1 className="display fade-up mt-6 max-w-[14ch] [--step:1]">
          A quiet place for everything you <span className="accent">write down.</span>
        </h1>
        <p className="lede fade-up mt-7 max-w-[40rem] [--step:2]">
          Kanso is a Markdown notebook for your computer and your phone. Your notes stay on your device, encrypted, and sync end-to-end encrypted.
          Native, fast, and free software.
        </p>
        {children}
        <p className="fade-up mt-4 text-[0.875rem] text-fg-3 [--step:3]">
          Kanso Pocket is on{" "}
          <a href={APP_STORE_URL} className="ink-link text-fg-2 hover:text-fg">
            the App Store
          </a>
          {ANDROID_URL && (
            <>
              {" "}
              and{" "}
              <a href={ANDROID_URL} className="ink-link text-fg-2 hover:text-fg">
                Google Play
              </a>
            </>
          )}
          .
        </p>
        <div aria-hidden="true" className="absolute top-[clamp(2.5rem,7vw,5.5rem)] right-[clamp(1rem,4vw,3rem)] hidden w-[15rem] xl:block 2xl:w-[16.5rem]">
          <div className="window-in rotate-[4deg]">
            <Phone screen="note_list" alt="" eager />
          </div>
          <p className="mono-note mt-6 text-center">Kanso Pocket · iPhone · Android</p>
        </div>
      </div>

      <div className="page-wide relative mt-[clamp(3rem,7vw,5.5rem)]">
        <div aria-hidden="true" className="relative hidden h-20 lg:block">
          {CALLOUTS.map((c) => (
            <div key={c.n} className={`absolute bottom-0 ${c.at} flex w-[15rem] flex-col items-start`}>
              <p className="mono-note flex gap-2 pb-2">
                <span className="grid size-[1.15rem] shrink-0 place-items-center rounded-full bg-fg text-[0.625rem] font-semibold text-app">{c.n}</span>
                <span>{c.text}</span>
              </p>
              <span className="ml-[0.55rem] h-6 w-px bg-fg-3/60" />
            </div>
          ))}
        </div>
        <div className="crop">
          <KansoWindow className="window-in" />
        </div>
        <p className="mono-note mt-5 flex flex-wrap justify-between gap-x-6 gap-y-1">
          <span>
            <span className="text-fg-2">Fig. 1</span>&ensp;Kanso, sketched in your browser. Nothing you type here leaves this tab.
          </span>
          <span>
            Press <span className="kbd">⌘K</span> to look around
          </span>
        </p>
      </div>
    </section>
  );
}

const PLAINLY: readonly (readonly [string, string])[] = [
  ["Kanso keeps your notes on your computer,", " in a library it encrypts on the disk, and all of it works offline."],
  [" When you sync, each note is sealed before it leaves,", " so the server holds ciphertext and a few counts, and nothing it could read."],
  [" It's a native app,", " written in Rust and drawn by your graphics card, so it's quick and keeps out of the way."],
  [" And it's free software:", " if we ever stop, the code doesn't."],
];

function Plainly() {
  return (
    <section aria-label="What Kanso stands for" className="page pt-[clamp(6rem,14vw,11rem)]">
      <Reveal>
        <p className="eyebrow">
          <b>§</b> In plain words
        </p>
        <p className="mt-8 max-w-[56rem] text-[clamp(1.5rem,1.1rem+1.6vw,2.5rem)] leading-[1.25] font-medium tracking-[-0.022em]">
          {PLAINLY.map(([lead, rest]) => (
            <span key={lead}>
              <span className="text-fg">{lead}</span>
              <span className="text-fg-3">{rest}</span>
            </span>
          ))}
        </p>
      </Reveal>
    </section>
  );
}

function Features() {
  return (
    <section aria-labelledby="features" className="pt-[clamp(6rem,14vw,11rem)]">
      <div className="page">
        <SectionHead id="features" number="02" label="What it does" title="Everything a notebook should do, and nothing it shouldn't." accent="nothing it shouldn't.">
          Six things Kanso does well. Every picture below is the real app, drawn by its own snapshot tests from a demo library.
        </SectionHead>
        <nav aria-label="Chapters" className="mt-10 flex flex-wrap gap-2">
          {CHAPTERS.map((c) => (
            <a
              key={c.id}
              href={`#${c.id}`}
              className="group inline-flex items-center gap-2 rounded-full py-1.5 pr-3.5 pl-2 text-[0.875rem] text-fg-2 ring-1 ring-line transition-colors hover:text-fg hover:ring-fg-3"
            >
              <span className="rounded-full bg-sidebar px-1.5 font-mono text-[0.6875rem] text-fg-3 group-hover:text-dot">{c.number}</span>
              {c.name}
            </a>
          ))}
        </nav>
      </div>
      <div className="mt-6">
        {CHAPTERS.map((chapter, i) => (
          <div key={chapter.id} className={i > 0 ? "border-t border-line" : undefined}>
            <Chapter chapter={chapter} flip={i % 2 === 1} />
          </div>
        ))}
      </div>
    </section>
  );
}

const POCKET_POINTS = [
  "The same notes, tasks and notebooks, kept in step with your computer",
  "The same Rust core underneath: the same library, sealing and rendering",
  "Works offline, and syncs when it can",
  "Lock notes, and open them on any of your devices with the same password",
  "Capture, add a task or search from Shortcuts and the share sheet",
  "Room for the list beside the note on an iPad or an Android tablet",
];

function Pocket() {
  return (
    <section aria-labelledby="pocket" className="relative overflow-x-clip border-t border-line bg-sidebar/60 py-[clamp(5rem,12vw,9rem)]">
      <div className="page grid items-center gap-x-16 gap-y-14 lg:grid-cols-12">
        <div className="lg:col-span-5">
          <SectionHead id="pocket" number="03" label="Kanso Pocket" title="The same notebook, in your pocket." accent="in your pocket.">
            Kanso Pocket is Kanso for iPhone, iPad and Android. Not a companion, not a viewer: the same app, built on the same core.
          </SectionHead>
          <Reveal step={1}>
            <ul className="ledger mt-9 grid text-[0.9375rem]">
              {POCKET_POINTS.map((point) => (
                <li key={point} className="flex gap-3 py-2.5 text-fg">
                  <Check className="mt-1 size-3.5 shrink-0 text-dot" aria-hidden="true" />
                  {point}
                </li>
              ))}
            </ul>
            <div className="mt-8 flex flex-wrap items-center gap-x-5 gap-y-3">
              <AppStoreBadge />
              <AndroidStore url={ANDROID_URL} />
            </div>
          </Reveal>
        </div>
        <div className="relative mx-auto grid w-full max-w-[38rem] grid-cols-[1fr_1.12fr_1fr] items-center lg:col-span-7">
          <Reveal step={1} className="z-0 translate-x-[12%] -rotate-[5deg]">
            <Phone screen="note" alt="Kanso Pocket on an iPhone: a note with tasks, open in the editor." />
          </Reveal>
          <Reveal step={0} className="z-10">
            <Phone screen="note_list" alt="Kanso Pocket on an iPhone: All Notes, with pinned and today's notes." eager />
          </Reveal>
          <Reveal step={2} className="z-0 -translate-x-[12%] rotate-[5deg]">
            <Phone screen="schedule_agenda" kind="android" alt="Kanso Pocket on Android: the Schedule as an agenda, with tasks by day." />
          </Reveal>
          <p className="mono-note col-span-3 mt-8 text-center">
            <span className="text-fg-2">Fig. 2</span>&ensp;Kanso Pocket, drawn by its own golden tests.
          </p>
        </div>
      </div>
    </section>
  );
}

function Security() {
  return (
    <section aria-labelledby="security" className="page scroll-mt-16 pt-[clamp(6rem,14vw,11rem)]">
      <SectionHead id="security" number="04" label="Security" title="Sealed before it leaves." accent="before it leaves.">
        Every note is encrypted on your device, with a key that never reaches the server. Try it: what you type below is sealed in this tab, exactly
        as a note is before it syncs.
      </SectionHead>
      <Reveal step={1} className="mt-12">
        <SealDemo />
      </Reveal>
      <div className="mt-16 grid gap-12 lg:grid-cols-12">
        <Reveal className="lg:col-span-5">
          <h3 className="font-mono text-[0.75rem] tracking-wide text-fg-3 uppercase">The server never sees</h3>
          <ul className="ledger mt-4 grid">
            {CANNOT_SEE.map((item) => (
              <li key={item} className="flex gap-3 py-2.5 text-fg">
                <X className="mt-1 size-3.5 shrink-0 text-bad" aria-hidden="true" />
                {item}
              </li>
            ))}
          </ul>
        </Reveal>
        <Reveal step={1} className="lg:col-span-6 lg:col-start-7">
          <h3 className="font-mono text-[0.75rem] tracking-wide text-fg-3 uppercase">What it does see</h3>
          <dl className="ledger mt-4 grid">
            {CAN_SEE.map(([term, detail]) => (
              <div key={term} className="grid gap-1 py-2.5 sm:grid-cols-[9rem_1fr] sm:gap-5">
                <dt className="text-fg">{term}</dt>
                <dd className="text-[0.9375rem] text-fg-2">{detail}</dd>
              </div>
            ))}
          </dl>
          <Link to="/privacy" className="ink-link mt-5 inline-flex items-center gap-1 text-[0.9375rem]">
            The whole privacy page <ArrowUpRight className="size-3.5" />
          </Link>
        </Reveal>
      </div>
    </section>
  );
}

function UnderTheHood() {
  return (
    <section aria-labelledby="engineering" className="page pt-[clamp(6rem,14vw,11rem)]">
      <SectionHead id="engineering" number="05" label="Under the hood" title="Built like it matters, because it holds what matters." accent="what matters.">
        Kanso is a large, careful piece of software made to feel like a small one. This is what's inside.
      </SectionHead>
      <Reveal step={1} className="mt-12">
        <Architecture />
      </Reveal>
      <SpecSheet className="mt-20" />
    </section>
  );
}

function Compare() {
  return (
    <section aria-labelledby="compare" className="page pt-[clamp(6rem,14vw,11rem)]">
      <SectionHead id="compare" number="06" label="Compare" title="How Kanso compares." accent="compares.">
        Plain facts, checked against each app's own pages. Every app here is good at something; this is where Kanso stands.
      </SectionHead>
      <Reveal step={1} className="mt-12">
        <CompareTable />
      </Reveal>
    </section>
  );
}

function Questions() {
  return (
    <section aria-labelledby="questions" className="page pt-[clamp(6rem,14vw,11rem)]">
      <div className="grid gap-x-16 gap-y-10 lg:grid-cols-12">
        <SectionHead id="questions" number="07" label="Questions" title="Asked, and answered plainly." accent="plainly." className="lg:col-span-4" />
        <Reveal step={1} className="lg:col-span-8">
          <Faq />
        </Reveal>
      </div>
    </section>
  );
}

function Closing({ children }: { children: React.ReactNode }) {
  return (
    <section aria-labelledby="get" className="relative mt-[clamp(6rem,14vw,11rem)] overflow-x-clip border-t border-line">
      <div aria-hidden="true" className="paper-grid pointer-events-none absolute inset-0" />
      <Reveal className="page relative flex flex-col items-center py-[clamp(5rem,12vw,9rem)] text-center">
        <Logo className="size-14 text-fg" />
        <h2 id="get" className="display mt-8 max-w-[14ch]">
          Start with a <span className="accent">blank page.</span>
        </h2>
        <p className="lede mt-5 max-w-[30rem]">Kanso works offline, updates itself, and costs nothing.</p>
        {children}
        <div className="mt-7 flex flex-wrap items-center justify-center gap-x-5 gap-y-3">
          <AppStoreBadge />
          <AndroidStore url={ANDROID_URL} />
        </div>
      </Reveal>
    </section>
  );
}
