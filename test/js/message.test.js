// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import MessageHook from "../../js/Message.js";

let hook;

function mount({ open = true, duration = 3000, trigger = false } = {}) {
  document.body.innerHTML = `<div id="message" data-open="${open}" data-duration="${duration}" data-on-close="closed" data-on-open-change="open-change">
    ${trigger ? '<div data-part="open"><button type="button">Show</button></div>' : ""}
    <div class="ar-message" data-state="closed" ${open ? "" : "hidden"}>
      <span>Saved</span>
      <button type="button" data-part="close">Close</button>
    </div>
  </div>`;
  hook = { ...MessageHook, el: document.getElementById("message"), pushEvent: vi.fn() };
  hook.mounted();
}

const notice = () => hook.el.querySelector(".ar-message");
const close = () => hook.el.querySelector("[data-part=close]");
const trigger = () => hook.el.querySelector("[data-part=open] button");

afterEach(() => {
  if (hook?.message) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
  vi.useRealTimers();
});

describe("ArcoLiveMessage", () => {
  it("opens from its trigger and closes with the close button", () => {
    vi.useFakeTimers();
    mount({ open: false, duration: 0, trigger: true });
    expect(notice().hidden).toBe(true);
    trigger().click();
    expect(notice().hidden).toBe(false);
    expect(notice().dataset.state).toBe("open");
    expect(hook.pushEvent).toHaveBeenCalledWith("open-change", { open: true });

    close().focus();
    close().click();
    expect(notice().dataset.state).toBe("closed");
    expect(document.activeElement).toBe(trigger());
    expect(hook.pushEvent).toHaveBeenCalledWith("closed", { id: "message", reason: "close" });
    vi.advanceTimersByTime(160);
    expect(notice().hidden).toBe(true);
  });

  it("automatically closes after the configured duration", () => {
    vi.useFakeTimers();
    mount({ duration: 1000 });
    vi.advanceTimersByTime(999);
    expect(notice().dataset.state).toBe("open");
    vi.advanceTimersByTime(1);
    expect(notice().dataset.state).toBe("closed");
    expect(hook.pushEvent).toHaveBeenCalledWith("closed", { id: "message", reason: "timeout" });
  });

  it("pauses automatic closing while hovered and resumes with the remaining time", () => {
    vi.useFakeTimers();
    mount({ duration: 1000 });
    vi.advanceTimersByTime(400);
    notice().dispatchEvent(new MouseEvent("pointerenter", { bubbles: true }));
    vi.advanceTimersByTime(2000);
    expect(notice().dataset.state).toBe("open");
    notice().dispatchEvent(new MouseEvent("pointerleave", { bubbles: true }));
    vi.advanceTimersByTime(599);
    expect(notice().dataset.state).toBe("open");
    vi.advanceTimersByTime(1);
    expect(notice().dataset.state).toBe("closed");
  });

  it("does not dismiss while focus is inside and resumes after focus leaves", () => {
    vi.useFakeTimers();
    mount({ duration: 1000 });
    close().focus();
    notice().dispatchEvent(new FocusEvent("focusin", { bubbles: true }));
    vi.advanceTimersByTime(1000);
    expect(notice().dataset.state).toBe("open");
    document.body.tabIndex = -1;
    document.body.focus();
    notice().dispatchEvent(new FocusEvent("focusout", { bubbles: true, relatedTarget: document.body }));
    vi.advanceTimersByTime(1000);
    expect(notice().dataset.state).toBe("closed");
  });

  it("supports persistent messages with zero duration", () => {
    vi.useFakeTimers();
    mount({ duration: 0 });
    vi.advanceTimersByTime(10000);
    expect(notice().dataset.state).toBe("open");
  });

  it("accepts explicit server updates and cleans up timers on destroy", () => {
    vi.useFakeTimers();
    mount({ duration: 1000 });
    hook.el.dataset.open = "false";
    hook.updated();
    expect(notice().dataset.state).toBe("closed");
    vi.advanceTimersByTime(1000);
    expect(hook.pushEvent).not.toHaveBeenCalled();

    hook.el.dataset.open = "true";
    hook.updated();
    expect(notice().dataset.state).toBe("open");
    hook.destroyed();
    vi.advanceTimersByTime(1000);
    expect(notice().dataset.state).toBe("open");
  });

  it("uses the native manual popover when available", () => {
    mount({ open: false, duration: 0 });
    let visible = false;
    notice().showPopover = vi.fn(() => { visible = true; });
    notice().hidePopover = vi.fn(() => { visible = false; });
    notice().matches = vi.fn(() => visible);
    hook.message.nativePopover = true;

    hook.message.setOpen(true);
    expect(notice().showPopover).toHaveBeenCalledOnce();
    hook.message.setOpen(false);
    expect(notice().hidePopover).toHaveBeenCalledOnce();
  });
});
