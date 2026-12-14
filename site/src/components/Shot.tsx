/**
 * A real screenshot of the app, rendered by the app's own snapshot harness,
 * shown in the reader's colour scheme: the light shot by default and the dark
 * one under `prefers-color-scheme: dark`. Captions are short and sit under the picture.
 */
import { cn } from "../lib/cn";

/** A screenshot in public/shots, by name without the theme prefix or extension. */
export interface ShotSource {
  /** e.g. "split" for light-split.webp and dark-split.webp. */
  readonly name: string;
  /** False when only the light shot exists. */
  readonly dark?: boolean;
  /** False when only the dark shot exists. */
  readonly light?: boolean;
  readonly alt: string;
  /** Pixel size of the files, so the browser reserves the space. */
  readonly width: number;
  readonly height: number;
  /** A tall shot shown in a window's proportions (16:10), from its top. */
  readonly crop?: boolean;
}

export interface ShotProps {
  shot: ShotSource;
  figure?: string;
  caption?: string;
  className?: string;
  /** Classes for the picture itself (its frame). */
  imageClassName?: string;
  /** Load as soon as possible (the hero), instead of when scrolled near. */
  eager?: boolean;
}

/** The files a shot is drawn from: the default and, when there is one, the dark-scheme source. */
export function shotFiles(shot: ShotSource): { src: string; dark: string | null } {
  if (shot.light === false) return { src: `/shots/dark-${shot.name}.webp`, dark: null };
  return {
    src: `/shots/light-${shot.name}.webp`,
    dark: shot.dark === false ? null : `/shots/dark-${shot.name}.webp`,
  };
}

export function Shot({ shot, figure, caption, className, imageClassName, eager = false }: ShotProps) {
  const files = shotFiles(shot);
  return (
    <figure className={cn("m-0", className)}>
      <picture>
        {files.dark && <source media="(prefers-color-scheme: dark)" srcSet={files.dark} />}
        <img
          src={files.src}
          alt={shot.alt}
          width={shot.width}
          height={shot.height}
          loading={eager ? "eager" : "lazy"}
          decoding="async"
          {...(eager ? { fetchPriority: "high" as const } : {})}
          className={cn(
            "block h-auto w-full rounded-[10px] bg-sidebar ring-1 ring-line",
            shot.crop && "aspect-[16/10] object-cover object-top",
            imageClassName,
          )}
        />
      </picture>
      {caption && (
        <figcaption className="mt-3 flex gap-2.5 text-[0.875rem] leading-snug text-fg-3">
          {figure && <span className="shrink-0 font-mono text-[0.75rem] leading-[1.6] text-fg-2 tabular-nums">{figure}</span>}
          <span>{caption}</span>
        </figcaption>
      )}
    </figure>
  );
}
