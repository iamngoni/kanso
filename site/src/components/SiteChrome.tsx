/**
 * The header and footer every page shares. The header: the mark and name,
 * the home page's chapters and the other pages, and Download as the one
 * filled button; a hairline appears under it once the page scrolls. On a
 * phone the links fold into a menu that opens below the bar. The footer is
 * the site's index, with the version of the plate set it closes.
 */
import { Link } from "@tanstack/react-router";
import { Menu, X } from "lucide-react";
import { useEffect, useState } from "react";
import { cn } from "../lib/cn";
import { REPOSITORY_URL } from "../lib/release";
import { ANDROID_URL, APP_STORE_URL } from "../lib/stores";
import { Logo } from "./Logo";

export function Wordmark({ className }: { className?: string }) {
  return (
    <Link to="/" className={cn("inline-flex items-center gap-2 text-fg", className)} aria-label="Kanso, home">
      <Logo className="size-[22px]" />
      <span className="text-[1.0625rem] font-semibold tracking-[-0.01em]">Kanso</span>
    </Link>
  );
}

/** The home page's sections the header links to. */
export const SECTIONS: readonly { hash: string; label: string }[] = [
  { hash: "features", label: "Features" },
  { hash: "security", label: "Security" },
  { hash: "pocket", label: "Phone" },
  { hash: "compare", label: "Compare" },
];

export function SiteHeader() {
  const [scrolled, setScrolled] = useState(false);
  const [open, setOpen] = useState(false);

  useEffect(() => {
    const update = () => setScrolled(window.scrollY > 8);
    update();
    window.addEventListener("scroll", update, { passive: true });
    return () => window.removeEventListener("scroll", update);
  }, []);

  useEffect(() => {
    if (!open) return;
    const close = (event: KeyboardEvent) => {
      if (event.key === "Escape") setOpen(false);
    };
    window.addEventListener("keydown", close);
    return () => window.removeEventListener("keydown", close);
  }, [open]);

  const link = "rounded-md px-2.5 py-1.5 text-fg-2 transition-colors hover:text-fg";
  const done = () => setOpen(false);
  return (
    <header
      data-scrolled={scrolled}
      className={cn(
        "sticky top-0 z-40 border-b bg-app/85 backdrop-blur-md transition-colors duration-300",
        scrolled || open ? "border-line" : "border-transparent",
      )}
    >
      <div className="page flex h-14 items-center justify-between gap-4">
        <Wordmark />
        <nav aria-label="Main" className="flex items-center gap-0.5 text-[0.9375rem]">
          <span className="hidden items-center gap-0.5 lg:flex">
            {SECTIONS.map((s) => (
              <Link key={s.hash} to="/" hash={s.hash} className={link}>
                {s.label}
              </Link>
            ))}
            <span aria-hidden="true" className="mx-2 h-4 w-px bg-line" />
          </span>
          <Link to="/help" className={cn(link, "hidden sm:inline-block")}>
            Help
          </Link>
          <Link to="/price" className={cn(link, "hidden sm:inline-block")}>
            Price
          </Link>
          <Link to="/privacy" className={cn(link, "hidden sm:inline-block")}>
            Privacy
          </Link>
          <a href={REPOSITORY_URL} className={cn(link, "hidden sm:inline-block")}>
            GitHub
          </a>
          <Link
            to="/download"
            className="ml-2 inline-flex h-8 items-center rounded-full bg-fg px-3.5 text-[0.875rem] font-medium text-app transition-colors hover:bg-fg/85"
          >
            Download
          </Link>
          <button
            type="button"
            aria-expanded={open}
            aria-controls="site-menu"
            aria-label={open ? "Close menu" : "Open menu"}
            onClick={() => setOpen((o) => !o)}
            className="-mr-1.5 ml-1 grid size-9 cursor-pointer place-items-center rounded-md text-fg-2 hover:text-fg lg:hidden"
          >
            {open ? <X className="size-5" /> : <Menu className="size-5" />}
          </button>
        </nav>
      </div>
      {open && (
        <nav id="site-menu" aria-label="Menu" className="pop page grid gap-1 pt-2 pb-6 text-[1.0625rem] lg:hidden">
          {SECTIONS.map((s) => (
            <Link key={s.hash} to="/" hash={s.hash} onClick={done} className="border-b border-line py-3 text-fg">
              {s.label}
            </Link>
          ))}
          {(
            [
              ["/help", "Help"],
              ["/price", "Price"],
              ["/privacy", "Privacy"],
              ["/releases", "Release notes"],
            ] as const
          ).map(([to, label]) => (
            <Link key={to} to={to} onClick={done} className="border-b border-line py-3 text-fg-2 sm:hidden">
              {label}
            </Link>
          ))}
          <a href={REPOSITORY_URL} className="py-3 text-fg-2 sm:hidden">
            GitHub
          </a>
        </nav>
      )}
    </header>
  );
}

export function SiteFooter() {
  const col = "grid content-start gap-2.5";
  const head = "font-mono text-[0.75rem] tracking-wide text-fg-3 uppercase";
  return (
    <footer className="border-t border-line">
      <div className="page grid gap-12 py-14 text-[0.9375rem] md:grid-cols-12">
        <div className="md:col-span-5">
          <Logo className="size-8 text-fg" />
          <p className="mt-5 max-w-[22rem] text-fg-2">
            A quiet place for everything you write down. Made in the open, and free software under the AGPL-3.0.
          </p>
        </div>
        <nav aria-label="Footer" className="grid grid-cols-2 gap-10 sm:grid-cols-3 md:col-span-7">
          <div className={col}>
            <p className={head}>Kanso</p>
            <Link to="/download" className="ink-link text-fg-2 hover:text-fg">
              Download
            </Link>
            <Link to="/price" className="ink-link text-fg-2 hover:text-fg">
              Price
            </Link>
            <Link to="/releases" className="ink-link text-fg-2 hover:text-fg">
              Release notes
            </Link>
          </div>
          <div className={col}>
            <p className={head}>Help</p>
            <Link to="/help" className="ink-link text-fg-2 hover:text-fg">
              Help
            </Link>
            <Link to="/privacy" className="ink-link text-fg-2 hover:text-fg">
              Privacy
            </Link>
            <a href={`${REPOSITORY_URL}/issues`} className="ink-link text-fg-2 hover:text-fg">
              Report a problem
            </a>
          </div>
          <div className={col}>
            <p className={head}>Elsewhere</p>
            <a href={REPOSITORY_URL} className="ink-link text-fg-2 hover:text-fg">
              Source code
            </a>
            <a href={APP_STORE_URL} className="ink-link text-fg-2 hover:text-fg">
              App Store
            </a>
            {ANDROID_URL && (
              <a href={ANDROID_URL} className="ink-link text-fg-2 hover:text-fg">
                Google Play
              </a>
            )}
          </div>
        </nav>
      </div>
      <div className="page flex flex-wrap items-center justify-between gap-3 border-t border-line py-5">
        <p className="mono-note">Kanso is free software under the AGPL-3.0.</p>
        <p className="mono-note">No cookies, no analytics, no trackers on this site.</p>
      </div>
    </footer>
  );
}
