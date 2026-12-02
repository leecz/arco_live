// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import UploadHook from "../../js/Upload.js";

let hook;

function mount({ disabled = false } = {}) {
  document.body.innerHTML = `<div id="upload" data-disabled="${disabled}" data-dragging="false">
    <input type="file" ${disabled ? "disabled" : ""}>
    <button type="button" data-part="upload-trigger" data-part-dropzone ${disabled ? "disabled" : ""}>
      <span>Drop files</span>
    </button>
  </div>`;
  hook = { ...UploadHook, el: document.getElementById("upload") };
  hook.inputClick = vi.fn();
  hook.el.querySelector("input").click = hook.inputClick;
  hook.mounted();
}

const trigger = () => hook.el.querySelector("button");
const dragEvent = (type, target = trigger()) => {
  const event = new Event(type, { bubbles: true, cancelable: true });
  event.dataTransfer = { dropEffect: "none" };
  target.dispatchEvent(event);
  return event;
};

afterEach(() => {
  if (hook?.upload) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveUpload", () => {
  it("opens the native file picker from the trigger", () => {
    mount();
    trigger().click();
    expect(hook.inputClick).toHaveBeenCalledOnce();
  });

  it("does not open the picker while disabled", () => {
    mount({ disabled: true });
    trigger().click();
    expect(hook.inputClick).not.toHaveBeenCalled();
  });

  it("tracks nested drag enter and leave events", () => {
    mount();
    dragEvent("dragenter");
    dragEvent("dragenter", trigger().querySelector("span"));
    expect(hook.el.dataset.dragging).toBe("true");
    dragEvent("dragleave", trigger().querySelector("span"));
    expect(hook.el.dataset.dragging).toBe("true");
    dragEvent("dragleave");
    expect(hook.el.dataset.dragging).toBe("false");
  });

  it("sets copy feedback on dragover and resets on drop", () => {
    mount();
    const event = dragEvent("dragover");
    expect(event.defaultPrevented).toBe(true);
    expect(event.dataTransfer.dropEffect).toBe("copy");
    expect(hook.el.dataset.dragging).toBe("true");
    dragEvent("drop");
    expect(hook.el.dataset.dragging).toBe("false");
  });

  it("ignores dragging while disabled and clears state on update", () => {
    mount();
    dragEvent("dragenter");
    hook.el.dataset.disabled = "true";
    hook.updated();
    expect(hook.el.dataset.dragging).toBe("false");
    const event = dragEvent("dragover");
    expect(event.defaultPrevented).toBe(false);
    expect(hook.el.dataset.dragging).toBe("false");
  });

  it("cleans up listeners on destroy", () => {
    mount();
    hook.destroyed();
    trigger().click();
    dragEvent("dragenter");
    expect(hook.inputClick).not.toHaveBeenCalled();
    expect(hook.el.dataset.dragging).toBe("false");
  });
});
