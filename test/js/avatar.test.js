// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import AvatarHook from "../../js/Avatar.js";

let hook;

function mount({ autoFix = true, withImage = true, disabled = false } = {}) {
  document.body.innerHTML = `<div id="avatar" data-size="40" data-auto-fix-font-size="${autoFix}" data-on-click="edit" data-on-error="failed">
    <span data-part="text">Arco</span>
    ${withImage ? '<div class="ar-avatar-image" data-state="loading"><img data-part="source" src="/avatar.png"></div>' : ""}
    <button type="button" data-part="trigger" ${disabled ? "disabled" : ""}>Edit</button>
  </div>`;
  hook = { ...AvatarHook, el: document.getElementById("avatar"), pushEvent: vi.fn() };
  hook.mounted();
}

const text = () => hook.el.querySelector("[data-part=text]");
const trigger = () => hook.el.querySelector("[data-part=trigger]");
const source = () => hook.el.querySelector("[data-part=source]");

function dimensions(width, textWidth) {
  Object.defineProperty(hook.el, "clientWidth", { value: width, configurable: true });
  Object.defineProperty(text(), "scrollWidth", { value: textWidth, configurable: true });
}

afterEach(() => {
  if (hook?.avatar) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
  vi.unstubAllGlobals();
});

describe("ArcoLiveAvatar", () => {
  it("scales overflowing text and recalculates after updates", () => {
    mount();
    dimensions(40, 64);
    hook.avatar.fitText();
    expect(text().style.transform).toBe("translate(-50%, -50%) scale(0.5)");

    dimensions(40, 20);
    hook.updated();
    expect(text().style.transform).toBe("translate(-50%, -50%) scale(1)");
  });

  it("can disable automatic text scaling", () => {
    mount({ autoFix: false });
    dimensions(40, 100);
    hook.avatar.fitText();
    expect(text().style.transform).toBe("");

    hook.el.dataset.autoFixFontSize = "true";
    hook.updated();
    expect(text().style.transform).toBe("translate(-50%, -50%) scale(0.32)");
  });

  it("emits trigger activation with the avatar ID and respects disabled state", () => {
    mount();
    trigger().click();
    expect(hook.pushEvent).toHaveBeenCalledWith("edit", { id: "avatar" });

    hook.destroyed();
    mount({ disabled: true });
    trigger().click();
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });

  it("tracks image state and reports load failures", () => {
    mount();
    expect(hook.el.dataset.state).toBe("loading");
    source().dispatchEvent(new Event("load"));
    expect(hook.el.dataset.state).toBe("loaded");

    source().dispatchEvent(new Event("error"));
    expect(hook.el.dataset.state).toBe("error");
    expect(hook.pushEvent).toHaveBeenCalledWith("failed", {
      src: source().currentSrc || source().src,
    });
  });

  it("marks avatars without images as fallback content", () => {
    mount({ withImage: false });
    expect(hook.el.dataset.state).toBe("fallback");
  });

  it("observes avatar resizing and disconnects on destroy", () => {
    const observe = vi.fn();
    const disconnect = vi.fn();
    vi.stubGlobal("ResizeObserver", class {
      observe = observe;
      disconnect = disconnect;
    });
    mount();
    expect(observe).toHaveBeenCalledWith(hook.el);

    hook.destroyed();
    expect(disconnect).toHaveBeenCalledOnce();
  });

  it("removes interaction listeners on destroy", () => {
    mount();
    hook.destroyed();
    trigger().click();
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });
});
