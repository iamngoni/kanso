/**
 * Splits a heading around the words set in the serif italic, so a heading's
 * text stays one string in the data and the accent is chosen by its words.
 */

/** `[before, accent, after]`; the accent is "" when it isn't in the text. */
export function splitAccent(text: string, accent: string): readonly [string, string, string] {
  const at = accent === "" ? -1 : text.lastIndexOf(accent);
  if (at < 0) return [text, "", ""];
  return [text.slice(0, at), accent, text.slice(at + accent.length)];
}
