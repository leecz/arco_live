import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

function decimalPlaces(value) {
  const text = String(value);
  const [, decimal = ""] = text.split(".");
  return decimal.length;
}

class InputNumber extends Component {
  init() {
    this.serverValue = this.el.dataset.value || "";
    this.lastChange = this.serverValue;
    this.internal = false;

    this.listen(this.el, "click", (event) => {
      const button = event.target.closest("[data-part='increase'], [data-part='decrease']");
      if (button && this.el.contains(button)) {
        event.preventDefault();
        this.step(button.dataset.part === "increase" ? 1 : -1);
      }
    });

    this.listen(this.el, "keydown", (event) => {
      if (event.target !== this.input() || event.isComposing) return;
      if (event.key === "ArrowUp" || event.key === "ArrowDown") {
        event.preventDefault();
        this.step(event.key === "ArrowUp" ? 1 : -1);
      }
    });

    this.listen(this.el, "input", (event) => {
      if (event.target !== this.input() || this.internal) return;
      this.updateButtons();
      this.emit("input", event.target.value, "manual");
    });

    this.listen(this.el, "change", (event) => {
      if (event.target === this.input() && !this.internal) this.commit("manual");
    });

    this.updateButtons();
  }

  update() {
    const value = this.el.dataset.value || "";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.lastChange = value;
      this.input().value = this.el.dataset.displayValue || "";
    }
    this.updateButtons();
  }

  input() {
    return this.el.querySelector("input[type='number']");
  }

  number(value = this.input().value) {
    if (String(value).trim() === "") return null;
    const number = Number(value);
    return Number.isFinite(number) ? number : null;
  }

  configNumber(name) {
    return this.number(this.el.dataset[name] || "");
  }

  disabled() {
    return (
      dataEnabled(this.el.dataset.disabled) ||
      dataEnabled(this.el.dataset.readonly) ||
      this.input().disabled ||
      this.input().readOnly
    );
  }

  normalize(value) {
    if (value === "") return "";
    let number = Number(value);
    const min = this.configNumber("min");
    const max = this.configNumber("max");
    if (min !== null) number = Math.max(min, number);
    if (max !== null) number = Math.min(max, number);
    return this.format(number);
  }

  format(number) {
    const precision = this.el.dataset.precision;
    if (precision !== undefined && precision !== "") return number.toFixed(Number(precision));
    const places = Math.max(decimalPlaces(number), decimalPlaces(this.el.dataset.step || 1));
    return Number(number.toFixed(places)).toString();
  }

  step(direction) {
    if (this.disabled()) return;
    const input = this.input();
    const current = this.number();
    let value;

    if (current === null) {
      const min = this.configNumber("min");
      const max = this.configNumber("max");
      value = min !== null && (min > 0 || (max !== null && max < 0)) ? min : 0;
    } else {
      value = current + direction * Number(this.el.dataset.step || 1);
    }

    this.setValue(this.normalize(value), direction > 0 ? "increase" : "decrease");
    input.focus({ preventScroll: true });
  }

  commit(reason) {
    const value = this.normalize(this.input().value);
    if (value === this.lastChange) {
      this.input().value = value;
      this.updateButtons();
      return;
    }
    this.setValue(value, reason);
  }

  setValue(value, reason) {
    if (value === this.lastChange) {
      this.updateButtons();
      return;
    }

    const input = this.input();
    input.value = value;
    this.lastChange = value;
    this.internal = true;
    input.dispatchEvent(new Event("input", { bubbles: true }));
    input.dispatchEvent(new Event("change", { bubbles: true }));
    this.internal = false;
    this.emit("input", value, reason);
    this.emit("change", value, reason);
    this.updateButtons();
  }

  emit(kind, value, reason) {
    const event = this.el.dataset[kind === "change" ? "onChange" : "onInput"];
    if (!event) return;
    const normalized = value === "" ? "" : this.normalize(value);
    const payloadValue = dataEnabled(this.el.dataset.strictMode)
      ? normalized
      : this.number(normalized);
    this.hook.pushEvent(event, {
      id: this.input().id,
      name: this.input().name,
      value: payloadValue,
      reason,
    });
  }

  updateButtons() {
    const value = this.number();
    const min = this.configNumber("min");
    const max = this.configNumber("max");
    const disabled = this.disabled();

    for (const [direction, limited] of [
      ["increase", max !== null && value !== null && value >= max],
      ["decrease", min !== null && value !== null && value <= min],
    ]) {
      const button = this.el.querySelector(`[data-part='${direction}']`);
      if (button) button.disabled = disabled || limited;
    }
  }
}

export default {
  mounted() {
    this.inputNumber = new InputNumber(this.el, this);
    this.inputNumber.init();
  },

  updated() {
    this.inputNumber.update();
  },

  destroyed() {
    this.inputNumber.destroy();
    delete this.inputNumber;
  },
};
