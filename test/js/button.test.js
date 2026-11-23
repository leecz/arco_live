import { describe, expect, it, vi } from "vitest";
import ButtonHook from "../../js/Button.js";

function createButton({
  text = "Button",
  loading = false,
  disabled = false,
  autoInsertSpace = true,
  nativeDisabled = false,
} = {}) {
  const attributes = new Map([
    ["data-loading", String(loading)],
    ["data-disabled", String(disabled)],
    ["data-auto-insert-space", String(autoInsertSpace)],
  ]);
  const el = new EventTarget();

  Object.assign(el, {
    textContent: text,
    disabled: nativeDisabled,
    getAttribute: (name) => attributes.get(name) ?? null,
    setAttribute: (name, value) => attributes.set(name, String(value)),
    removeAttribute: (name) => attributes.delete(name),
  });

  return { el, attributes };
}

function mount(el) {
  const context = { el };
  ButtonHook.mounted.call(context);
  return context;
}

describe("ArcoLiveButton", () => {
  it("tracks two Chinese characters across LiveView updates", () => {
    const { el, attributes } = createButton({ text: "保存" });
    const context = mount(el);

    expect(attributes.get("data-two-chinese-chars")).toBe("true");

    el.textContent = "保存中";
    ButtonHook.updated.call(context);
    expect(attributes.has("data-two-chinese-chars")).toBe(false);
  });

  it("allows automatic Chinese spacing to be disabled", () => {
    const { el, attributes } = createButton({ text: "保存", autoInsertSpace: false });
    mount(el);

    expect(attributes.has("data-two-chinese-chars")).toBe(false);
  });

  it("prevents activation while loading", () => {
    const { el } = createButton({ loading: true });
    mount(el);
    const event = new Event("click", { cancelable: true });
    const stop = vi.spyOn(event, "stopImmediatePropagation");

    el.dispatchEvent(event);

    expect(event.defaultPrevented).toBe(true);
    expect(stop).toHaveBeenCalledOnce();
  });

  it("prevents activation of disabled links", () => {
    const { el } = createButton({ disabled: true });
    mount(el);
    const event = new Event("click", { cancelable: true });

    el.dispatchEvent(event);

    expect(event.defaultPrevented).toBe(true);
  });

  it("allows enabled buttons and cleans up on destroy", () => {
    const { el } = createButton();
    const context = mount(el);
    const enabledEvent = new Event("click", { cancelable: true });

    el.dispatchEvent(enabledEvent);
    expect(enabledEvent.defaultPrevented).toBe(false);

    ButtonHook.destroyed.call(context);
    const loadingEvent = new Event("click", { cancelable: true });
    el.setAttribute("data-loading", "true");
    el.dispatchEvent(loadingEvent);
    expect(loadingEvent.defaultPrevented).toBe(false);
  });
});
