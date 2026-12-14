/**
 * How Kanso is put together, as a plate: the two apps on top, the one Rust
 * core they share, and what it talks to below (the sync server, which only
 * ever sees ciphertext, and agents through the local API). Drawn with HTML
 * so it reflows on a phone instead of shrinking past reading; the crates
 * named are the real ones in crates/.
 */
import { cn } from "../../lib/cn";
import { REPOSITORY_URL } from "../../lib/release";

const CORE: readonly (readonly [string, string])[] = [
  ["kanso-store", "SQLCipher library, full-text search"],
  ["kanso-sync", "sealing, accounts, device approval"],
  ["kanso-collab", "Yrs CRDT for shared notes"],
  ["kanso-render", "Markdown, Mermaid, math, drawings"],
  ["kanso-engine", "tasks, dates, meaning search"],
  ["kanso-pdf", "PDFium in a sandboxed worker"],
  ["kanso-voice", "on-device dictation"],
  ["kanso-import", "Obsidian, Notion, Bear and more"],
];

function Box({ title, tag, children, className }: { title: string; tag: string; children: React.ReactNode; className?: string }) {
  return (
    <div className={cn("relative rounded-[12px] bg-elevated p-4 ring-1 ring-line sm:p-5", className)}>
      <div className="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
        <p className="font-medium text-fg">{title}</p>
        <p className="mono-note">{tag}</p>
      </div>
      <div className="mt-2 text-[0.875rem] text-fg-2">{children}</div>
    </div>
  );
}

function Wire({ label, className }: { label?: string; className?: string }) {
  return (
    <div aria-hidden="true" className={cn("relative flex h-10 items-center justify-center", className)}>
      <span className="absolute inset-y-0 left-1/2 w-px -translate-x-1/2 bg-[repeating-linear-gradient(to_bottom,var(--fg-3)_0_4px,transparent_4px_8px)] opacity-70" />
      {label && <span className="mono-note relative bg-app px-2">{label}</span>}
    </div>
  );
}

export function Architecture({ className }: { className?: string }) {
  return (
    <figure className={cn("crop m-0", className)} aria-label="How Kanso is built">
      <div className="grid gap-3 sm:grid-cols-2">
        <Box title="Kanso" tag="macOS · Windows · Linux">
          GPUI interface in Rust, drawn on the GPU: Metal on macOS, Vulkan on Linux.
        </Box>
        <Box title="Kanso Pocket" tag="iPhone · iPad · Android">
          Flutter interface over the same core, through flutter_rust_bridge.
        </Box>
      </div>
      <div className="grid sm:grid-cols-2">
        <Wire />
        <Wire className="hidden sm:flex" />
      </div>
      <div className="rounded-[14px] bg-sidebar p-4 ring-1 ring-line sm:p-6">
        <div className="flex flex-wrap items-baseline justify-between gap-2">
          <p className="font-medium text-fg">One Rust core</p>
          <p className="mono-note">shared by every app</p>
        </div>
        <ul className="mt-4 grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
          {CORE.map(([crate, what]) => (
            <li key={crate} className="rounded-[9px] bg-elevated px-3 py-2.5 ring-1 ring-line">
              <p className="font-mono text-[0.8125rem] text-fg">{crate}</p>
              <p className="mt-0.5 text-[0.8125rem] leading-snug text-fg-3">{what}</p>
            </li>
          ))}
        </ul>
      </div>
      <div className="grid sm:grid-cols-[1.3fr_1fr] sm:gap-3">
        <Wire label="ciphertext only" />
        <Wire label="your key, your rules" className="hidden sm:flex" />
      </div>
      <div className="grid gap-3 sm:grid-cols-[1.3fr_1fr]">
        <Box title="Sync server" tag="Cloudflare Worker">
          D1, R2 and Durable Objects pass sealed notes between your devices, and live edits between people. It holds nothing it can read.
        </Box>
        <Box title="Local API and MCP" tag="127.0.0.1 only">
          Claude Code, Cursor, Codex, Zed and your own scripts, each with a key that says what it may read or change.
        </Box>
      </div>
      <figcaption className="mt-5 text-[0.875rem] text-fg-3">
        <span className="font-mono text-[0.75rem] text-fg-2">Fig. 4</span>&ensp;How Kanso is built. Every name above is a crate or service in{" "}
        <a href={REPOSITORY_URL} className="ink-link text-fg-2">
          the repository
        </a>
        .
      </figcaption>
    </figure>
  );
}
