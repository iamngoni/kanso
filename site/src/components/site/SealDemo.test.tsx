/**
 * Tests for SealDemo with Node's webcrypto: the server column shows base64
 * ciphertext and its size, the phone column opens it to the same text,
 * typing seals the new text, a new key changes the fingerprint, and a
 * crypto failure leaves the placeholders rather than throwing.
 */
import { webcrypto as nodeCrypto } from "node:crypto";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { DEMO_TEXT, SealDemo } from "./SealDemo";

beforeEach(() => vi.stubGlobal("crypto", nodeCrypto as unknown as Crypto));
afterEach(() => vi.unstubAllGlobals());

const bytes = (s: string) => new TextEncoder().encode(s).length + 28;

describe("SealDemo", () => {
  it("seals the note for the server and opens it on the phone", async () => {
    render(<SealDemo />);
    await waitFor(() => expect(screen.getByTestId("opened")).toHaveTextContent("Dentist on Thursday"));
    const cipher = screen.getByTestId("ciphertext").textContent ?? "";
    expect(cipher).toMatch(/^[A-Za-z0-9+/=]+$/);
    expect(cipher).not.toContain("Dentist");
    expect(screen.getByText(`${bytes(DEMO_TEXT)} bytes`)).toBeInTheDocument();
    expect(screen.getByText(/AES-256-GCM/)).toHaveTextContent("XChaCha20-Poly1305");
  });

  it("seals what you type, and makes a new key on request", async () => {
    render(<SealDemo />);
    fireEvent.change(screen.getByLabelText("A note to seal"), { target: { value: "hello" } });
    await waitFor(() => expect(screen.getByTestId("opened")).toHaveTextContent("hello"));
    expect(screen.getByText(`${bytes("hello")} bytes`)).toBeInTheDocument();
    const key = () => screen.getByText(/key [0-9a-f…]/).textContent?.trim();
    await waitFor(() => expect(key()).toMatch(/^key [0-9a-f]{8}$/));
    const before = key();
    fireEvent.click(screen.getByRole("button", { name: "New key" }));
    await waitFor(() => expect(key()).not.toBe(before));
  });

  it("shows placeholders when sealing fails", async () => {
    vi.stubGlobal("crypto", { getRandomValues: () => { throw new Error("no"); } });
    render(<SealDemo />);
    await new Promise((r) => setTimeout(r, 20));
    expect(screen.getByTestId("ciphertext")).toHaveTextContent("…");
    expect(screen.getByText("sealing…")).toBeInTheDocument();
  });
});
