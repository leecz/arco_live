// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import ColorPickerHook, { formatColor, hsvToRgb, parseColor } from "../../js/ColorPicker.js";

let hook;

function mount({ value = "#165DFF", format = "hex", disabled = false, open = false, alpha = true, native = false } = {}) {
  document.body.innerHTML = `<div id="picker" data-value="${value}" data-format="${format}" data-open="${open}" data-disabled="${disabled}" data-show-alpha="${alpha}" data-on-change="changed" data-on-open-change="open-change">
    <button data-part="trigger">Color</button><input data-part="value-input" type="hidden">
    <div data-part="panel">
      <div data-part="palette"><span data-part="palette-thumb"></span></div>
      <input type="range" data-part="saturation" min="0" max="100"><input type="range" data-part="value" min="0" max="100">
      <input type="range" data-part="hue" min="0" max="360"><input type="range" data-part="alpha" min="0" max="1" step="0.01">
      <select data-part="format"><option value="hex">HEX</option><option value="rgb">RGB</option><option value="hsb">HSB</option></select>
      <input data-part="text-input" value="${value}"><span data-part="value-text"></span>
      <span data-part="trigger-preview"></span><span data-part="current-preview"></span>
      <button data-part="preset" data-color="#00B42A">Green</button>
    </div>
  </div>`;
  if (native) {
    const panel = document.querySelector("[data-part=panel]");
    panel.showPopover = vi.fn(() => panel.setAttribute("open", ""));
    panel.hidePopover = vi.fn(() => panel.removeAttribute("open"));
    panel.matches = vi.fn((selector) => selector === ":popover-open" && panel.hasAttribute("open"));
  }
  hook = { ...ColorPickerHook, el: document.getElementById("picker"), pushEvent: vi.fn() };
  hook.mounted();
}

const part = (name) => hook.el.querySelector(`[data-part=${name}]`);
const setRange = (name, value) => {
  part(name).value = String(value);
  part(name).dispatchEvent(new Event("input", { bubbles: true }));
};

afterEach(() => {
  if (hook?.colorPicker) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("color conversion", () => {
  it("parses HEX, RGBA, and HSB values", () => {
    expect(parseColor("#165DFF").a).toBe(1);
    expect(parseColor("#00B42A80").a).toBeCloseTo(0.5, 1);
    expect(hsvToRgb(parseColor("rgb(22, 93, 255)"))).toEqual({ r: 22, g: 93, b: 255 });
    expect(parseColor("hsb(219, 91%, 100%)").h).toBeCloseTo(219);
    expect(parseColor("invalid")).toBeNull();
  });

  it("formats HEX, RGB, and HSB with alpha", () => {
    const color = parseColor("rgba(22, 93, 255, 0.5)");
    expect(formatColor(color, "hex")).toBe("#165DFF80");
    expect(formatColor(color, "rgb")).toBe("rgba(22, 93, 255, 0.5)");
    expect(formatColor(color, "hsb")).toMatch(/^hsba\(222, 91%, 100%, 0.5\)$/);
  });
});

describe("ArcoLiveColorPicker", () => {
  it("opens and closes with fallback popover behavior and events", () => {
    mount();
    part("trigger").click();
    expect(part("panel").hidden).toBe(false);
    expect(part("trigger").getAttribute("aria-expanded")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open-change", { open: true });
    document.body.click();
    expect(part("panel").hidden).toBe(true);

    part("trigger").click();
    hook.el.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
    expect(part("panel").hidden).toBe(true);
  });

  it("updates hue, saturation, value, alpha, and form values", () => {
    mount();
    setRange("hue", 0);
    setRange("saturation", 0);
    setRange("value", 100);
    setRange("alpha", 0.5);
    expect(part("value-input").value).toBe("#FFFFFF80");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { id: "picker", value: "#FFFFFF80", format: "hex" });
    expect(part("palette-thumb").style.left).toBe("0%");
    expect(part("palette-thumb").style.top).toBe("0%");
  });

  it("supports pointer selection", () => {
    mount();
    part("palette").getBoundingClientRect = () => ({ left: 0, top: 0, width: 200, height: 100 });
    part("palette").dispatchEvent(new MouseEvent("pointerdown", { button: 0, clientX: 100, clientY: 25, bubbles: true, cancelable: true }));
    expect(part("palette-thumb").style.left).toBe("50%");
    expect(part("palette-thumb").style.top).toBe("25%");
    part("palette").dispatchEvent(new MouseEvent("pointermove", { clientX: 200, clientY: 100, bubbles: true }));
    expect(part("palette-thumb").style.left).toBe("100%");
    part("palette").dispatchEvent(new MouseEvent("pointerup", { bubbles: true }));
  });

  it("changes formats and selects presets", () => {
    mount();
    part("format").value = "rgb";
    part("format").dispatchEvent(new Event("change", { bubbles: true }));
    expect(part("value-input").value).toBe("rgb(22, 93, 255)");
    part("preset").click();
    expect(part("value-input").value).toBe("rgb(0, 180, 42)");
  });

  it("accepts valid text and reports invalid text", () => {
    mount();
    part("text-input").setCustomValidity = vi.fn();
    part("text-input").reportValidity = vi.fn();
    part("text-input").value = "#00B42A";
    part("text-input").dispatchEvent(new Event("change", { bubbles: true }));
    expect(part("value-input").value).toBe("#00B42A");

    part("text-input").value = "invalid";
    part("text-input").dispatchEvent(new Event("change", { bubbles: true }));
    expect(part("text-input").reportValidity).toHaveBeenCalledOnce();
    expect(part("value-input").value).toBe("#00B42A");
  });

  it("accepts explicit server updates and ignores disabled interactions", () => {
    mount();
    hook.el.dataset.value = "#00B42A";
    hook.updated();
    expect(part("value-input").value).toBe("#00B42A");

    hook.destroyed();
    mount({ disabled: true });
    const before = part("value-input").value;
    part("trigger").click();
    setRange("hue", 10);
    part("preset").click();
    expect(part("panel").hidden).toBe(true);
    expect(part("value-input").value).toBe(before);
  });

  it("opens a default-open native popover on mount", () => {
    mount({ open: true, native: true });
    expect(part("panel").showPopover).toHaveBeenCalledOnce();
    expect(part("trigger").getAttribute("aria-expanded")).toBe("true");
  });

  it("accepts controlled open updates and cleans up listeners", () => {
    mount();
    hook.el.dataset.open = "true";
    hook.updated();
    expect(part("panel").hidden).toBe(false);
    hook.el.dataset.open = "false";
    hook.updated();
    expect(part("panel").hidden).toBe(true);
    hook.destroyed();
    part("trigger").click();
    expect(part("panel").hidden).toBe(true);
  });
});
