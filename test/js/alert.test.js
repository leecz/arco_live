// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import AlertHook from "../../js/Alert.js";

let hook;

function mount({ open = true } = {}) {
  document.body.innerHTML = `<div id="alert" data-open="${open}" data-on-close="closed" data-on-open-change="open-change">
    <span>Alert content</span>
    <button type="button" data-part="close">Close</button>
  </div>`;
  hook = { ...AlertHook, el: document.getElementById("alert"), pushEvent: vi.fn() };
  hook.mounted();
}

afterEach(() => {
  if (hook?.alert) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveAlert", () => {
  it("closes locally and emits close events", () => {
    mount();
    hook.el.querySelector("[data-part=close]").click();
    expect(hook.el.hidden).toBe(true);
    expect(hook.el.dataset.state).toBe("closed");
    expect(hook.pushEvent).toHaveBeenCalledWith("closed", { id: "alert" });
    expect(hook.pushEvent).toHaveBeenCalledWith("open-change", { open: false });
  });

  it("preserves local state on unchanged echoes and accepts explicit updates", () => {
    mount();
    hook.el.querySelector("[data-part=close]").click();
    hook.updated();
    expect(hook.el.hidden).toBe(true);

    hook.el.dataset.open = "false";
    hook.updated();
    expect(hook.el.hidden).toBe(true);
    hook.el.dataset.open = "true";
    hook.updated();
    expect(hook.el.hidden).toBe(false);
  });

  it("cleans up interaction listeners on destroy", () => {
    mount();
    hook.destroyed();
    hook.el.querySelector("[data-part=close]").click();
    expect(hook.el.hidden).toBe(false);
  });
});
