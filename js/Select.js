import { Component } from "./component.js";

class Select extends Component {
  init() {
    this.value = this.readValue();
    this.serverValue = this.el.dataset.value || "";
    this.open = false;
    this.activeIndex = -1;
    this.api = {
      owner: this,
      get value() {
        return this.owner.values();
      },
      setValue: (value) => this.setValue(this.multiple() ? value : value[0] || ""),
      clearValue: () => this.clear(),
      setOpen: (open) => this.setOpen(open),
    };

    this.listen(this.el, "click", (event) => {
      const trigger = event.target.closest("[data-part='trigger']");
      if (trigger && this.el.contains(trigger) && !trigger.disabled) {
        event.preventDefault();
        this.setOpen(!this.open);
        trigger.focus({ preventScroll: true });
        return;
      }

      const clear = event.target.closest("[data-part='clear']");
      if (clear && this.el.contains(clear)) {
        event.preventDefault();
        this.clear();
        this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
        return;
      }

      const item = event.target.closest("[data-part='item']");
      if (item && this.el.contains(item) && !this.disabled(item)) {
        event.preventDefault();
        this.selectValue(item.dataset.value, true);
        if (!this.multiple()) {
          this.setOpen(false);
          this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
        }
      }
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(this.el, "mousemove", (event) => {
      const item = event.target.closest("[data-part='item']");
      if (!item || !this.el.contains(item) || this.disabled(item)) return;
      this.setActive(this.items().indexOf(item), false);
    });
    this.listen(document, "click", (event) => {
      if (this.open && !this.el.contains(event.target)) this.setOpen(false);
    });

    this.renderItems();
    this.setValue(this.value);
    this.syncDisabled();
    this.renderA11y();
    this.setOpen(this.el.hasAttribute("data-default-open"));
  }

  update() {
    const value = this.el.dataset.value || "";
    this.renderItems();
    this.syncDisabled();

    if (value !== this.serverValue) {
      this.setValue(this.readValue());
      this.serverValue = value;
    } else {
      this.renderValue();
    }

    if (this.open) this.setActive(Math.max(this.activeIndex, 0), false);
  }

  multiple() {
    return this.el.dataset.mode === "multiple";
  }

  readValue() {
    const value = this.el.dataset.value || "";
    if (!this.multiple()) return value;
    return value ? value.split(",").map((item) => decodeURIComponent(item)) : [];
  }

  values() {
    if (this.multiple()) return this.value;
    return this.value ? [this.value] : [];
  }

  syncDisabled() {
    const trigger = this.el.querySelector("[data-part='trigger']");
    if (!trigger) return;
    trigger.disabled = this.el.dataset.disabled === "" || this.el.dataset.disabled === "true";
  }

  renderA11y() {
    const trigger = this.el.querySelector("[data-part='trigger']");
    const content = this.el.querySelector("[data-part='content']");
    trigger?.setAttribute("role", "combobox");
    trigger?.setAttribute("aria-haspopup", "listbox");
    trigger?.setAttribute("aria-expanded", "false");
    content?.setAttribute("role", "listbox");
    content?.setAttribute("aria-multiselectable", String(this.multiple()));
  }

  items() {
    return Array.from(this.el.querySelectorAll("[data-part='item']")).map((el) => ({
      el,
      value: el.dataset.value,
      label: el.dataset.label,
    }));
  }

  disabled(item) {
    return item.dataset.disabled === "" || item.dataset.disabled === "true";
  }

  renderItems() {
    for (const [index, item] of this.items().entries()) {
      item.el.id ||= `${this.el.id}-option-${index}`;
      item.el.setAttribute("role", "option");
      item.el.setAttribute("aria-disabled", String(this.disabled(item.el)));
    }
  }

  renderValue() {
    const values = this.values();
    const selectedItems = this.items().filter((item) => values.includes(item.value));
    const wrapper = this.el.querySelector("[data-part='label-wrapper']");
    const label = this.el.querySelector("[data-part='label']");
    const placeholder = wrapper?.dataset.placeholder || "Select an option";

    if (this.multiple()) {
      if (label) {
        label.textContent = placeholder;
        label.hidden = values.length > 0;
      }
      const tags = this.el.querySelector("[data-part='tags']");
      if (tags) {
        tags.replaceChildren(
          ...selectedItems.map((item) => {
            const tag = document.createElement("span");
            tag.className = "ar-select-tag";
            tag.dataset.part = "tag";
            tag.dataset.value = item.value;
            tag.textContent = item.label;
            return tag;
          }),
        );
      }
    } else if (label) {
      label.textContent = selectedItems[0]?.label || placeholder;
    }

    wrapper?.setAttribute("data-placeholder-active", String(values.length === 0));

    for (const option of this.items()) {
      const selected = values.includes(option.value);
      option.el.setAttribute("aria-selected", String(selected));
      option.el.dataset.state = selected ? "checked" : "unchecked";
    }

    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = values.length === 0;
  }

  selectValue(value, emit = false) {
    if (!this.multiple()) {
      this.setValue(value, emit);
      return;
    }

    const values = this.values();
    const next = values.includes(value)
      ? values.filter((item) => item !== value)
      : [...values, value];
    this.setValue(next, emit);
  }

  setValue(value, emit = false) {
    this.value = this.multiple()
      ? [...new Set((Array.isArray(value) ? value : [value]).filter((item) => item != null && item !== "").map(String))]
      : value || "";

    const values = this.values();
    const selectedItems = this.items().filter((item) => values.includes(item.value));
    const select = this.el.querySelector("[data-part='hidden-select']");
    if (select) {
      for (const option of select.options) option.selected = values.includes(option.value);
    }
    this.renderValue();

    if (emit) {
      select?.dispatchEvent(new Event("change", { bubbles: true }));
      const event = this.el.dataset.onValueChange;
      if (event) {
        this.hook.pushEvent(event, {
          value: values,
          valueAsString: this.multiple()
            ? selectedItems.map((item) => item.label)
            : selectedItems[0]?.label || "",
        });
      }
    }
  }

  clear() {
    this.setValue(this.multiple() ? [] : "", true);
  }

  setOpen(open) {
    this.open = open;
    const content = this.el.querySelector("[data-part='content']");
    const positioner = this.el.querySelector("[data-part='positioner']");
    const trigger = this.el.querySelector("[data-part='trigger']");

    if (content) {
      content.hidden = !open;
      content.dataset.state = open ? "open" : "closed";
    }
    if (positioner) {
      positioner.hidden = !open;
      positioner.style.pointerEvents = open ? "auto" : "none";
      positioner.style.removeProperty("top");
      positioner.style.removeProperty("left");
      positioner.style.removeProperty("right");
      positioner.style.removeProperty("bottom");
      positioner.style.transform = "none";
      positioner.style.minWidth = "100%";
    }
    trigger?.setAttribute("aria-expanded", String(open));

    if (open) {
      const items = this.items().filter((item) => !this.disabled(item.el));
      const values = this.values();
      const selected = items.findIndex((item) => values.includes(item.value));
      this.setActive(selected >= 0 ? selected : 0);
    } else {
      this.setActive(-1, false);
    }
  }

  setActive(index, focus = true) {
    const items = this.items();
    this.activeIndex = index;

    for (const [itemIndex, item] of items.entries()) {
      if (itemIndex === index) {
        item.el.setAttribute("data-highlighted", "");
        this.el.querySelector("[data-part='trigger']")?.setAttribute(
          "aria-activedescendant",
          item.el.id,
        );
        if (focus) item.el.focus({ preventScroll: true });
      } else {
        item.el.removeAttribute("data-highlighted");
      }
    }

    if (index < 0) {
      this.el.querySelector("[data-part='trigger']")?.removeAttribute("aria-activedescendant");
    }
  }

  moveActive(direction) {
    const items = this.items().filter((item) => !this.disabled(item.el));
    if (items.length === 0) return;

    const current = items.findIndex((item) => item.el === items[this.activeIndex]?.el);
    const next =
      current < 0
        ? direction > 0
          ? 0
          : items.length - 1
        : (current + direction + items.length) % items.length;
    this.setActive(this.items().indexOf(items[next]));
  }

  onKeydown(event) {
    const trigger = event.target.closest("[data-part='trigger']");
    const item = event.target.closest("[data-part='item']");
    if ((!trigger && !item) || event.defaultPrevented) return;

    if (event.key === "Escape" && this.open) {
      event.preventDefault();
      this.setOpen(false);
      this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
      return;
    }

    if (event.key === "Enter") {
      event.preventDefault();
      if (this.open && item) {
        this.selectValue(item.dataset.value, true);
        if (!this.multiple()) {
          this.setOpen(false);
          this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
        }
      } else {
        this.setOpen(!this.open);
      }
      return;
    }

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      if (!this.open) this.setOpen(true);
      this.moveActive(event.key === "ArrowDown" ? 1 : -1);
      return;
    }

    if (event.key === "Home" || event.key === "End") {
      event.preventDefault();
      const enabled = this.items().filter((item) => !this.disabled(item.el));
      if (enabled.length === 0) return;
      const target = event.key === "Home" ? enabled[0] : enabled[enabled.length - 1];
      this.setActive(this.items().indexOf(target));
      return;
    }

    if (event.key === "Tab" && this.open) this.setOpen(false);
  }
}

export default {
  mounted() {
    this.select = new Select(this.el, this);
    this.select.init();
  },

  updated() {
    this.select.update();
  },

  destroyed() {
    this.select.destroy();
    delete this.select;
  },
};
