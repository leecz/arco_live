// @vitest-environment happy-dom
import { afterEach, describe, expect, it } from "vitest";
import SliderHook from "../../js/Slider.js";

let hook;

function mount() {
  document.body.innerHTML = `
    <div data-suffix="%">
      <input type="range" min="0" max="100" value="70" data-slider-input>
      <output data-slider-tooltip></output>
      <button data-slider-mark="25">25%</button>
    </div>`;
  const el = document.querySelector("div");
  hook = { ...SliderHook, el };
  hook.mounted();
  return { el, input: el.querySelector("input"), tooltip: el.querySelector("output") };
}

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveSlider", () => {
  it("synchronizes initial fill and accessible value text", () => {
    const { el, input, tooltip } = mount();
    expect(el.style.getPropertyValue("--ar-slider-progress")).toBe("70%");
    expect(input.getAttribute("aria-valuetext")).toBe("70%");
    expect(tooltip.textContent).toBe("70%");
  });

  it("updates fill and value text on input and server patches", () => {
    const { el, input, tooltip } = mount();
    input.value = "45";
    input.dispatchEvent(new Event("input", { bubbles: true }));

    expect(el.style.getPropertyValue("--ar-slider-progress")).toBe("45%");
    expect(input.getAttribute("aria-valuetext")).toBe("45%");
    expect(tooltip.textContent).toBe("45%");

    input.value = "90";
    hook.updated();
    expect(el.style.getPropertyValue("--ar-slider-progress")).toBe("90%");
  });

  it("sets a mark value, emits input, and restores focus", () => {
    const { el, input, tooltip } = mount();
    el.querySelector("[data-slider-mark]").click();

    expect(input.value).toBe("25");
    expect(el.style.getPropertyValue("--ar-slider-progress")).toBe("25%");
    expect(tooltip.textContent).toBe("25%");
    expect(document.activeElement).toBe(input);
  });
});
