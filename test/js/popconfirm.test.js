// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import PopconfirmHook from "../../js/Popconfirm.js";

let hook;

function mount({ open = false, disabled = false, closeOnOk = true, closeOnEsc = true, autoFocus = true, native = false } = {}) {
  document.body.innerHTML = `<div id="confirm" data-open="${open}" data-disabled="${disabled}" data-auto-focus="${autoFocus}" data-close-on-esc="${closeOnEsc}" data-close-on-mask-click="true" data-close-on-ok="${closeOnOk}" data-close-on-cancel="true" data-placement="top" data-on-ok="ok" data-on-cancel="cancel" data-on-open-change="open-change">
    <span data-part="trigger"><button>Delete</button></span>
    <dialog data-part="panel"><button data-part="cancel">Cancel</button><button data-part="ok">OK</button></dialog>
  </div>`;
  if (native) {
    const panel = document.querySelector("[data-part=panel]");
    panel.showPopover = vi.fn(() => panel.setAttribute("open", ""));
    panel.hidePopover = vi.fn(() => panel.removeAttribute("open"));
    panel.matches = vi.fn((selector) => selector === ":popover-open" && panel.hasAttribute("open"));
  }
  hook = { ...PopconfirmHook, el: document.getElementById("confirm"), pushEvent: vi.fn() };
  hook.mounted();
}

const trigger = () => hook.el.querySelector("[data-part=trigger] button");
const panel = () => hook.el.querySelector("[data-part=panel]");
const button = (part) => hook.el.querySelector(`[data-part=${part}]`);

afterEach(() => {
  if (hook?.popconfirm) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLivePopconfirm", () => {
  it("opens from the trigger and focuses the safe action", () => {
    mount();
    trigger().click();
    expect(panel().hidden).toBe(false);
    expect(document.activeElement).toBe(button("cancel"));
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });
  });

  it("confirms, emits ok, and restores trigger focus", () => {
    mount();
    trigger().click();
    button("ok").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("ok", {});
    expect(panel().hidden).toBe(true);
    expect(document.activeElement).toBe(trigger());
  });

  it("cancels without duplicating the cancel event", () => {
    mount();
    trigger().click();
    button("cancel").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("cancel", { reason: "cancel" });
    expect(hook.pushEvent).toHaveBeenCalledTimes(3);
    expect(panel().hidden).toBe(true);
  });

  it("can remain open after confirmation", () => {
    mount({ closeOnOk: false });
    trigger().click();
    button("ok").click();
    expect(panel().hidden).toBe(false);
  });

  it("supports Escape and can disable it", () => {
    mount({ open: true });
    document.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true }));
    expect(panel().hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("cancel", { reason: "escape" });

    hook.destroyed();
    mount({ open: true, closeOnEsc: false });
    const event = new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true });
    document.dispatchEvent(event);
    expect(event.defaultPrevented).toBe(true);
    expect(panel().hidden).toBe(false);
  });

  it("closes on outside interaction and accepts controlled updates", () => {
    mount({ open: true });
    document.body.click();
    expect(panel().hidden).toBe(true);
    hook.el.dataset.open = "false";
    hook.updated();
    expect(panel().hidden).toBe(true);
    hook.el.dataset.open = "true";
    hook.updated();
    expect(panel().hidden).toBe(false);
    hook.el.dataset.open = "false";
    hook.updated();
    expect(panel().hidden).toBe(true);
  });

  it("flips at viewport edges", () => {
    mount({ open: true });
    const wrapper = hook.el.querySelector("[data-part=trigger]");
    wrapper.getBoundingClientRect = () => ({ left: 100, right: 160, top: 5, bottom: 25, width: 60, height: 20 });
    Object.defineProperty(panel(), "offsetWidth", { value: 300, configurable: true });
    Object.defineProperty(panel(), "offsetHeight", { value: 150, configurable: true });
    hook.popconfirm.position();
    expect(panel().dataset.placement).toBe("bottom");
    expect(panel().style.top).toBe("33px");
  });

  it("supports default-open native popovers and disabled triggers", () => {
    mount({ open: true, native: true });
    expect(panel().showPopover).toHaveBeenCalledOnce();
    hook.destroyed();
    mount({ disabled: true });
    trigger().click();
    expect(panel().hidden).toBe(true);
  });

  it("cleans up listeners on destroy", () => {
    mount();
    hook.destroyed();
    trigger().click();
    expect(panel().hidden).toBe(true);
  });
});
