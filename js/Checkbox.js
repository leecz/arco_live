import { Component } from "./component.js";
import { createMachineHook } from "./machine.js";

class Checkbox extends Component {
  init() {
    this.serverIndeterminate = this.el.hasAttribute("data-indeterminate");
    this.indeterminate = this.serverIndeterminate;

    this.listen(this.el, "change", (event) => {
      if (event.target.matches("[data-checkbox-control]")) {
        this.indeterminate = event.target.indeterminate;
        this.applyIndeterminate();
      }
    });

    this.applyIndeterminate();
  }

  update() {
    const serverIndeterminate = this.el.hasAttribute("data-indeterminate");

    if (serverIndeterminate !== this.serverIndeterminate) {
      this.indeterminate = serverIndeterminate;
      this.serverIndeterminate = serverIndeterminate;
    }

    this.applyIndeterminate();
  }

  applyIndeterminate() {
    const input = this.el.querySelector("[data-checkbox-control]");
    if (!input) return;

    input.indeterminate = this.indeterminate;

    if (this.indeterminate) {
      input.setAttribute("aria-checked", "mixed");
    } else {
      input.removeAttribute("aria-checked");
    }
  }
}

export default createMachineHook(Checkbox);
