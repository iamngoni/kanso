/**
 * Kanso Pocket on a phone: the app's own golden-test render of a screen
 * (the goldens under mobile/test, copied to public/phones), light or dark
 * with the reader's colour scheme, behind a device frame from public/frames.
 *
 * Android uses Google's Pixel 9 Pro frame from Android Studio's device art
 * (Apache-2.0); its screen is a touch taller than the 393 × 852 render, so
 * Android screens are padded at the foot in the app's own colour
 * (`<screen>_android_*.webp`). The iPhone is Apple's iPhone 17 bezel, from
 * Apple Design Resources (developer.apple.com/design/resources). The
 * status bar is drawn here; the renders leave its space empty, as the device
 * would fill it.
 */
import { cn } from "../../lib/cn";

export interface PhoneProps {
  /** A screen in public/phones, without the `_light` / `_dark` suffix. */
  screen: string;
  alt: string;
  kind?: "ios" | "android";
  className?: string;
  eager?: boolean;
}

/** Where the screen sits in each frame, in the frame's own pixels. */
export const FRAMES = {
  ios: { src: "/frames/iphone-17.webp", width: 1350, height: 2760, x: 72, y: 69, screenWidth: 1206, screenHeight: 2622, radius: 165 },
  android: { src: "/frames/pixel-9-pro.webp", width: 1408, height: 2974, x: 60, y: 61, screenWidth: 1280, screenHeight: 2856, radius: 109 },
} as const;

const pct = (part: number, whole: number) => `${((part / whole) * 100).toFixed(4)}%`;

export function screenFile(screen: string, kind: "ios" | "android", scheme: "light" | "dark"): string {
  return `/phones/${screen}${kind === "android" ? "_android" : ""}_${scheme}.webp`;
}

export function Phone({ screen, alt, kind = "ios", className, eager = false }: PhoneProps) {
  const f = FRAMES[kind];
  return (
    <figure
      className={cn("relative m-0 w-full drop-shadow-[0_30px_40px_rgb(38_36_31/0.28)]", className)}
      style={{ aspectRatio: `${f.width} / ${f.height}` }}
      data-kind={kind}
    >
      <div
        className="absolute overflow-hidden bg-editor [container-type:inline-size]"
        style={{
          left: pct(f.x, f.width),
          top: pct(f.y, f.height),
          width: pct(f.screenWidth, f.width),
          height: pct(f.screenHeight, f.height),
          borderRadius: `${pct(f.radius, f.screenWidth)} / ${pct(f.radius, f.screenHeight)}`,
        }}
      >
        <picture>
          <source media="(prefers-color-scheme: dark)" srcSet={screenFile(screen, kind, "dark")} />
          <img
            src={screenFile(screen, kind, "light")}
            alt={alt}
            width={393}
            height={kind === "android" ? 876 : 852}
            loading={eager ? "eager" : "lazy"}
            decoding="async"
            className="block h-full w-full object-cover object-top"
          />
        </picture>
        {kind === "ios" ? <IosStatusBar /> : <AndroidStatusBar />}
        <span aria-hidden="true" className={cn("absolute left-1/2 -translate-x-1/2 rounded-full bg-fg", kind === "ios" ? "bottom-[0.9%] h-[1.3cqw] w-[35%]" : "bottom-[1.1%] h-[1cqw] w-[27%] opacity-60")} />
      </div>
      <img src={f.src} alt="" aria-hidden="true" width={f.width} height={f.height} className="pointer-events-none absolute inset-0 h-full w-full select-none" />
    </figure>
  );
}

function Signal({ className }: { className?: string }) {
  return (
    <span className={cn("flex items-end gap-[0.4cqw]", className)}>
      {[0.45, 0.65, 0.85, 1].map((h) => (
        <span key={h} className="w-[0.75cqw] rounded-[0.2cqw] bg-current" style={{ height: `${h * 2.6}cqw` }} />
      ))}
    </span>
  );
}

function IosStatusBar() {
  return (
    <div aria-hidden="true" className="absolute inset-x-0 top-0 flex h-[6.3%] items-center justify-between pr-[8%] pl-[10.5%] pt-[1%] font-ui text-[4.1cqw] font-semibold text-fg">
      <span>9:41</span>
      <span className="flex items-center gap-[1.4cqw]">
        <Signal />
        <span className="relative h-[3cqw] w-[6.2cqw] rounded-[0.9cqw] border-[0.3cqw] border-current/45 p-[0.35cqw]">
          <span className="block h-full w-[80%] rounded-[0.4cqw] bg-current" />
        </span>
      </span>
    </div>
  );
}

function AndroidStatusBar() {
  return (
    <div aria-hidden="true" className="absolute inset-x-0 top-0 flex h-[5%] items-center justify-between px-[7%] pt-[0.6%] font-ui text-[3.5cqw] font-medium text-fg">
      <span>9:41</span>
      <span className="flex items-center gap-[1.4cqw]">
        <Signal />
        <span className="h-[3.4cqw] w-[1.9cqw] rounded-[0.4cqw] bg-current" />
      </span>
    </div>
  );
}
