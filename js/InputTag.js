import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

function decode(value) {
  return decodeURIComponent(value.replace(/\+/g, " "));
}

class InputTag extends Component {
  init() {
    this.input = this.el.querySelector("[data-part='input']");
    this.values = this.readValues();
    this.serverValue = this.el.dataset.value || "";
    this.collapsed = true;

    this.listen(this.el, "click", (event) => this.onClick(event), { capture: true });
    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(this.el, "input", (event) => {
      if (event.target !== this.input) return;
      this.renderClear();
      const eventName = this.el.dataset.onInputChange;
      if (eventName) this.hook.pushEvent(eventName, { value: this.input.value });
    });
    this.listen(this.el, "paste", (event) => this.onPaste(event));
    this.listen(this.el, "focusout", (event) => {
      if (dataEnabled(this.el.dataset.addOnBlur) && !this.el.contains(event.relatedTarget)) this.add(this.input.value);
    });
    this.listen(this.el, "focusin", () => {
      if (!this.disabled() && !this.readonly()) this.input.focus({ preventScroll: true });
    });

    this.renderClear();
    this.renderCollapsed();
  }

  update() {
    const value = this.el.dataset.value || "";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.values = this.readValues();
      this.rebuildTags();
    }
    this.renderClear();
    this.renderCollapsed();
  }

  readValues() {
    const value = this.el.dataset.value || "";
    return value ? value.split("\u001f").map(decode) : [];
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  readonly() {
    return dataEnabled(this.el.dataset.readonly) || this.disabled();
  }

  onClick(event) {
    const close = event.target.closest("[data-part='close']");
    if (close && this.el.contains(close)) {
      event.preventDefault();
      const tag = close.closest(".ar-tag");
      const tags = Array.from(this.el.querySelectorAll(".ar-tag"));
      const index = tags.indexOf(tag);
      if (index >= 0 && !this.readonly()) this.remove(index);
      return;
    }

    const clear = event.target.closest("[data-part='clear']");
    if (clear && this.el.contains(clear)) {
      event.preventDefault();
      this.clear();
      return;
    }

    const expander = event.target.closest("[data-part='expander']");
    if (expander && this.el.contains(expander)) {
      event.preventDefault();
      this.collapsed = !this.collapsed;
      this.renderCollapsed();
      return;
    }

    if (!event.target.closest("button") && !this.readonly()) this.input.focus({ preventScroll: true });
  }

  onKeydown(event) {
    if (event.target !== this.input || this.readonly() || event.isComposing) return;
    if (event.key === "Enter") {
      event.preventDefault();
      this.add(this.input.value);
      return;
    }
    if (event.key === "Backspace" && this.input.value === "" && this.values.length) {
      event.preventDefault();
      this.remove(this.values.length - 1);
      return;
    }
    if (this.separators().includes(event.key)) {
      event.preventDefault();
      this.add(this.input.value);
    }
  }

  onPaste(event) {
    if (this.readonly() || !dataEnabled(this.el.dataset.split)) return;
    event.preventDefault();
    const text = event.clipboardData?.getData("text") || "";
    for (const value of this.split(text)) this.add(value);
  }

  separators() {
    const value = this.el.dataset.tokenSeparators || ",";
    return value.split("\u001f").map(decode).filter(Boolean);
  }

  split(text) {
    let values = [String(text || "")];
    for (const separator of this.separators()) {
      values = values.flatMap((value) => value.split(separator));
    }
    return values.map((value) => value.trim()).filter(Boolean);
  }

  add(text) {
    if (this.readonly()) return;
    for (const value of this.split(text)) {
      if (this.maxTags() !== null && this.values.length >= this.maxTags()) continue;
      if (dataEnabled(this.el.dataset.unique) && this.values.includes(value)) continue;
      this.values.push(value);
      const expander = this.el.querySelector("[data-part='expander']") || this.input;
      expander.before(this.createTag(value, this.values.length - 1));
      this.input.value = "";
      const event = this.el.dataset.onAdd;
      if (event) this.hook.pushEvent(event, { value });
      this.emitChange("add");
    }
    this.input.focus({ preventScroll: true });
    this.sync();
  }

  remove(index) {
    if (this.readonly() || !this.values[index]) return;
    const [value] = this.values.splice(index, 1);
    const tag = this.el.querySelectorAll(".ar-tag")[index];
    if (tag) tag.remove();
    const event = this.el.dataset.onRemove;
    if (event) this.hook.pushEvent(event, { value, index });
    this.emitChange("remove");
    this.input.focus({ preventScroll: true });
    this.sync();
  }

  clear() {
    if (this.readonly()) return;
    this.values = [];
    this.input.value = "";
    this.el.querySelectorAll(".ar-tag").forEach((tag) => tag.remove());
    const event = this.el.dataset.onClear;
    if (event) this.hook.pushEvent(event, {});
    this.emitChange("clear");
    this.input.focus({ preventScroll: true });
    this.sync();
  }

  maxTags() {
    const value = this.el.dataset.maxTags;
    return value === undefined || value === "" ? null : Number(value);
  }

  emitChange(reason) {
    const event = this.el.dataset.onChange;
    if (event) this.hook.pushEvent(event, { value: [...this.values], reason });
  }

  sync() {
    this.syncHidden();
    this.renderClear();
    this.renderCollapsed();
  }

  syncHidden() {
    this.el.querySelectorAll("[data-part='hidden-input']").forEach((input) => input.remove());
    const name = this.el.dataset.name;
    if (!name) return;
    const control = this.el.querySelector("[data-part='control']");
    for (const value of this.values) {
      const input = document.createElement("input");
      input.type = "hidden";
      input.name = name;
      input.value = value;
      input.dataset.part = "hidden-input";
      this.el.insertBefore(input, control);
    }
  }

  renderClear() {
    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = this.readonly() || (this.values.length === 0 && this.input.value === "");
    if (this.el.dataset.required !== undefined) this.input.required = dataEnabled(this.el.dataset.required) && this.values.length === 0;
  }

  renderCollapsed() {
    const max = this.el.dataset.maxTagCount;
    const tags = Array.from(this.el.querySelectorAll(".ar-tag"));
    tags.forEach((tag, index) => {
      tag.dataset.collapsed = String(this.collapsed && max !== undefined && max !== "" && index >= Number(max));
    });
    let expander = this.el.querySelector("[data-part='expander']");
    if (!expander && max !== undefined && max !== "" && tags.length > Number(max)) {
      expander = document.createElement("button");
      expander.type = "button";
      expander.className = "ar-input-tag-expander";
      expander.dataset.part = "expander";
      this.input.before(expander);
    }
    if (!expander) return;
    const hidden = max === undefined || max === "" ? 0 : Math.max(0, tags.length - Number(max));
    expander.hidden = !this.collapsed || hidden === 0;
    expander.textContent = this.collapsed ? `+${hidden}` : this.el.dataset.collapseLabel;
    expander.setAttribute("aria-label", this.collapsed ? this.el.dataset.expandLabel : this.el.dataset.collapseLabel);
  }

  rebuildTags() {
    this.el.querySelectorAll(".ar-tag").forEach((tag) => tag.remove());
    const input = this.el.querySelector("[data-part='expander']") || this.input;
    this.values.forEach((value, index) => input.before(this.createTag(value, index)));
    this.syncHidden();
  }

  createTag(value, index) {
    const tag = document.createElement("div");
    tag.className = "ar-tag";
    tag.dataset.size = "small";
    tag.dataset.bordered = "true";
    tag.dataset.index = String(index);
    tag.dataset.tagValue = value;
    const content = document.createElement("span");
    content.className = "ar-tag-content";
    content.textContent = value;
    tag.appendChild(content);
    const close = document.createElement("button");
    close.type = "button";
    close.className = "ar-tag-close";
    close.dataset.part = "close";
    close.setAttribute("aria-label", `删除标签 ${value}`);
    close.textContent = "×";
    close.hidden = this.readonly();
    tag.appendChild(close);
    return tag;
  }
}

export default {
  mounted() {
    this.inputTag = new InputTag(this.el, this);
    this.inputTag.init();
  },
  updated() {
    this.inputTag.update();
  },
  destroyed() {
    this.inputTag.destroy();
    delete this.inputTag;
  },
};
