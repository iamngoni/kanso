/**
 * What Kanso is made of, for the home page's "Under the hood" ledger. Each
 * line says where it's written down (README.md, docs/ACCOUNTS.md,
 * docs/LOCAL-API.md, docs/PLUGINS.md and the crates) and must change when
 * they do. Counts are rounded down and dated, because they only grow.
 */

export interface Spec {
  /** A short name for the part, in the mono face. */
  readonly part: string;
  /** What it is, in a sentence. */
  readonly detail: string;
  /** The precise terms, set smaller: primitives, parameters, crates. */
  readonly terms: readonly string[];
}

export const SPECS: readonly Spec[] = [
  {
    part: "Interface",
    detail: "Written in Rust and drawn by your graphics card. No Electron, no web view.",
    terms: ["GPUI", "Metal on macOS", "Vulkan on Linux", "tree-sitter highlighting"],
  },
  {
    part: "Library",
    detail: "A SQLite library on your computer, encrypted on the disk, with its backups. Its key stays in your system's keychain.",
    terms: ["SQLCipher", "FTS5 trigram search", "256-bit key", "saved as 24 words"],
  },
  {
    part: "Sync",
    detail: "Every note, file and device name is sealed on the device before it's sent. The server stores what it can't read.",
    terms: ["XChaCha20-Poly1305", "Argon2id, 1 GiB, 3 passes", "HKDF-SHA256", "keyed-hash IDs"],
  },
  {
    part: "New devices",
    detail: "A device you already have approves the new one. Both show the same six-digit code, and the server never sees it.",
    terms: ["X25519 exchange", "128-bit recovery key", "rotates on use"],
  },
  {
    part: "Shared notes",
    detail: "Edits merge as you type, with live cursors and comments. A new note key is made each time someone joins or leaves.",
    terms: ["Yrs CRDT", "Ed25519 signatures", "X25519 key wrapping"],
  },
  {
    part: "Locked notes",
    detail: "Sealed with their own password, pictures and files too. Hidden from search, the API and AI until you open them.",
    terms: ["XChaCha20-Poly1305", "Argon2id, 256 MiB", "Touch ID", "Windows Hello"],
  },
  {
    part: "Published pages",
    detail: "A page you publish is sealed, and the key lives in the link's #fragment, which browsers never send to a server.",
    terms: ["AES-256-GCM", "key in URL fragment"],
  },
  {
    part: "PDFs",
    detail: "PDFium runs in its own process, fenced in by the system, built without a JavaScript engine.",
    terms: ["Seatbelt", "Landlock + seccomp", "AppContainer", "no V8, checked in CI"],
  },
  {
    part: "Plugins",
    detail: "JavaScript, each in its own process, with no files, no network and no eval. Signed by their authors.",
    terms: ["QuickJS", "64 MB each", "signed directory"],
  },
  {
    part: "Voice",
    detail: "Dictation runs on your device, in 25 languages. Nothing you say is sent anywhere.",
    terms: ["Parakeet TDT 0.6B v3", "ONNX Runtime", "Opus recordings"],
  },
  {
    part: "Agents",
    detail: "A local API and an MCP server, on your machine only, with a key per agent that says what it may do.",
    terms: ["REST", "MCP", "ACP", "notebook-scoped keys"],
  },
  {
    part: "Phones",
    detail: "Kanso Pocket runs the same Rust core: the same library, sync, encryption and rendering.",
    terms: ["Flutter", "flutter_rust_bridge"],
  },
  {
    part: "Server",
    detail: "A small Cloudflare Worker that passes sealed notes between your devices. Its code is in the same repository.",
    terms: ["Workers", "D1", "R2", "Durable Objects"],
  },
  {
    part: "Updates",
    detail: "Kanso updates itself from a signed feed, and checks every download before it opens it.",
    terms: ["Ed25519-signed feed", "SHA-256 checked"],
  },
];

/** The size of the work, rounded down, as of `AS_OF`. */
export const AS_OF = "December 2026";

export const LEDGER: readonly { readonly value: string; readonly label: string }[] = [
  { value: "700,000+", label: "lines of Rust" },
  { value: "23", label: "crates" },
  { value: "7,000+", label: "tests" },
  { value: "900", label: "property-test suites" },
  { value: "3", label: "systems tested on every change" },
];
