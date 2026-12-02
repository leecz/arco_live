import { Component } from "./component.js";

const GAP = 8;
const MARGIN = 8;

function dataEnabled(value) {
  return value === "" || value === "true";
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(value, max));
}

class Popconfirm extends Component {
  init() {
    this.trigger = this.el.querySelector("[data-part='trigger']");
    this.panel = this.el.querySelector("[data-part='panel']");
    this.nativePopover = typeof this.panel.showPopover === "function" && typeof this.panel.hidePopover === "function";
    this.open = false;
    this.serverOpen = this.el.dataset.open || "false";
    this.previousFocus = null;
    this.closeReason = null;

    this.listen(this.trigger, "click", (event) => {
      event.preventDefault();
      if (!this.disabled()) this.setOpen(!this.open);
    });
    this.listen(this.el, "click", (event) => this.onClick(event));
    this.listen(this.panel, "toggle", (event) => {
      const open = event.newState === "open";
      if (open !== this.open) {
        this.setOpenState(open, {
          reason: open ? null : this.closeReason || "mask",
          restoreFocus: !open && this.panel.contains(document.activeElement),
        });
      }
    });
    this.listen(document, "click", (event) => {
      if (!this.nativePopover && this.open && !this.el.contains(event.target) && dataEnabled(this.el.dataset.closeOnMaskClick)) {
        this.setOpen(false, { reason: "mask" });
      }
    });
    this.listen(document, "keydown", (event) => {
      if (event.key !== "Escape" || !this.open) return;
      if (!dataEnabled(this.el.dataset.closeOnEsc)) {
        event.preventDefault();
        return;
      }
      event.preventDefault();
      this.setOpen(false, { reason: "escape", restoreFocus: true });
    });
    this.listen(window, "resize", () => this.position());
    this.listen(window, "scroll", () => this.position(), { capture: true });

    this.panel.hidden = this.nativePopover ? false : true;
    if (dataEnabled(this.serverOpen)) this.setOpen(true, { emit: false });
  }

  update() {
    const open = this.el.dataset.open || "false";
    if (open !== this.serverOpen) {
      this.serverOpen = open;
      this.setOpen(dataEnabled(open), { emit: false });
    }
    if (this.disabled() && this.open) this.setOpen(false, { emit: false });
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  onClick(event) {
    const cancel = event.target.closest("[data-part='cancel']");
    if (cancel && this.panel.contains(cancel)) {
      event.preventDefault();
      const eventName = this.el.dataset.onCancel;
      if (eventName) this.hook.pushEvent(eventName, { reason: "cancel" });
      if (dataEnabled(this.el.dataset.closeOnCancel)) this.setOpen(false, { restoreFocus: true });
      return;
    }
    const ok = event.target.closest("[data-part='ok']");
    if (ok && this.panel.contains(ok)) {
      event.preventDefault();
      const eventName = this.el.dataset.onOk;
      if (eventName) this.hook.pushEvent(eventName, {});
      if (dataEnabled(this.el.dataset.closeOnOk)) this.setOpen(false, { restoreFocus: true });
    }
  }

  setOpen(open, { reason = null, restoreFocus = false, emit = true } = {}) {
    if (this.open === open || (open && this.disabled())) return;
    if (open) {
      this.previousFocus = document.activeElement;
      this.closeReason = null;
      this.panel.hidden = false;
      if (this.nativePopover && !this.panel.matches(":popover-open")) this.panel.showPopover();
    } else {
      this.closeReason = reason;
      if (this.nativePopover && this.panel.matches(":popover-open")) this.panel.hidePopover();
    }
    this.setOpenState(open, { reason, restoreFocus, emit });
  }

  setOpenState(open, { reason = null, restoreFocus = false, emit = true } = {}) {
    const changed = this.open !== open;
    this.open = open;
    this.el.dataset.state = open ? "open" : "closed";
    this.trigger.setAttribute("aria-expanded", String(open));
    this.panel.dataset.state = open ? "open" : "closed";
    if (!this.nativePopover) this.panel.hidden = !open;
    if (open) {
      this.position();
      if (dataEnabled(this.el.dataset.autoFocus)) {
        this.panel.querySelector("[data-part='cancel'], [data-part='ok'], button")?.focus({ preventScroll: true });
      }
    } else {
      this.closeReason = null;
      if (restoreFocus) {
        const target = this.previousFocus?.isConnected && this.previousFocus !== document.body
          ? this.previousFocus
          : this.trigger.querySelector("button, a[href]");
        target?.focus({ preventScroll: true });
      }
      this.previousFocus = null;
    }
    if (changed && emit) {
      const openEvent = this.el.dataset.onOpenChange;
      if (openEvent) this.hook.pushEvent(openEvent, { open });
      const cancelEvent = this.el.dataset.onCancel;
      if (!open && reason && cancelEvent) this.hook.pushEvent(cancelEvent, { reason });
    }
  }

  coordinates(placement, rect, width, height) {
    let x;
    let y;
    if (["top", "bottom"].includes(placement)) x = rect.left + (rect.width - width) / 2;
    if (["tl", "bl"].includes(placement)) x = rect.left;
    if (["tr", "br"].includes(placement)) x = rect.right - width;
    if (["top", "tl", "tr"].includes(placement)) y = rect.top - height - GAP;
    if (["bottom", "bl", "br"].includes(placement)) y = rect.bottom + GAP;
    if (["left", "lt", "lb"].includes(placement)) x = rect.left - width - GAP;
    if (["right", "rt", "rb"].includes(placement)) x = rect.right + GAP;
    if (["left", "right"].includes(placement)) y = rect.top + (rect.height - height) / 2;
    if (["lt", "rt"].includes(placement)) y = rect.top;
    if (["lb", "rb"].includes(placement)) y = rect.bottom - height;
    return { x, y };
  }

  position() {
    if (!this.open) return;
    const rect = this.trigger.getBoundingClientRect();
    const width = this.panel.offsetWidth || 300;
    const height = this.panel.offsetHeight || 150;
    let placement = this.el.dataset.placement || "top";
    let coordinates = this.coordinates(placement, rect, width, height);
    if (["top", "tl", "tr"].includes(placement) && coordinates.y < MARGIN) placement = { top: "bottom", tl: "bl", tr: "br" }[placement];
    else if (["bottom", "bl", "br"].includes(placement) && coordinates.y + height > window.innerHeight) placement = { bottom: "top", bl: "tl", br: "tr" }[placement];
    else if (["left", "lt", "lb"].includes(placement) && coordinates.x < MARGIN) placement = { left: "right", lt: "rt", lb: "rb" }[placement];
    else if (["right", "rt", "rb"].includes(placement) && coordinates.x + width > window.innerWidth) placement = { right: "left", rt: "lt", rb: "lb" }[placement];
    coordinates = this.coordinates(placement, rect, width, height);
    const x = clamp(coordinates.x, MARGIN, Math.max(MARGIN, window.innerWidth - width - MARGIN));
    const y = clamp(coordinates.y, MARGIN, Math.max(MARGIN, window.innerHeight - height - MARGIN));
    this.panel.style.left = `${x}px`;
    this.panel.style.top = `${y}px`;
    this.panel.dataset.placement = placement;
    this.panel.style.setProperty("--ar-popconfirm-arrow-x", `${clamp(rect.left + rect.width / 2 - x, 12, width - 12)}px`);
    this.panel.style.setProperty("--ar-popconfirm-arrow-y", `${clamp(rect.top + rect.height / 2 - y, 12, height - 12)}px`);
  }

  destroy() {
    if (this.open) {
      this.open = false;
      if (this.nativePopover && this.panel.matches(":popover-open")) this.panel.hidePopover();
    }
    super.destroy();
  }
}

export default {
  mounted() {
    this.popconfirm = new Popconfirm(this.el, this);
    this.popconfirm.init();
  },
  updated() {
    this.popconfirm.update();
  },
  destroyed() {
    this.popconfirm.destroy();
    delete this.popconfirm;
  },
};
