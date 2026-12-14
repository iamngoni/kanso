/**
 * The sync path, working: what you type on "your computer" is sealed in this
 * tab, the middle column shows what the server would store, and "your phone"
 * opens it again with the same key. Sealing is real (lib/seal: AES-256-GCM
 * with Web Crypto, under a key made in the tab and never sent anywhere); the
 * app's sync uses XChaCha20-Poly1305, and the page says so.
 */
import { KeyRound, RefreshCw } from "lucide-react";
import { useEffect, useRef, useState } from "react";
import { cn } from "../../lib/cn";
import { type DemoKey, NONCE_BYTES, newDemoKey, openDemo, sealDemo, toBase64, toHex } from "../../lib/seal";

export const DEMO_TEXT = "Dentist on Thursday at 4.\nAsk about the night guard. Call Mum after.";

export interface RoundTrip {
  readonly ciphertext: string;
  readonly nonce: string;
  readonly bytes: number;
  readonly opened: string;
  readonly fingerprint: string;
}

/** Seals `text` and opens it again, on every change; `rekey` makes a new key. */
export function useRoundTrip(text: string): { trip: RoundTrip | null; rekey: () => void } {
  const [trip, setTrip] = useState<RoundTrip | null>(null);
  const key = useRef<DemoKey | null>(null);
  const [generation, setGeneration] = useState(0);

  useEffect(() => {
    let live = true;
    (async () => {
      if (key.current === null) key.current = await newDemoKey();
      const k = key.current;
      const sealed = await sealDemo(k, text);
      const opened = await openDemo(k, sealed);
      if (!live) return;
      setTrip({
        ciphertext: toBase64(sealed),
        nonce: toHex(sealed.subarray(0, NONCE_BYTES)),
        bytes: sealed.length,
        opened,
        fingerprint: k.fingerprint,
      });
    })().catch(() => undefined);
    return () => {
      live = false;
    };
  }, [text, generation]);

  const rekey = () => {
    key.current = null;
    setGeneration((g) => g + 1);
  };
  return { trip, rekey };
}

function Column({ label, place, children, className }: { label: string; place: string; children: React.ReactNode; className?: string }) {
  return (
    <div className={cn("flex min-w-0 flex-col rounded-[14px] bg-elevated ring-1 ring-line", className)}>
      <div className="flex items-center justify-between gap-3 border-b border-line px-4 py-2.5">
        <span className="text-[0.875rem] font-medium text-fg">{label}</span>
        <span className="mono-note">{place}</span>
      </div>
      <div className="flex-1 p-4">{children}</div>
    </div>
  );
}

function Link({ label }: { label: string }) {
  return (
    <div aria-hidden="true" className="flex items-center justify-center gap-2 py-2 lg:flex-col lg:py-0">
      <svg viewBox="0 0 60 8" className="hidden h-2 w-14 text-dot lg:block">
        <line x1="0" y1="4" x2="60" y2="4" stroke="currentColor" strokeWidth="1.5" className="dash-flow" />
      </svg>
      <svg viewBox="0 0 8 40" className="h-8 w-2 text-dot lg:hidden">
        <line x1="4" y1="0" x2="4" y2="40" stroke="currentColor" strokeWidth="1.5" className="dash-flow" />
      </svg>
      <span className="mono-note whitespace-nowrap">{label}</span>
    </div>
  );
}

export function SealDemo({ className }: { className?: string }) {
  const [text, setText] = useState(DEMO_TEXT);
  const { trip, rekey } = useRoundTrip(text);
  const nonceChars = Math.ceil((NONCE_BYTES * 4) / 3);

  return (
    <figure className={cn("m-0", className)}>
      <div className="grid gap-0 lg:grid-cols-[minmax(0,1fr)_auto_minmax(0,1.15fr)_auto_minmax(0,1fr)] lg:gap-3">
        <Column label="Your computer" place="plaintext">
          <label htmlFor="seal-input" className="sr-only">
            A note to seal
          </label>
          <textarea
            id="seal-input"
            value={text}
            onChange={(e) => setText(e.target.value)}
            rows={5}
            spellCheck={false}
            className="block min-h-[8.5rem] w-full resize-none bg-transparent font-mono text-[0.875rem] leading-relaxed text-fg outline-none"
          />
          <p className="mono-note mt-2">Type here. Nothing leaves this tab.</p>
        </Column>

        <Link label="sealed here" />

        <Column label="Kanso's server" place={trip ? `${trip.bytes} bytes` : "sealing…"} className="bg-sidebar">
          <p data-testid="ciphertext" aria-live="polite" className="font-mono text-[0.8125rem] leading-relaxed break-all text-fg-3">
            {trip ? (
              <>
                <span className="text-dot" title="A new random nonce every time">
                  {trip.ciphertext.slice(0, nonceChars)}
                </span>
                {trip.ciphertext.slice(nonceChars)}
              </>
            ) : (
              "…"
            )}
          </p>
          <p className="mono-note mt-3 flex items-center gap-1.5">
            <span className="inline-block size-2 rounded-full bg-dot" /> nonce {trip ? trip.nonce.slice(0, 12) : ""}… new on every save
          </p>
        </Column>

        <Link label="opened there" />

        <Column label="Your phone" place="plaintext">
          <p data-testid="opened" className="font-mono text-[0.875rem] leading-relaxed whitespace-pre-wrap text-fg">
            {trip ? trip.opened : "…"}
            <span className="caret-blink ml-px inline-block h-[1.05em] w-px translate-y-[0.15em] bg-fg" />
          </p>
        </Column>
      </div>

      <figcaption className="mt-5 flex flex-wrap items-center justify-between gap-x-6 gap-y-3">
        <p className="max-w-[44rem] text-[0.875rem] text-fg-3">
          <span className="font-mono text-[0.75rem] text-fg-2">Fig. 3</span>&ensp;Sealed in your browser with AES-256-GCM, under a key made in this tab and
          never sent anywhere. Kanso's sync seals with XChaCha20-Poly1305; the idea is the same.
        </p>
        <span className="flex items-center gap-3">
          <span className="mono-note flex items-center gap-1.5">
            <KeyRound className="size-3.5" aria-hidden="true" /> key {trip?.fingerprint ?? "…"}
          </span>
          <button
            type="button"
            onClick={rekey}
            className="inline-flex cursor-pointer items-center gap-1.5 rounded-full px-3 py-1.5 text-[0.8125rem] text-fg-2 ring-1 ring-line transition-colors hover:text-fg hover:ring-fg-3"
          >
            <RefreshCw className="size-3.5" aria-hidden="true" /> New key
          </button>
        </span>
      </figcaption>
    </figure>
  );
}
