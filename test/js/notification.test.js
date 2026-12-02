// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import NotificationHook from "../../js/Notification.js";

let hooks = [];

function mount(id = "notification", { open = true, duration = 3000, trigger = false, position = "topRight" } = {}) {
  const wrapper = document.createElement("div");
  wrapper.innerHTML = `<div id="${id}" data-open="${open}" data-duration="${duration}" data-on-close="closed" data-on-open-change="open-change">
    ${trigger ? '<div data-part="open"><button>Show</button></div>' : ""}
    <div class="ar-notification" data-position="${position}" data-state="closed" ${open ? "" : "hidden"}>
      <button data-part="close">Close</button>
    </div>
  </div>`;
  document.body.appendChild(wrapper);
  const hook = { ...NotificationHook, el: wrapper.firstElementChild, pushEvent: vi.fn() };
  hook.mounted();
  hooks.push(hook);
  return hook;
}

const notice = (hook) => hook.el.querySelector(".ar-notification");
const close = (hook) => hook.el.querySelector("[data-part=close]");

afterEach(() => {
  for (const hook of hooks) if (hook.notification) hook.destroyed();
  hooks = [];
  document.body.innerHTML = "";
  vi.useRealTimers();
});

describe("ArcoLiveNotification", () => {
  it("opens from a trigger and closes with focus restoration", () => {
    vi.useFakeTimers();
    const hook = mount("notice", { open: false, duration: 0, trigger: true });
    const trigger = hook.el.querySelector("[data-part=open] button");
    trigger.click();
    expect(notice(hook).hidden).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });
    close(hook).focus();
    close(hook).click();
    expect(notice(hook).dataset.state).toBe("closed");
    expect(document.activeElement).toBe(trigger);
    expect(hook.pushEvent).toHaveBeenCalledWith("closed", { id: "notice", reason: "close" });
    vi.advanceTimersByTime(160);
    expect(notice(hook).hidden).toBe(true);
  });

  it("automatically closes and pauses while hovered or focused", () => {
    vi.useFakeTimers();
    const hook = mount("notice", { duration: 1000 });
    vi.advanceTimersByTime(400);
    notice(hook).dispatchEvent(new MouseEvent("pointerenter"));
    vi.advanceTimersByTime(1000);
    expect(notice(hook).dataset.state).toBe("open");
    notice(hook).dispatchEvent(new MouseEvent("pointerleave"));
    vi.advanceTimersByTime(600);
    expect(notice(hook).dataset.state).toBe("closed");
    expect(hook.pushEvent).toHaveBeenCalledWith("closed", { id: "notice", reason: "timeout" });
  });

  it("supports persistent notifications", () => {
    vi.useFakeTimers();
    const hook = mount("notice", { duration: 0 });
    vi.advanceTimersByTime(10000);
    expect(notice(hook).dataset.state).toBe("open");
  });

  it("stacks open notifications at the same position", () => {
    const first = mount("first", { duration: 0 });
    const second = mount("second", { duration: 0 });
    Object.defineProperty(notice(first), "offsetHeight", { value: 100, configurable: true });
    Object.defineProperty(notice(second), "offsetHeight", { value: 80, configurable: true });
    second.notification.applyOpen();
    expect(notice(first).style.top).toBe("24px");
    expect(notice(second).style.top).toBe("140px");
    first.notification.setOpen(false);
    expect(notice(second).style.top).toBe("24px");
  });

  it("accepts controlled updates and cleans up on destroy", () => {
    vi.useFakeTimers();
    const hook = mount("notice", { duration: 1000 });
    hook.el.dataset.open = "false";
    hook.updated();
    expect(notice(hook).dataset.state).toBe("closed");
    vi.advanceTimersByTime(1000);
    expect(hook.pushEvent).not.toHaveBeenCalled();
    hook.destroyed();
    expect(notice(hook).isConnected).toBe(true);
  });
});
