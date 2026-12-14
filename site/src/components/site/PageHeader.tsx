/**
 * The top of every page but the home page: a numbered label, the title with
 * one word in the serif italic, and a lede. The label's number is the page's
 * place in the footer, so the site reads like a bound set of plates.
 */
import type { ReactNode } from "react";
import { cn } from "../../lib/cn";
import { Accented } from "./Accented";

export interface PageHeaderProps {
  number: string;
  label: string;
  title: string;
  accent?: string;
  children?: ReactNode;
  className?: string;
}

export function PageHeader({ number, label, title, accent = "", children, className }: PageHeaderProps) {
  return (
    <header className={cn("relative", className)}>
      <div aria-hidden="true" className="paper-grid pointer-events-none absolute -inset-x-[20vw] -top-24 -bottom-10 -z-10" />
      <p className="eyebrow fade-up">
        <b>{number}</b> {label}
      </p>
      <h1 className="title fade-up mt-5 max-w-[22ch] [--step:1]">
        <Accented text={title} accent={accent} />
      </h1>
      {children && <div className="lede fade-up mt-6 max-w-[42rem] [--step:2]">{children}</div>}
    </header>
  );
}
