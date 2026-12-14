/**
 * What Kanso's sync server can and can't see, from docs/ACCOUNTS.md ("What
 * the server can and can't see"). The privacy page and the home page's
 * security section both draw from here, and both change when it does.
 */

export const CAN_SEE = [
  ["Your account", "Your username, when the account was made, and whether it's active."],
  ["Sizes and times", "How many notes, notebooks, tags and files you have, roughly how big each is, and when each was written."],
  ["Your devices", "How many devices are signed in and when each was last seen, to the hour. Not their names: those are encrypted."],
  ["The network", "Your IP address, as any server does while handling a request. It is kept only as a keyed hash in rate-limit records, for at most two days."],
] as const;

export const CANNOT_SEE = [
  "Note titles or text",
  "Notebook and tag names",
  "Which notes are in which notebook or carry which tag",
  "Links between notes",
  "File names or contents",
  "Your password, your recovery key or the key your notes are encrypted with",
] as const;
