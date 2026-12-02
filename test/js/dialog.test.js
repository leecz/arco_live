// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import DialogHook from "../../js/Dialog.js";

let hook;
let trigger;

function mount({ open = false, showMask = true, closeOnEsc = true, closeOnOk = true } = {}) {
  document.body.innerHTML = `<button id="outside">Outside</button><button id="open-dialog" data-part="open" data-dialog="dialog">Open</button><dialog id="dialog" data-open="${open}" data-show-mask="${showMask}" data-close-on-esc="${closeOnEsc}" data-close-on-mask-click="true" data-close-on-ok="${closeOnOk}" data-on-ok="ok" data-on-cancel="cancel" data-on-open-change="open-change">
    <button data-part="close">Close</button><button data-part="cancel">Cancel</button><button data-part="ok">OK</button>
  </dialog>`;
  trigger = document.getElementById("outside");
  trigger.focus();
  const el = document.getElementById("dialog");
  el.showModal = vi.fn(function () { this.setAttribute("open", ""); });
  el.show = vi.fn(function () { this.setAttribute("open", ""); });
  el.close = vi.fn(function () {
    this.removeAttribute("open");
    this.dispatchEvent(new Event("close"));
  });
  el.getBoundingClientRect = () => ({ left: 100, right: 300, top: 100, bottom: 300 });
  hook = { ...DialogHook, el, pushEvent: vi.fn() };
  hook.mounted();
}

afterEach(() => {
  if (hook?.dialog) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
  document.documentElement.style.overflow = "";
});

describe("ArcoLiveDialog", () => {
  it("opens modally, locks scroll, and closes with focus restoration", () => {
    mount();
    hook.dialog.show();
    expect(hook.el.showModal).toHaveBeenCalled();
    expect(document.documentElement.style.overflow).toBe("hidden");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });

    hook.el.querySelector("[data-part=close]").click();
    expect(hook.el.open).toBe(false);
    expect(document.documentElement.style.overflow).toBe("");
    expect(document.activeElement).toBe(trigger);
    expect(hook.pushEvent).toHaveBeenCalledWith("cancel", { reason: "close" });
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: false });
  });

  it("opens from the trigger slot and restores focus to it on close", () => {
    mount();
    const opener = document.getElementById("open-dialog");
    opener.focus();
    opener.click();
    expect(hook.el.open).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });
    hook.el.querySelector("[data-part=close]").click();
    expect(hook.el.open).toBe(false);
    expect(document.activeElement).toBe(opener);
  });

  it("allows Escape cancellation and can disable it", () => {
    mount();
    hook.dialog.show();
    hook.el.dispatchEvent(new Event("cancel", { cancelable: true }));
    hook.el.close();
    expect(hook.el.close).toHaveBeenCalled();
    expect(hook.pushEvent).toHaveBeenCalledWith("cancel", { reason: "escape" });

    hook.el.dataset.closeOnEsc = "false";
    const event = new Event("cancel", { cancelable: true });
    hook.el.dispatchEvent(event);
    expect(event.defaultPrevented).toBe(true);
  });

  it("closes only for clicks outside the dialog rectangle", () => {
    mount();
    hook.dialog.show();
    hook.el.dispatchEvent(new MouseEvent("click", { clientX: 200, clientY: 200, bubbles: true }));
    expect(hook.el.open).toBe(true);
    hook.el.dispatchEvent(new MouseEvent("click", { clientX: 10, clientY: 10, bubbles: true }));
    expect(hook.el.open).toBe(false);
    expect(hook.pushEvent).toHaveBeenCalledWith("cancel", { reason: "mask" });
  });

  it("emits confirmation and cancel-button actions", () => {
    mount();
    hook.dialog.show();
    hook.el.querySelector("[data-part=ok]").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("ok", {});
    expect(hook.el.open).toBe(false);

    hook.dialog.show();
    hook.el.dataset.closeOnOk = "false";
    hook.el.querySelector("[data-part=ok]").click();
    expect(hook.el.open).toBe(true);
    hook.el.querySelector("[data-part=cancel]").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("cancel", { reason: "button" });
  });

  it("uses non-modal display without scroll locking when the mask is hidden", () => {
    mount({ showMask: false });
    hook.dialog.show();
    expect(hook.el.show).toHaveBeenCalled();
    expect(hook.el.showModal).not.toHaveBeenCalled();
    expect(document.documentElement.style.overflow).toBe("");
  });

  it("accepts explicit server open changes and preserves local state on unchanged echoes", () => {
    mount();
    hook.dialog.show();
    hook.updated();
    expect(hook.el.open).toBe(true);
    hook.el.dataset.open = "true";
    hook.updated();
    expect(hook.el.open).toBe(true);
    hook.el.dataset.open = "false";
    hook.updated();
    expect(hook.el.open).toBe(false);
  });

  it("unlocks scroll and removes listeners on destroy", () => {
    mount();
    hook.dialog.show();
    hook.destroyed();
    expect(document.documentElement.style.overflow).toBe("");
    hook.pushEvent.mockClear();
    hook.el.querySelector("[data-part=close]").click();
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });
});
