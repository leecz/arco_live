import { Component } from "./component.js";
import { createMachineHook } from "./machine.js";

const TWO_CHINESE_CHARACTERS = /^[\u4e00-\u9fa5]{2}$/u;

class Button extends Component {
  init() {
    this.listen(
      this.el,
      "click",
      (event) => {
        const disabled =
          this.el.disabled || this.el.getAttribute("data-disabled") === "true";
        const loading = this.el.getAttribute("data-loading") === "true";

        if (disabled || loading) {
          event.preventDefault();
          event.stopImmediatePropagation();
        }
      },
      { capture: true },
    );

    this.update();
  }

  update() {
    const enabled = this.el.getAttribute("data-auto-insert-space") !== "false";
    const text = this.el.textContent.trim();

    if (enabled && TWO_CHINESE_CHARACTERS.test(text)) {
      this.el.setAttribute("data-two-chinese-chars", "true");
    } else {
      this.el.removeAttribute("data-two-chinese-chars");
    }
  }
}

export default createMachineHook(Button);
