import { Component } from "./component.js";
import { createMachineHook } from "./machine.js";

let polyfillPromise;

function loadSwitchPolyfill() {
  if (!("switch" in HTMLInputElement.prototype)) {
    polyfillPromise ||= import("input-switch-polyfill").catch((error) => {
      console.error("Failed to load the switch polyfill", error);
    });
  }

  return polyfillPromise;
}

class Switch extends Component {
  init() {
    const input = this.el.querySelector("input[type='checkbox']");
    if (input) input.setAttribute("role", "switch");
    this.ready = loadSwitchPolyfill();
  }
}

export default createMachineHook(Switch);
