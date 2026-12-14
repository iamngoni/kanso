/** A heading's text with its accent words in the serif italic (lib/accent). */
import { splitAccent } from "../../lib/accent";

export function Accented({ text, accent }: { text: string; accent: string }) {
  const [before, words, after] = splitAccent(text, accent);
  return (
    <>
      {before}
      {words && <span className="accent">{words}</span>}
      {after}
    </>
  );
}
