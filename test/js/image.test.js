// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import ImageHook from "../../js/Image.js";

let hook;

function mount({ open = false, closeOnEsc = true, closeOnMaskClick = true } = {}) {
  document.body.innerHTML = `<div id="image" data-state="loading" data-src="/image.png">
    <button data-part="open" disabled><img data-part="source" src="/image.png"></button>
    <dialog id="preview" data-open="${open}" data-close-on-esc="${closeOnEsc}" data-close-on-mask-click="${closeOnMaskClick}" data-on-preview-change="preview-change">
      <div data-part="preview-stage"><img data-part="preview-image"></div>
      <output data-part="scale">100%</output>
      <button data-part="close">Close</button>
      <button data-part="zoom-in">+</button><button data-part="zoom-out">−</button>
      <button data-part="rotate-left">Left</button><button data-part="rotate-right">Right</button>
      <button data-part="reset">Reset</button>
    </dialog>
  </div>`;
  Object.defineProperty(document.querySelector("[data-part=source]"), "complete", { value: false, configurable: true });
  const dialog = document.getElementById("preview");
  dialog.showModal = vi.fn(function () { this.setAttribute("open", ""); });
  dialog.close = vi.fn(function () {
    this.removeAttribute("open");
    this.dispatchEvent(new Event("close"));
  });
  hook = { ...ImageHook, el: document.getElementById("image"), pushEvent: vi.fn() };
  hook.mounted();
}

const source = () => hook.el.querySelector("[data-part=source]");
const trigger = () => hook.el.querySelector("[data-part=open]");
const dialog = () => hook.el.querySelector("dialog");
const tool = (part) => hook.el.querySelector(`[data-part=${part}]`);
const previewImage = () => hook.el.querySelector("[data-part=preview-image]");

function load() {
  Object.defineProperty(source(), "complete", { value: false, configurable: true });
  source().dispatchEvent(new Event("load"));
}

afterEach(() => {
  if (hook?.image) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveImage", () => {
  it("tracks loading and error states and only opens loaded images", () => {
    mount();
    expect(hook.el.dataset.state).toBe("loading");
    expect(trigger().disabled).toBe(true);
    trigger().click();
    expect(dialog().open).toBe(false);

    source().dispatchEvent(new Event("error"));
    expect(hook.el.dataset.state).toBe("error");
    load();
    expect(hook.el.dataset.state).toBe("loaded");
    expect(trigger().disabled).toBe(false);
  });

  it("opens and closes a native modal with visibility events", () => {
    mount();
    load();
    trigger().click();
    expect(dialog().showModal).toHaveBeenCalledOnce();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("preview-change", { open: true });
    tool("close").click();
    expect(dialog().open).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("preview-change", { open: false });
  });

  it("supports zoom, rotation, reset, and scale boundaries", () => {
    mount({ open: true });
    tool("zoom-in").click();
    expect(previewImage().style.transform).toBe("scale(1.25) rotate(0deg)");
    expect(tool("scale").value).toBe("125%");
    tool("zoom-out").click();
    tool("rotate-right").click();
    expect(previewImage().style.transform).toBe("scale(1) rotate(90deg)");
    tool("rotate-left").click();
    expect(previewImage().style.transform).toBe("scale(1) rotate(0deg)");
    tool("zoom-in").click();
    tool("reset").click();
    expect(previewImage().style.transform).toBe("scale(1) rotate(0deg)");

    for (let index = 0; index < 12; index++) tool("zoom-in").click();
    expect(tool("zoom-in").disabled).toBe(true);
    for (let index = 0; index < 12; index++) tool("zoom-out").click();
    expect(tool("zoom-out").disabled).toBe(true);
  });

  it("zooms with the mouse wheel", () => {
    mount({ open: true });
    previewImage().dispatchEvent(new WheelEvent("wheel", { deltaY: -1, bubbles: true, cancelable: true }));
    expect(tool("scale").value).toBe("125%");
  });

  it("closes on the stage when enabled", () => {
    mount({ open: true });
    tool("preview-stage").click();
    expect(dialog().open).toBe(false);

    mount({ open: true, closeOnMaskClick: false });
    tool("preview-stage").click();
    expect(dialog().open).toBe(true);
  });

  it("can prevent Escape dismissal", () => {
    mount({ open: true, closeOnEsc: false });
    const event = new Event("cancel", { cancelable: true });
    dialog().dispatchEvent(event);
    expect(event.defaultPrevented).toBe(true);
  });

  it("accepts controlled preview changes and resets transforms on reopening", () => {
    mount();
    load();
    tool("zoom-in").click();
    dialog().dataset.open = "true";
    hook.updated();
    expect(dialog().open).toBe(true);
    expect(tool("scale").value).toBe("100%");
    dialog().dataset.open = "false";
    hook.updated();
    expect(dialog().open).toBe(false);
  });

  it("resets loading state when the source changes and cleans up on destroy", () => {
    mount();
    load();
    hook.el.dataset.src = "/new.png";
    hook.updated();
    expect(hook.el.dataset.state).toBe("loading");
    trigger().click();
    hook.destroyed();
    expect(dialog().open).toBe(false);
    trigger().click();
    expect(dialog().open).toBe(false);
  });
});
