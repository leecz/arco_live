import { Component } from "./component.js";

function enabled(value) {
  return value === "" || value === "true";
}

function decode(value) {
  return decodeURIComponent(value.replace(/\+/g, " "));
}

class Mentions extends Component {
  init() {
    this.input = this.el.querySelector("[data-part='textarea']");
    this.serverValue = this.el.dataset.value || "";
    this.measure = null;
    this.open = false;
    this.activeIndex = -1;
    this.clearRequested = false;
    this.selecting = false;
    this.composing = false;

    this.listen(this.input, "focus", () => {
      if (!this.restoringFocus) this.syncMeasure("focus", false);
    });
    this.listen(this.input, "input", (event) => {
      if (this.selecting) return;
      const reason = this.clearRequested ? "clear" : "input";
      this.clearRequested = false;
      this.updateState();
      this.emitChange(reason);
      if (reason === "clear") {
        const clear = this.el.dataset.onClear;
        if (clear) this.hook.pushEvent(clear, {});
      }
      if (this.composing || event.isComposing) return;
      this.syncMeasure(reason, reason !== "clear");
    });
    this.listen(this.input, "compositionstart", () => {
      this.composing = true;
    });
    this.listen(this.input, "compositionend", () => {
      this.composing = false;
      this.syncMeasure("composition", true);
    });
    this.listen(this.input, "keydown", (event) => this.onKeydown(event));
    this.listen(this.input, "keyup", (event) => {
      const caretKeys = ["ArrowLeft", "ArrowRight", "Home", "End"];
      if (caretKeys.includes(event.key) || (!this.open && ["ArrowUp", "ArrowDown"].includes(event.key))) {
        this.syncMeasure("caret", true);
      }
    });
    this.listen(this.input, "click", () => this.syncMeasure("caret", false));
    this.listen(this.el, "pointerdown", (event) => {
      const target = event.target.closest("[data-part='option'], [data-part='clear']");
      if (target && this.el.contains(target)) event.preventDefault();
    });
    this.listen(this.el, "click", (event) => {
      const clear = event.target.closest("[data-part='clear']");
      if (clear && this.el.contains(clear)) {
        event.preventDefault();
        this.clear();
        return;
      }

      const option = event.target.closest("[data-part='option']");
      if (option && this.el.contains(option) && !this.disabled(option)) {
        event.preventDefault();
        this.select(option);
      }
    });
    this.listen(this.el, "mousemove", (event) => {
      const option = event.target.closest("[data-part='option']");
      if (!option || !this.el.contains(option) || this.disabled(option) || option.hidden) return;
      this.setActive(this.items().indexOf(option));
    });
    this.listen(this.el, "focusout", (event) => {
      if (this.open && !this.el.contains(event.relatedTarget)) this.setOpen(false, "blur");
    });
    this.listen(document, "click", (event) => {
      if (this.open && !this.el.contains(event.target)) this.setOpen(false, "outside");
    });

    this.renderOptions();
    this.updateState();
    this.filterOptions();
  }

  update() {
    const value = this.el.dataset.value || "";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.input.value = value;
    }

    this.renderOptions();
    this.updateState();
    if (this.open) {
      this.syncMeasure("update", false);
    } else {
      this.filterOptions();
    }
    if (!this.editable() && this.open) this.setOpen(false, "disabled", false);
  }

  editable() {
    return !enabled(this.el.dataset.disabled) && !enabled(this.el.dataset.readonly);
  }

  disabled(option) {
    return enabled(option.dataset.disabled);
  }

  items() {
    return Array.from(this.el.querySelectorAll("[data-part='option']"));
  }

  enabledItems() {
    return this.items().filter((option) => !option.hidden && !this.disabled(option));
  }

  prefixes() {
    const value = this.el.dataset.prefixes || "";
    return value.split("\u001f").map(decode).filter(Boolean);
  }

  renderOptions() {
    this.items().forEach((option, index) => {
      option.id = `${this.el.id}-option-${index}`;
      option.setAttribute("role", "option");
      option.setAttribute("aria-disabled", String(this.disabled(option)));
    });
  }

  findMeasure() {
    if (!this.editable() || this.input.selectionStart !== this.input.selectionEnd) return null;
    const caret = this.input.selectionEnd;
    const before = this.input.value.slice(0, caret);
    let match = { start: -1, prefix: "" };

    for (const prefix of this.prefixes()) {
      const start = before.lastIndexOf(prefix);
      if (start > match.start || (start === match.start && prefix.length > match.prefix.length)) {
        match = { start, prefix };
      }
    }

    if (match.start < 0) return null;
    const query = before.slice(match.start + match.prefix.length);
    const split = this.el.dataset.split || "";
    if ((split && query.includes(split)) || /[\r\n]/.test(query)) return null;
    return { ...match, query, caret };
  }

  syncMeasure(reason, emitSearch) {
    this.measure = this.findMeasure();
    if (!this.measure) {
      if (this.open) this.setOpen(false, reason);
      return;
    }

    this.filterOptions();
    this.setOpen(true, reason);
    if (emitSearch) {
      const event = this.el.dataset.onSearch;
      if (event) this.hook.pushEvent(event, { value: this.measure.query, prefix: this.measure.prefix });
    }
  }

  filterOptions() {
    const filter = enabled(this.el.dataset.filterOption);
    const strict = enabled(this.el.dataset.strict);
    const source = this.measure?.query || "";
    const query = strict ? source : source.toLowerCase();
    let visible = 0;

    for (const option of this.items()) {
      const value = option.dataset.value || "";
      const candidate = strict ? value : value.toLowerCase();
      option.hidden = !this.measure || (filter && !candidate.includes(query));
      if (!option.hidden) visible += 1;
    }

    const empty = this.el.querySelector("[data-part='empty']");
    if (empty) empty.hidden = visible > 0;
  }

  setOpen(open, reason, notify = true) {
    open = Boolean(open) && this.measure && this.editable();
    const changed = this.open !== open;
    this.open = open;
    if (open) this.filterOptions();

    const listbox = this.el.querySelector("[data-part='listbox']");
    const positioner = this.el.querySelector("[data-part='positioner']");
    if (listbox) {
      listbox.hidden = !open;
      listbox.dataset.state = open ? "open" : "closed";
    }
    if (positioner) positioner.hidden = !open;
    this.input.setAttribute("aria-expanded", String(open));

    if (open) {
      const first = enabled(this.el.dataset.defaultActiveFirstOption)
        ? this.enabledItems()[0]
        : undefined;
      this.setActive(first ? this.items().indexOf(first) : -1);
    } else {
      this.setActive(-1);
    }

    const event = this.el.dataset.onOpenChange;
    if (changed && notify && event) this.hook.pushEvent(event, { open, reason });
  }

  setActive(index) {
    const items = this.items();
    const active = items[index];
    this.activeIndex = active ? index : -1;

    for (const option of items) {
      option.removeAttribute("data-highlighted");
      option.setAttribute("aria-selected", "false");
    }
    if (!active) {
      this.input.removeAttribute("aria-activedescendant");
      return;
    }

    active.setAttribute("data-highlighted", "");
    active.setAttribute("aria-selected", "true");
    this.input.setAttribute("aria-activedescendant", active.id);
    active.scrollIntoView?.({ block: "nearest" });
  }

  moveActive(direction) {
    const items = this.enabledItems();
    if (items.length === 0) return;
    const current = items.indexOf(this.items()[this.activeIndex]);
    const next = current < 0
      ? direction > 0 ? 0 : items.length - 1
      : (current + direction + items.length) % items.length;
    this.setActive(this.items().indexOf(items[next]));
  }

  select(option) {
    const measure = this.measure || this.findMeasure();
    if (!this.editable() || !measure || option.hidden || this.disabled(option)) return;
    const value = option.dataset.value || "";
    const label = option.dataset.label || value;
    const split = this.el.dataset.split || "";
    const source = this.input.value;
    let head = source.slice(0, measure.start);
    let tail = source.slice(measure.caret);
    head += !head || head.endsWith(split) || head.endsWith("\n") ? "" : split;
    const tailSeparator = !tail || tail.startsWith(split) || tail.startsWith("\n") ? "" : split;
    const match = `${measure.prefix}${value}`;
    let caret = (head + match + tailSeparator).length;
    if (split && tail.startsWith(split)) caret += split.length;
    this.input.value = `${head}${match}${tailSeparator}${tail}`;

    this.selecting = true;
    this.input.dispatchEvent(new Event("input", { bubbles: true }));
    this.input.dispatchEvent(new Event("change", { bubbles: true }));
    this.selecting = false;
    this.updateState();
    this.measure = null;
    this.setOpen(false, "select");
    this.emitChange("select");

    const event = this.el.dataset.onSelect;
    if (event) this.hook.pushEvent(event, { value, label, prefix: measure.prefix });
    this.restoringFocus = true;
    this.input.focus({ preventScroll: true });
    this.input.setSelectionRange(caret, caret);
    this.restoringFocus = false;
  }

  clear() {
    if (!this.editable()) return;
    this.clearRequested = true;
    this.input.value = "";
    this.input.dispatchEvent(new Event("input", { bubbles: true }));
    this.input.dispatchEvent(new Event("change", { bubbles: true }));
    this.input.focus({ preventScroll: true });
    this.input.setSelectionRange(0, 0);
  }

  updateState() {
    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = this.input.value === "" || !this.editable();
    const count = this.el.querySelector("[data-part='current-count']");
    if (count) count.textContent = String(Array.from(this.input.value).length);
  }

  emitChange(reason) {
    const event = this.el.dataset.onChange;
    if (event) this.hook.pushEvent(event, { value: this.input.value, reason });
  }

  onKeydown(event) {
    if (event.defaultPrevented || event.isComposing || this.composing || !this.editable()) return;
    if (!this.open) return;

    if (event.key === "Escape") {
      event.preventDefault();
      this.setOpen(false, "escape");
      return;
    }

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      this.moveActive(event.key === "ArrowDown" ? 1 : -1);
      return;
    }

    if (event.key === "Enter") {
      const active = this.items()[this.activeIndex];
      if (active && !active.hidden && !this.disabled(active)) {
        event.preventDefault();
        this.select(active);
      }
      return;
    }

    if (event.key === "Tab") this.setOpen(false, "tab");
  }
}

export default {
  mounted() {
    this.mentions = new Mentions(this.el, this);
    this.mentions.init();
  },

  updated() {
    this.mentions.update();
  },

  destroyed() {
    this.mentions.destroy();
    delete this.mentions;
  },
};
