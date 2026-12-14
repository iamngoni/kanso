/** Tests for Phone: light and dark renders of the screen, the device frame for each kind, and eager loading. */
import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { FRAMES, Phone, screenFile } from "./Phone";

describe("Phone", () => {
  it("draws the screen in both schemes inside the iPhone frame by default", () => {
    const { container } = render(<Phone screen="note_list" alt="All Notes on a phone" />);
    const img = screen.getByRole("img", { name: "All Notes on a phone" });
    expect(img).toHaveAttribute("src", "/phones/note_list_light.webp");
    expect(img).toHaveAttribute("height", "852");
    expect(img).toHaveAttribute("loading", "lazy");
    expect(container.querySelector("source")).toHaveAttribute("srcset", "/phones/note_list_dark.webp");
    const figure = container.querySelector("figure");
    expect(figure).toHaveAttribute("data-kind", "ios");
    expect(figure?.style.aspectRatio).toBe("1350 / 2760");
    expect(container.querySelector(`img[src="${FRAMES.ios.src}"]`)).toHaveAttribute("aria-hidden", "true");
  });

  it("uses the Pixel frame and the padded Android render, and loads eagerly when asked", () => {
    const { container } = render(<Phone screen="schedule_agenda" alt="Schedule" kind="android" eager />);
    expect(container.querySelector("figure")).toHaveAttribute("data-kind", "android");
    const img = screen.getByRole("img", { name: "Schedule" });
    expect(img).toHaveAttribute("src", "/phones/schedule_agenda_android_light.webp");
    expect(img).toHaveAttribute("height", "876");
    expect(img).toHaveAttribute("loading", "eager");
    expect(container.querySelector(`img[src="${FRAMES.android.src}"]`)).not.toBeNull();
  });

  it("names screen files by kind and scheme", () => {
    expect(screenFile("note", "ios", "dark")).toBe("/phones/note_dark.webp");
    expect(screenFile("note", "android", "dark")).toBe("/phones/note_android_dark.webp");
  });

  it("places each screen inside its frame", () => {
    for (const f of Object.values(FRAMES)) {
      expect(f.x + f.screenWidth).toBeLessThanOrEqual(f.width);
      expect(f.y + f.screenHeight).toBeLessThanOrEqual(f.height);
    }
  });
});
