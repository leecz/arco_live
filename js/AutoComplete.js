import { Component } from "./component.js";

function enabled(value) {
  return value === "" || value === "true";
}

class AutoComplete extends Component {
  init() {
    this.input = this.el.querySelector("[data-input-control]");
    this.serverValue = this.el.dataset.value || "";
    this.serverOpen = this.el.dataset.open;
    this.open = false;
    this.activeIndex = -1;
    this.clearRequested = false;

    this.listen(this.input, "focus", () => {
      if (!this.restoringFocus && enabled(this.el.dataset.openOnFocus)) {
        this.setOpen(true, "focus");
      }
    });
    this.listen(this.el, "input", (event) => {
      if (event.target !== this.input) return;
      const reason = this.clearRequested ? "clear" : "input";
      this.clearRequested = false;
      this.filterOptions();
      this.setOpen(true, reason);
      this.emitInput(reason);
    });
    this.listen(this.el, "click", (event) => {
      const clear = event.target.closest("[data-input-clear]");
      if (clear && this.el.contains(clear)) this.clearRequested = true;
    }, { capture: true });
    this.listen(this.el, "pointerdown", (event) => {
      const option = event.target.closest("[data-part='option']");
      if (option && this.el.contains(option)) event.preventDefault();
    });
    this.listen(this.el, "click", (event) => {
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
    this.listen(this.input, "keydown", (event) => this.onKeydown(event));
    this.listen(document, "click", (event) => {
      if (this.open && !this.el.contains(event.target)) this.setOpen(false, "outside");
    });

    this.renderOptions();
    this.filterOptions();
    const initialOpen = this.serverOpen === undefined
      ? enabled(this.el.dataset.defaultOpen)
      : this.serverOpen === "true";
    this.setOpen(initialOpen, "mount", false);
  }

  update() {
    const value = this.el.dataset.value || "";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.input.value = value;
    }

    this.renderOptions();
    this.filterOptions();

    const serverOpen = this.el.dataset.open;
    if (serverOpen !== this.serverOpen) {
      this.serverOpen = serverOpen;
      if (serverOpen !== undefined) this.setOpen(serverOpen === "true", "server", false);
    } else if (this.open) {
      this.ensureActive();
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

  renderOptions() {
    this.items().forEach((option, index) => {
      option.id = `${this.el.id}-option-${index}`;
      option.setAttribute("role", "option");
      option.setAttribute("aria-disabled", String(this.disabled(option)));
    });
  }

  filterOptions() {
    const filter = enabled(this.el.dataset.filterOption);
    const strict = enabled(this.el.dataset.strict);
    const source = this.input.value;
    const query = strict ? source : source.toLowerCase();
    let visible = 0;

    for (const option of this.items()) {
      const value = option.dataset.value || "";
      const candidate = strict ? value : value.toLowerCase();
      option.hidden = filter && !candidate.includes(query);
      option.setAttribute("aria-selected", String(source === value));
      if (!option.hidden) visible += 1;
    }

    const empty = this.el.querySelector("[data-part='empty']");
    if (empty) empty.hidden = visible > 0;
  }

  setOpen(open, reason, notify = true) {
    open = Boolean(open) && this.editable();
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

    for (const option of items) option.removeAttribute("data-highlighted");
    if (!active) {
      this.input.removeAttribute("aria-activedescendant");
      return;
    }

    active.setAttribute("data-highlighted", "");
    this.input.setAttribute("aria-activedescendant", active.id);
    active.scrollIntoView?.({ block: "nearest" });
  }

  ensureActive() {
    const current = this.items()[this.activeIndex];
    if (current && !current.hidden && !this.disabled(current)) return;
    const first = enabled(this.el.dataset.defaultActiveFirstOption)
      ? this.enabledItems()[0]
      : undefined;
    this.setActive(first ? this.items().indexOf(first) : -1);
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
    if (!this.editable() || option.hidden || this.disabled(option)) return;
    const value = option.dataset.value || "";
    const label = option.dataset.label || value;
    this.input.value = value;
    this.input.dispatchEvent(new Event("change", { bubbles: true }));
    this.emitChange("select");

    const event = this.el.dataset.onSelect;
    if (event) this.hook.pushEvent(event, { value, label });

    if (enabled(this.el.dataset.closeOnSelect)) {
      this.setOpen(false, "select");
    } else {
      this.filterOptions();
      this.ensureActive();
    }
    this.restoringFocus = true;
    this.input.focus({ preventScroll: true });
    this.restoringFocus = false;
  }

  emitInput(reason) {
    const value = this.input.value;
    const search = this.el.dataset.onSearch;
    if (search) this.hook.pushEvent(search, { value });
    this.emitChange(reason);
    if (reason === "clear") {
      const clear = this.el.dataset.onClear;
      if (clear) this.hook.pushEvent(clear, {});
    }
  }

  emitChange(reason) {
    const event = this.el.dataset.onChange;
    if (event) this.hook.pushEvent(event, { value: this.input.value, reason });
  }

  onKeydown(event) {
    if (event.defaultPrevented || event.isComposing || !this.editable()) return;

    if (event.key === "Escape" && this.open) {
      event.preventDefault();
      this.setOpen(false, "escape");
      return;
    }

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      if (!this.open) {
        this.setOpen(true, "keyboard");
      } else {
        this.moveActive(event.key === "ArrowDown" ? 1 : -1);
      }
      return;
    }

    if (event.key === "Enter" && this.open) {
      const active = this.items()[this.activeIndex];
      if (active && !active.hidden && !this.disabled(active)) {
        event.preventDefault();
        this.select(active);
      }
      return;
    }

    if ((event.key === "Home" || event.key === "End") && this.open) {
      event.preventDefault();
      const items = this.enabledItems();
      const target = event.key === "Home" ? items[0] : items[items.length - 1];
      if (target) this.setActive(this.items().indexOf(target));
      return;
    }

    if (event.key === "Tab" && this.open) this.setOpen(false, "tab");
  }
}

export default {
  mounted() {
    this.autoComplete = new AutoComplete(this.el, this);
    this.autoComplete.init();
  },

  updated() {
    this.autoComplete.update();
  },

  destroyed() {
    this.autoComplete.destroy();
    delete this.autoComplete;
  },
};
