// @vitest-environment happy-dom
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import TooltipHook from "../../js/Tooltip.js";

let hook;

function mount({ mode = "hover", open = false, disabled = false, placement = "top", plain = false, closeOnBlur = true, popupHoverStay = true } = {}) {
  document.body.innerHTML = `<div id="tooltip" data-trigger="${mode}" data-open="${open}" data-disabled="${disabled}" data-placement="${placement}" data-open-delay="200" data-close-delay="100" data-close-on-esc="true" data-close-on-blur="${closeOnBlur}" data-popup-hover-stay="${popupHoverStay}" data-on-open-change="open-change">
    <span data-part="trigger">${plain ? "Help" : "<button>Save</button>"}</span>
    <div id="tooltip-content" data-part="positioner" role="tooltip" hidden>Helpful text</div>
  </div>`;
  hook = { ...TooltipHook, el: document.getElementById("tooltip"), pushEvent: vi.fn() };
  hook.mounted();
}

const trigger = () => hook.el.querySelector("[data-part=trigger]");
const tooltip = () => hook.el.querySelector("[data-part=positioner]");
const target = () => trigger().querySelector("button") || trigger();

beforeEach(() => {
  vi.useFakeTimers();
});

afterEach(() => {
  if (hook?.tooltip) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
  vi.useRealTimers();
});

describe("ArcoLiveTooltip", () => {
  it("connects accessible descriptions and adds focus only to plain triggers", () => {
    mount();
    expect(target().getAttribute("aria-describedby")).toBe("tooltip-content");
    expect(target().hasAttribute("tabindex")).toBe(false);
    hook.destroyed();

    mount({ plain: true });
    expect(target().getAttribute("tabindex")).toBe("0");
    expect(target().getAttribute("aria-describedby")).toBe("tooltip-content");
  });

  it("opens after the hover delay and closes after the leave delay", () => {
    mount();
    trigger().dispatchEvent(new MouseEvent("pointerenter"));
    vi.advanceTimersByTime(199);
    expect(tooltip().hidden).toBe(true);
    vi.advanceTimersByTime(1);
    expect(tooltip().hidden).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });
    trigger().dispatchEvent(new MouseEvent("pointerleave"));
    vi.advanceTimersByTime(100);
    expect(tooltip().hidden).toBe(true);
  });

  it("stays open while hovered and closes after both areas are left", () => {
    mount();
    trigger().dispatchEvent(new MouseEvent("pointerenter"));
    vi.advanceTimersByTime(200);
    trigger().dispatchEvent(new MouseEvent("pointerleave"));
    tooltip().dispatchEvent(new MouseEvent("pointerenter"));
    vi.advanceTimersByTime(500);
    expect(tooltip().hidden).toBe(false);
    tooltip().dispatchEvent(new MouseEvent("pointerleave"));
    vi.advanceTimersByTime(100);
    expect(tooltip().hidden).toBe(true);
  });

  it("opens on focus and closes on blur when configured", () => {
    mount();
    target().dispatchEvent(new FocusEvent("focusin", { bubbles: true }));
    vi.advanceTimersByTime(200);
    expect(tooltip().hidden).toBe(false);
    target().dispatchEvent(new FocusEvent("focusout", { bubbles: true, relatedTarget: document.body }));
    vi.advanceTimersByTime(100);
    expect(tooltip().hidden).toBe(true);
  });

  it("supports click mode and outside dismissal", () => {
    mount({ mode: "click" });
    trigger().click();
    expect(tooltip().hidden).toBe(false);
    document.body.click();
    expect(tooltip().hidden).toBe(true);
    trigger().click();
    trigger().click();
    expect(tooltip().hidden).toBe(true);
  });

  it("dismisses with Escape without moving focus", () => {
    mount({ open: true });
    target().focus();
    document.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true }));
    expect(tooltip().hidden).toBe(true);
    expect(document.activeElement).toBe(target());
  });

  it("flips placements at viewport edges and updates the arrow", () => {
    mount({ open: true, placement: "top" });
    trigger().getBoundingClientRect = () => ({ left: 100, right: 160, top: 10, bottom: 30, width: 60, height: 20 });
    Object.defineProperty(tooltip(), "offsetWidth", { value: 120, configurable: true });
    Object.defineProperty(tooltip(), "offsetHeight", { value: 40, configurable: true });
    hook.tooltip.position();
    expect(tooltip().dataset.placement).toBe("bottom");
    expect(tooltip().style.top).toBe("38px");
    expect(tooltip().style.getPropertyValue("--ar-tooltip-arrow-x")).toBe("60px");
  });

  it("accepts controlled updates and disables interaction", () => {
    mount();
    hook.el.dataset.open = "true";
    hook.updated();
    expect(tooltip().hidden).toBe(false);
    hook.el.dataset.disabled = "true";
    hook.updated();
    expect(tooltip().hidden).toBe(true);
    hook.tooltip.setOpen(true);
    expect(tooltip().hidden).toBe(true);
  });

  it("clears timers and ARIA connections on destroy", () => {
    mount();
    trigger().dispatchEvent(new MouseEvent("pointerenter"));
    hook.destroyed();
    vi.advanceTimersByTime(500);
    expect(tooltip().hidden).toBe(true);
    expect(target().hasAttribute("aria-describedby")).toBe(false);
  });
});
