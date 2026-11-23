import { Component } from "./component.js";
import { createMachineHook } from "./machine.js";

class Input extends Component {
  init() {
    this.serverVisibility = this.el.dataset.visibility;
    this.visible = this.serverVisibility === "true";

    this.listen(this.el, "input", (event) => {
      if (event.target.matches("[data-input-control]")) this.updateState();
    });

    this.listen(this.el, "click", (event) => {
      const clear = event.target.closest("[data-input-clear]");
      if (clear && this.el.contains(clear)) {
        this.clearValue();
        return;
      }

      const toggle = event.target.closest("[data-input-password-toggle]");
      if (toggle && this.el.contains(toggle)) this.togglePassword();
    });

    this.updateState();
  }

  update() {
    const serverVisibility = this.el.dataset.visibility;
    if (serverVisibility !== this.serverVisibility) {
      this.visible = serverVisibility === "true";
      this.serverVisibility = serverVisibility;
    }

    this.updateState();
  }

  input() {
    return this.el.querySelector("[data-input-control]");
  }

  clearValue() {
    const input = this.input();
    if (!input || input.disabled || input.readOnly) return;

    if (this.el.hasAttribute("data-clear-local")) {
      input.value = "";
      input.dispatchEvent(new Event("input", { bubbles: true }));
      input.dispatchEvent(new Event("change", { bubbles: true }));
    }

    input.focus();
    this.updateState();
  }

  togglePassword() {
    this.visible = !this.visible;
    this.updateState();
    this.input()?.focus();
  }

  updateState() {
    const input = this.input();
    if (!input) return;

    const clear = this.el.querySelector("[data-input-clear]");
    if (clear) clear.hidden = input.value.length === 0;

    const count = this.el.querySelector("[data-input-current-count]");
    if (count) count.textContent = String(Array.from(input.value).length);

    const toggle = this.el.querySelector("[data-input-password-toggle]");
    if (toggle) {
      input.type = this.visible ? "text" : "password";
      this.el.setAttribute("data-password-visible", String(this.visible));
      toggle.setAttribute("aria-pressed", String(this.visible));
      toggle.setAttribute(
        "aria-label",
        this.visible ? this.el.dataset.hideLabel : this.el.dataset.showLabel,
      );
    }
  }
}

export default createMachineHook(Input);
