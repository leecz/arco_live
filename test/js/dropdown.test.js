// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import DropdownHook from "../../js/Dropdown.js";

let hook;

function mount({ trigger = "click", disabled = false, open = false, closeOnSelect = true } = {}) {
  document.body.innerHTML = `<div id="actions" data-trigger="${trigger}" data-disabled="${disabled}" data-open="${open}" data-close-on-select="${closeOnSelect}" data-on-open-change="open-change">
    <button type="button" data-part="trigger">Actions</button>
    <div id="actions-menu" data-part="positioner" hidden>
      <button type="button" data-part="item" data-key="edit">Edit</button>
      <button type="button" data-part="item" data-key="delete">Delete</button>
    </div>
  </div>`;
  const el = document.getElementById("actions");
  el.querySelector("[data-part=trigger]").setAttribute("aria-controls", "actions-menu");
  hook = { ...DropdownHook, el, pushEvent: vi.fn() };
  hook.mounted();
}

const trigger = () => hook.el.querySelector("[data-part=trigger]");
const positioner = () => hook.el.querySelector("[data-part=positioner]");
const item = (key) => hook.el.querySelector(`[data-part="item"][data-key="${key}"]`);

afterEach(() => {
  if (hook?.dropdown) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
  vi.useRealTimers();
});

describe("ArcoLiveDropdown", () => {
  it("toggles on trigger click and emits open changes", () => {
    mount();
    trigger().click();
    expect(positioner().hidden).toBe(false);
    expect(trigger().getAttribute("aria-expanded")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });
    trigger().click();
    expect(positioner().hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: false });
  });

  it("opens on hover and closes after leaving with a delay", () => {
    vi.useFakeTimers();
    mount({ trigger: "hover" });
    hook.el.dispatchEvent(new MouseEvent("pointerenter", { bubbles: true }));
    expect(positioner().hidden).toBe(false);
    hook.el.dispatchEvent(new MouseEvent("pointerleave", { bubbles: true }));
    expect(positioner().hidden).toBe(false);
    vi.advanceTimersByTime(120);
    expect(positioner().hidden).toBe(true);
  });

  it("cancels a scheduled hover close when re-entering", () => {
    vi.useFakeTimers();
    mount({ trigger: "hover" });
    hook.el.dispatchEvent(new MouseEvent("pointerenter", { bubbles: true }));
    hook.el.dispatchEvent(new MouseEvent("pointerleave", { bubbles: true }));
    hook.el.dispatchEvent(new MouseEvent("pointerenter", { bubbles: true }));
    vi.advanceTimersByTime(120);
    expect(positioner().hidden).toBe(false);
  });

  it("opens with ArrowDown/ArrowUp and moves focus into the menu", () => {
    mount();
    trigger().dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(positioner().hidden).toBe(false);
    expect(document.activeElement).toBe(item("edit"));

    trigger().dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowUp", bubbles: true }));
    expect(document.activeElement).toBe(item("delete"));
  });

  it("closes with Escape and restores trigger focus", () => {
    mount();
    trigger().click();
    trigger().dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
    expect(positioner().hidden).toBe(true);
    expect(document.activeElement).toBe(trigger());
  });

  it("closes on selection when configured and keeps focus out of hidden content", () => {
    mount();
    trigger().click();
    item("edit").click();
    expect(positioner().hidden).toBe(true);
    expect(document.activeElement).toBe(trigger());

    hook.el.dataset.closeOnSelect = "false";
    trigger().click();
    item("edit").click();
    expect(positioner().hidden).toBe(false);
  });

  it("closes on outside interaction", () => {
    mount();
    trigger().click();
    document.body.click();
    expect(positioner().hidden).toBe(true);
  });

  it("does not open while disabled", () => {
    mount({ disabled: true });
    trigger().click();
    trigger().dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(positioner().hidden).toBe(true);
  });

  it("preserves local state on unchanged echoes and accepts explicit server updates", () => {
    mount();
    trigger().click();
    hook.updated();
    expect(positioner().hidden).toBe(false);

    hook.el.dataset.open = "true";
    hook.updated();
    expect(positioner().hidden).toBe(false);
    hook.el.dataset.open = "false";
    hook.updated();
    expect(positioner().hidden).toBe(true);
  });

  it("cleans up listeners and timers on destroy", () => {
    vi.useFakeTimers();
    mount({ trigger: "hover" });
    hook.el.dispatchEvent(new MouseEvent("pointerenter", { bubbles: true }));
    hook.el.dispatchEvent(new MouseEvent("pointerleave", { bubbles: true }));
    hook.destroyed();
    vi.advanceTimersByTime(120);
    expect(positioner().hidden).toBe(false);
    trigger().click();
    expect(positioner().hidden).toBe(false);
  });
});
