// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import TagHook from "../../js/Tag.js";

let hook;

function mount({ visible = true, checked = false, disabled = false, checkable = true } = {}) {
  document.body.innerHTML = `<div id="tag" data-visible="${visible}" data-checked="${checked}" data-checkable="${checkable}" data-disabled="${disabled}" data-on-close="close" data-on-check="check">
    <span>标签</span><button type="button" data-part="close">关闭</button>
  </div>`;
  const el = document.getElementById("tag");
  hook = { ...TagHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

afterEach(() => {
  if (hook?.tag) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveTag", () => {
  it("closes locally, emits an event, and accepts a server visibility update", () => {
    mount();
    hook.el.querySelector("[data-part=close]").click();
    expect(hook.el.hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("close", {});
    hook.updated();

    hook.el.dataset.visible = "true";
    hook.updated();
    expect(hook.el.hidden).toBe(false);
  });

  it("toggles checked state with pointer and keyboard", () => {
    mount();
    hook.el.click();
    expect(hook.el.getAttribute("aria-pressed")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("check", { checked: true });

    hook.el.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    expect(hook.el.getAttribute("aria-pressed")).toBe("false");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("check", { checked: false });

    hook.el.dispatchEvent(new KeyboardEvent("keydown", { key: " ", bubbles: true }));
    hook.el.dispatchEvent(new KeyboardEvent("keyup", { key: " ", bubbles: true }));
    expect(hook.el.getAttribute("aria-pressed")).toBe("true");
  });

  it("does not close or check while disabled", () => {
    mount({ disabled: true });
    hook.el.click();
    hook.el.querySelector("[data-part=close]").click();
    expect(hook.el.hidden).toBe(false);
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });

  it("preserves local state on unchanged echoes and cleans up listeners", () => {
    mount();
    hook.el.click();
    hook.updated();
    expect(hook.el.getAttribute("aria-pressed")).toBe("true");
    hook.destroyed();
    hook.el.click();
    expect(hook.el.getAttribute("aria-pressed")).toBe("true");
  });
});
