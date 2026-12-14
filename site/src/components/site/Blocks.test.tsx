/**
 * Tests for the home page's static blocks: Architecture names the crates
 * and links the repository; CompareTable has a column per app, a dash for
 * an undocumented cell and the sources; Faq lists every question as a
 * disclosure with its longer-answer link; SpecSheet lists every part and
 * the dated ledger; PageHeader and Accented set the accent in the serif.
 */
import "../../test/router";
import { render, screen, within } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { APPS, ROWS, SOURCES } from "../../lib/compare";
import { QUESTIONS } from "../../lib/faq";
import { REPOSITORY_URL } from "../../lib/release";
import { AS_OF, LEDGER, SPECS } from "../../lib/specs";
import { Accented } from "./Accented";
import { Architecture } from "./Architecture";
import { CompareTable } from "./CompareTable";
import { Faq } from "./Faq";
import { PageHeader } from "./PageHeader";
import { SpecSheet } from "./SpecSheet";

describe("Architecture", () => {
  it("names the core's crates and links the repository", () => {
    render(<Architecture />);
    for (const crate of ["kanso-store", "kanso-sync", "kanso-collab", "kanso-pdf"]) expect(screen.getByText(crate)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "the repository" })).toHaveAttribute("href", REPOSITORY_URL);
    expect(screen.getByText("ciphertext only")).toBeInTheDocument();
  });
});

describe("CompareTable", () => {
  it("has a column per app and a row per comparison", () => {
    render(<CompareTable />);
    const table = screen.getByRole("table");
    for (const app of APPS) expect(within(table).getByRole("columnheader", { name: app })).toBeInTheDocument();
    for (const row of ROWS) expect(within(table).getByRole("rowheader", { name: row.label })).toBeInTheDocument();
    expect(within(table).getAllByLabelText("Not documented").length).toBe(ROWS.flatMap((r) => APPS.map((a) => r.cells[a])).filter((c) => c === null).length);
    expect(screen.getAllByRole("link")).toHaveLength(SOURCES.length);
    expect(screen.getByRole("link", { name: "Obsidian 2" })).toHaveAttribute("href", SOURCES[1]?.url);
  });
});

describe("Faq", () => {
  it("lists every question as a disclosure, with links to longer answers", () => {
    const { container } = render(<Faq />);
    expect(container.querySelectorAll("details")).toHaveLength(QUESTIONS.length);
    for (const q of QUESTIONS) expect(screen.getByText(q.question)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "What Kanso costs" })).toHaveAttribute("href", "/price");
    expect(screen.getByRole("link", { name: "Syncing, and adding a device" })).toHaveAttribute("href", "/help#sync");
  });
});

describe("SpecSheet", () => {
  it("lists every part with its terms, and the dated ledger", () => {
    render(<SpecSheet />);
    for (const spec of SPECS) expect(screen.getByText(spec.detail)).toBeInTheDocument();
    expect(screen.getAllByText("XChaCha20-Poly1305").length).toBeGreaterThan(0);
    for (const item of LEDGER) expect(screen.getByText(item.label)).toBeInTheDocument();
    expect(screen.getByText(new RegExp(AS_OF))).toBeInTheDocument();
  });
});

describe("PageHeader and Accented", () => {
  it("titles the page with its accent and lede", () => {
    const { container } = render(
      <PageHeader number="§" label="Price" title="What Kanso costs" accent="costs" className="x">
        Nothing.
      </PageHeader>,
    );
    expect(screen.getByRole("heading", { level: 1, name: "What Kanso costs" })).toBeInTheDocument();
    expect(container.querySelector(".accent")).toHaveTextContent("costs");
    expect(screen.getByText("Nothing.")).toBeInTheDocument();
    expect(container.querySelector("header")).toHaveClass("x");
  });

  it("leaves out the lede and the accent when there are none", () => {
    const { container } = render(<PageHeader number="§" label="Help" title="Help" />);
    expect(container.querySelector(".accent")).toBeNull();
    expect(container.querySelector(".lede")).toBeNull();
    render(<Accented text="Plain words" accent="missing" />);
    expect(screen.getByText("Plain words")).toBeInTheDocument();
  });
});
