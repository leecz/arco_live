import { Component } from "./component.js";

class VerificationCode extends Component {
  init() {
    this.input = this.el.querySelector("[data-part='input']");
    this.serverValue = this.el.dataset.value || "";
    this.lastValue = this.normalize(this.input.value);
    this.internal = false;
    this.input.value = this.lastValue;
    this.input.maxLength = this.length();

    this.listen(this.input, "input", (event) => {
      if (!this.internal) this.onInput(event);
    });
    this.listen(this.input, "beforeinput", (event) => this.onBeforeInput(event));
    this.listen(this.input, "paste", (event) => this.onPaste(event));
    this.listen(this.input, "focus", () => this.onFocus());
    this.listen(this.input, "click", (event) => this.onClick(event));
    this.listen(this.input, "keyup", () => this.renderActive());
    this.listen(this.input, "select", () => this.renderActive());
    this.listen(this.input, "blur", () => this.renderActive());

    this.renderCells();
  }

  update() {
    this.input.maxLength = this.length();
    const value = this.el.dataset.value || "";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.lastValue = this.normalize(value);
      this.input.value = this.lastValue;
    } else if (this.input.value.length > this.length()) {
      this.lastValue = this.normalize(this.input.value);
      this.input.value = this.lastValue;
    }
    this.renderCells();
  }

  length() {
    return Math.max(1, Number(this.el.dataset.length || 6));
  }

  format() {
    return this.el.dataset.format || "numeric";
  }

  editable() {
    return !this.input.disabled && !this.input.readOnly;
  }

  cells() {
    return Array.from(this.el.querySelectorAll("[data-part='cell']"));
  }

  normalize(value) {
    let characters = Array.from(String(value ?? ""));
    if (this.format() === "numeric") {
      characters = characters.filter((character) => /[0-9]/.test(character));
    } else if (this.format() === "alphanumeric") {
      characters = characters.filter((character) => /[A-Za-z0-9]/.test(character));
    } else {
      characters = characters.filter((character) => !/\s/.test(character));
    }
    return characters.slice(0, this.length()).join("");
  }

  onBeforeInput(event) {
    if (!this.editable() || event.isComposing || event.inputType !== "insertText") return;
    if (this.input.selectionStart !== this.input.selectionEnd) return;
    const index = this.input.selectionStart;
    if (index < this.input.value.length) this.input.setSelectionRange(index, index + 1);
  }

  onInput() {
    const previous = this.lastValue;
    const caret = this.input.selectionStart;
    const value = this.normalize(this.input.value);
    if (value !== this.input.value) {
      this.input.value = value;
      const nextCaret = Math.min(caret, value.length);
      this.input.setSelectionRange(nextCaret, nextCaret);
    }
    this.lastValue = value;
    this.renderCells();
    this.emit(previous, value, "input");
  }

  onPaste(event) {
    event.preventDefault();
    if (!this.editable()) return;
    const text = event.clipboardData?.getData("text") || "";
    const start = this.input.selectionStart ?? this.input.value.length;
    const end = this.input.selectionEnd ?? start;
    const value = `${this.input.value.slice(0, start)}${text}${this.input.value.slice(end)}`;
    const pastedLength = Array.from(this.normalize(text)).length;
    this.commit(value, "paste");
    const caret = Math.min(start + pastedLength, this.input.value.length);
    this.input.setSelectionRange(caret, caret);
    this.renderActive();
  }

  onFocus() {
    if (!this.editable()) {
      this.renderActive();
      return;
    }
    const caret = Math.min(this.input.value.length, this.length() - 1);
    this.input.setSelectionRange(caret, caret);
    this.renderActive();
  }

  onClick(event) {
    if (!this.editable()) return;
    const cells = this.cells();
    if (cells.length === 0) return;
    const nearest = cells.reduce((best, cell, index) => {
      const rect = cell.getBoundingClientRect();
      const distance = Math.abs(event.clientX - (rect.left + rect.width / 2));
      return !best || distance < best.distance ? { index, distance } : best;
    }, null);
    const caret = Math.min(nearest.index, this.input.value.length);
    this.input.setSelectionRange(caret, caret);
    this.renderActive();
  }

  commit(value, reason) {
    const previous = this.lastValue;
    const next = this.normalize(value);
    this.internal = true;
    this.input.value = next;
    this.input.dispatchEvent(new Event("input", { bubbles: true }));
    this.input.dispatchEvent(new Event("change", { bubbles: true }));
    this.internal = false;
    this.lastValue = next;
    this.renderCells();
    this.emit(previous, next, reason);
  }

  emit(previous, value, reason) {
    if (previous === value) return;
    const change = this.el.dataset.onChange;
    if (change) this.hook.pushEvent(change, { value, reason });
    if (Array.from(value).length === this.length()) {
      const finish = this.el.dataset.onFinish;
      if (finish) this.hook.pushEvent(finish, { value });
    }
  }

  renderCells() {
    const characters = Array.from(this.input.value);
    const masked = this.el.dataset.masked === "true";
    this.cells().forEach((cell, index) => {
      const character = characters[index] || "";
      cell.textContent = character && masked ? "•" : character;
      cell.dataset.filled = String(Boolean(character));
    });
    this.renderActive();
  }

  renderActive() {
    const focused = document.activeElement === this.input;
    const start = this.input.selectionStart ?? 0;
    const end = this.input.selectionEnd ?? start;
    const activeIndex = Math.min(start, this.length() - 1);

    this.cells().forEach((cell, index) => {
      if (focused && start === end && index === activeIndex) {
        cell.setAttribute("data-active", "");
      } else {
        cell.removeAttribute("data-active");
      }
      if (focused && start !== end && index >= Math.min(start, end) && index < Math.max(start, end)) {
        cell.setAttribute("data-selected", "");
      } else {
        cell.removeAttribute("data-selected");
      }
    });
  }
}

export default {
  mounted() {
    this.verificationCode = new VerificationCode(this.el, this);
    this.verificationCode.init();
  },

  updated() {
    this.verificationCode.update();
  },

  destroyed() {
    this.verificationCode.destroy();
    delete this.verificationCode;
  },
};
