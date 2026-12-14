/**
 * The home page's questions and answers, in plain words. Each answer
 * summarises README.md, docs/ACCOUNTS.md or the price page, and links to
 * where the longer answer is (`more`).
 */

export interface Question {
  readonly id: string;
  readonly question: string;
  readonly answer: string;
  /** A page or anchor on this site with the longer answer. */
  readonly more?: { readonly label: string; readonly to: string; readonly hash?: string };
}

export const QUESTIONS: readonly Question[] = [
  {
    id: "free",
    question: "Is Kanso really free?",
    answer:
      "Yes. Kanso is free software under the AGPL-3.0, on the computer and on the phone. Sync is included, with stated limits: 100 MiB of notes and 1 GiB of files per account. There's no trial and no paid tier.",
    more: { label: "What Kanso costs", to: "/price" },
  },
  {
    id: "where",
    question: "Where are my notes kept?",
    answer:
      "On your computer, in a library Kanso encrypts on the disk with a key your system keeps for you. Kanso works without an account or a connection. If you sync, each note is sealed on your device before it leaves.",
  },
  {
    id: "read",
    question: "Can anyone at Kanso read my notes?",
    answer:
      "No. The sync server holds ciphertext, sizes and times: never titles, text, notebook or tag names, links or file names, and never the key they're sealed with. The privacy page lists exactly what it can and can't see.",
    more: { label: "Privacy", to: "/privacy" },
  },
  {
    id: "forgot",
    question: "What if I forget my password?",
    answer:
      "Kanso can't reset it, because it never had it. When you make an account it gives you a recovery key: keep it in a password manager, and use it to set a new password. A device you're already signed in on also keeps working.",
    more: { label: "Syncing, and adding a device", to: "/help", hash: "sync" },
  },
  {
    id: "import",
    question: "Can I bring my notes with me?",
    answer:
      "Yes. Kanso imports from Obsidian, Notion, Bear, Apple Notes, Evernote, Logseq, Joplin, Standard Notes, Simplenote, UpNote, Google Keep, Roam, Apple Journal and plain Markdown folders, with their notebooks, tags, links and files.",
  },
  {
    id: "ai",
    question: "Does Kanso use AI?",
    answer:
      "Only if you turn it on; it's off by default. You choose the provider, including models that run on your own machine through Ollama or LM Studio. Answers name the notes they used, and locked notes are never sent.",
  },
  {
    id: "agents",
    question: "Can my agents use my notes?",
    answer:
      "Yes, on your terms. Kanso runs a local API and an MCP server on your computer only. Each agent gets its own key, limited to reading, suggesting, or writing, and to the notebooks you pick. Claude Code, Cursor, Codex, Zed and others connect in a step.",
    more: { label: "Connecting an agent or a script", to: "/help", hash: "api-keys" },
  },
  {
    id: "stop",
    question: "What happens if Kanso stops?",
    answer:
      "Your notes stay on your devices and Kanso keeps working offline. The app and the sync server are both open source, so the code doesn't stop with us, and the app can point at a server you run yourself.",
  },
];
