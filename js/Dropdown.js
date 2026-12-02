import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Dropdown extends Component {
  init() {
    this.open = dataEnabled(this.el.dataset.open);
    this.serverOpen = this.el.dataset.open || "false";
    this.closeTimer = null;

    this.listen(this.el, "click", (event) => {
      const trigger = event.target.closest("[data-part='trigger']");
      if (trigger && this.el.contains(trigger)) {
        event.preventDefault();
        if (!this.disabled()) this.setOpen(!this.open);
        return;
      }

      const item = event.target.closest("[data-part='positioner'] [data-part='item']");
      if (item && this.el.contains(item) && !dataEnabled(item.dataset.hasChildren)) {
        if (dataEnabled(this.el.dataset.closeOnSelect)) {
          this.setOpen(false);
          this.trigger()?.focus({ preventScroll: true });
        }
      }
    });

    this.listen(this.el, "pointerenter", () => {
      if (this.hover()) {
        this.cancelClose();
        this.setOpen(true);
      }
    });
    this.listen(this.el, "pointerleave", () => {
      if (this.hover()) this.scheduleClose();
    });
    this.listen(this.el, "focusout", (event) => {
      if (this.hover() && !this.el.contains(event.relatedTarget)) this.scheduleClose();
    });
    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(document, "click", (event) => {
      if (!this.el.contains(event.target)) this.setOpen(false);
    });
    this.listen(document, "focusin", (event) => {
      if (!this.el.contains(event.target)) this.setOpen(false);
    });

    this.render();
  }

  update() {
    const open = this.el.dataset.open || "false";
    if (open !== this.serverOpen) {
      this.open = dataEnabled(open);
      this.serverOpen = open;
    }
    this.render();
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  hover() {
    return this.el.dataset.trigger === "hover";
  }

  trigger() {
    return this.el.querySelector("[data-part='trigger']");
  }

  positioner() {
    return this.el.querySelector("[data-part='positioner']");
  }

  setOpen(open) {
    if (this.disabled()) return;
    const changed = this.open !== open;
    this.open = open;
    if (!open) this.cancelClose();
    this.render();

    if (changed) {
      const eventName = this.el.dataset.onOpenChange;
      if (eventName) this.hook.pushEvent(eventName, { open });
    }
  }

  render() {
    const positioner = this.positioner();
    if (positioner) positioner.hidden = !this.open;
    this.trigger()?.setAttribute("aria-expanded", String(this.open));
    this.el.dataset.state = this.open ? "open" : "closed";
  }

  scheduleClose() {
    this.cancelClose();
    this.closeTimer = setTimeout(() => this.setOpen(false), 100);
  }

  cancelClose() {
    if (this.closeTimer) clearTimeout(this.closeTimer);
    this.closeTimer = null;
  }

  onKeydown(event) {
    if (this.disabled()) return;
    const trigger = event.target.closest("[data-part='trigger']");

    if (trigger && this.el.contains(trigger) && ["ArrowDown", "ArrowUp"].includes(event.key)) {
      event.preventDefault();
      this.setOpen(true);
      const items = Array.from(this.positioner()?.querySelectorAll("[data-part='item']:not(:disabled)") || []);
      const item = event.key === "ArrowDown" ? items[0] : items[items.length - 1];
      item?.focus({ preventScroll: true });
      return;
    }

    if (event.key === "Escape" && this.open) {
      event.preventDefault();
      this.setOpen(false);
      this.trigger()?.focus({ preventScroll: true });
    } else if (event.key === "Tab" && this.open) {
      this.setOpen(false);
    }
  }

  destroy() {
    this.cancelClose();
    super.destroy();
  }
}

export default {
  mounted() {
    this.dropdown = new Dropdown(this.el, this);
    this.dropdown.init();
  },

  updated() {
    this.dropdown.update();
  },

  destroyed() {
    this.dropdown.destroy();
    delete this.dropdown;
  },
};
