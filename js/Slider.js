import { Component } from "./component.js";
import { createMachineHook } from "./machine.js";

class Slider extends Component {
  init() {
    this.listen(this.el, "input", (event) => {
      if (event.target.matches("[data-slider-input]")) this.sync();
    });

    this.listen(this.el, "click", (event) => {
      const mark = event.target.closest("[data-slider-mark]");
      if (!mark || !this.el.contains(mark) || mark.disabled) return;

      const input = this.el.querySelector("[data-slider-input]");
      if (!input || input.disabled) return;
      input.value = mark.dataset.sliderMark;
      input.dispatchEvent(new Event("input", { bubbles: true }));
      input.focus({ preventScroll: true });
    });

    this.sync();
  }

  update() {
    this.sync();
  }

  sync() {
    const input = this.el.querySelector("[data-slider-input]");
    if (!input) return;

    const min = Number(input.min || 0);
    const max = Number(input.max || 100);
    const value = Number(input.value);
    const percentage = ((value - min) / (max - min)) * 100;
    const suffix = this.el.dataset.suffix || "";

    this.el.style.setProperty("--ar-slider-progress", `${percentage}%`);

    const tooltip = this.el.querySelector("[data-slider-tooltip]");
    if (tooltip) tooltip.textContent = `${input.value}${suffix}`;
    input.setAttribute("aria-valuetext", `${input.value}${suffix}`);
  }
}

export default createMachineHook(Slider);
