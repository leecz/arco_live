import { Component } from "./component.js";

const GAP = 8;
const VIEWPORT_MARGIN = 8;

function dataEnabled(value) {
  return value === "" || value === "true";
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(value, max));
}

class Tooltip extends Component {
  init() {
    this.trigger = this.el.querySelector("[data-part='trigger']");
    this.tooltip = this.el.querySelector("[data-part='positioner']");
    this.target = this.findTarget();
    this.open = dataEnabled(this.el.dataset.open);
    this.serverOpen = this.el.dataset.open || "false";
    this.openTimer = null;
    this.closeTimer = null;
    this.hoverTrigger = false;
    this.hoverTooltip = false;
    this.focused = false;
    this.hoverNone = window.matchMedia?.("(hover: none)").matches || false;

    this.connectAria();
    this.listen(this.trigger, "pointerenter", () => {
      this.hoverTrigger = true;
      this.cancelClose();
      if (this.mode() === "hover") this.scheduleOpen();
    });
    this.listen(this.trigger, "pointerleave", () => {
      this.hoverTrigger = false;
      if (this.mode() === "hover") this.scheduleClose();
    });
    this.listen(this.tooltip, "pointerenter", () => {
      this.hoverTooltip = true;
      if (dataEnabled(this.el.dataset.popupHoverStay)) this.cancelClose();
    });
    this.listen(this.tooltip, "pointerleave", () => {
      this.hoverTooltip = false;
      this.scheduleClose();
    });
    this.listen(this.trigger, "focusin", () => {
      this.focused = true;
      if (["hover", "focus"].includes(this.mode())) this.scheduleOpen();
    });
    this.listen(this.trigger, "focusout", (event) => {
      this.focused = this.trigger.contains(event.relatedTarget);
      if (!this.focused && dataEnabled(this.el.dataset.closeOnBlur)) this.scheduleClose();
    });
    this.listen(this.trigger, "click", () => {
      if (this.mode() === "click" || this.hoverNone) this.setOpen(!this.open);
    });
    this.listen(document, "click", (event) => {
      if (this.mode() === "click" && this.open && !this.el.contains(event.target)) this.setOpen(false);
    });
    this.listen(document, "keydown", (event) => {
      if (event.key === "Escape" && this.open && dataEnabled(this.el.dataset.closeOnEsc)) {
        event.preventDefault();
        this.setOpen(false);
      }
    });
    this.listen(window, "resize", () => this.position());
    this.listen(window, "scroll", () => this.position(), { capture: true });

    this.render();
  }

  update() {
    const open = this.el.dataset.open || "false";
    if (open !== this.serverOpen) {
      this.serverOpen = open;
      this.open = dataEnabled(open);
    }
    if (this.disabled()) this.open = false;
    this.render();
  }

  findTarget() {
    const focusable = "button, a[href], input, select, textarea, [tabindex]";
    if (this.trigger.matches(focusable)) return this.trigger;
    return this.trigger.querySelector(focusable) || this.trigger;
  }

  connectAria() {
    const id = this.tooltip.id;
    const descriptions = new Set((this.target.getAttribute("aria-describedby") || "").split(/\s+/).filter(Boolean));
    descriptions.add(id);
    this.target.setAttribute("aria-describedby", Array.from(descriptions).join(" "));
    this.ariaConnected = true;
    if (!this.target.matches("button, a[href], input, select, textarea, [tabindex]")) {
      this.target.tabIndex = 0;
      this.addedTabindex = true;
    }
  }

  mode() {
    return this.el.dataset.trigger || "hover";
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  scheduleOpen() {
    if (this.disabled()) return;
    this.cancelOpen();
    this.cancelClose();
    this.openTimer = setTimeout(() => {
      this.openTimer = null;
      this.setOpen(true);
    }, Number(this.el.dataset.openDelay || 0));
  }

  scheduleClose() {
    this.cancelOpen();
    this.cancelClose();
    this.closeTimer = setTimeout(() => {
      this.closeTimer = null;
      if (this.focused || this.hoverTrigger) return;
      if (this.hoverTooltip && dataEnabled(this.el.dataset.popupHoverStay)) return;
      this.setOpen(false);
    }, Number(this.el.dataset.closeDelay || 0));
  }

  cancelOpen() {
    if (this.openTimer) clearTimeout(this.openTimer);
    this.openTimer = null;
  }

  cancelClose() {
    if (this.closeTimer) clearTimeout(this.closeTimer);
    this.closeTimer = null;
  }

  setOpen(open) {
    if (open && this.disabled()) return;
    const changed = this.open !== open;
    this.open = open;
    if (!open) {
      this.cancelOpen();
      this.cancelClose();
    }
    this.render();
    if (changed) {
      const event = this.el.dataset.onOpenChange;
      if (event) this.hook.pushEvent(event, { open });
    }
  }

  render() {
    this.tooltip.hidden = !this.open;
    this.tooltip.setAttribute("aria-hidden", String(!this.open));
    this.tooltip.dataset.state = this.open ? "open" : "closed";
    this.el.dataset.state = this.open ? "open" : "closed";
    if (this.open) this.position();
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

  flip(placement, coordinates, width, height) {
    if (["top", "tl", "tr"].includes(placement) && coordinates.y < VIEWPORT_MARGIN) {
      return { top: "bottom", tl: "bl", tr: "br" }[placement];
    }
    if (["bottom", "bl", "br"].includes(placement) && coordinates.y + height > window.innerHeight) {
      return { bottom: "top", bl: "tl", br: "tr" }[placement];
    }
    if (["left", "lt", "lb"].includes(placement) && coordinates.x < VIEWPORT_MARGIN) {
      return { left: "right", lt: "rt", lb: "rb" }[placement];
    }
    if (["right", "rt", "rb"].includes(placement) && coordinates.x + width > window.innerWidth) {
      return { right: "left", rt: "lt", rb: "lb" }[placement];
    }
    return placement;
  }

  position() {
    if (!this.open || !this.tooltip) return;
    const rect = this.trigger.getBoundingClientRect();
    const width = this.tooltip.offsetWidth || 120;
    const height = this.tooltip.offsetHeight || 36;
    let placement = this.el.dataset.placement || "top";
    let coordinates = this.coordinates(placement, rect, width, height);
    placement = this.flip(placement, coordinates, width, height);
    coordinates = this.coordinates(placement, rect, width, height);
    const x = clamp(coordinates.x, VIEWPORT_MARGIN, Math.max(VIEWPORT_MARGIN, window.innerWidth - width - VIEWPORT_MARGIN));
    const y = clamp(coordinates.y, VIEWPORT_MARGIN, Math.max(VIEWPORT_MARGIN, window.innerHeight - height - VIEWPORT_MARGIN));
    this.tooltip.style.left = `${x}px`;
    this.tooltip.style.top = `${y}px`;
    this.tooltip.dataset.placement = placement;
    this.tooltip.style.setProperty("--ar-tooltip-arrow-x", `${clamp(rect.left + rect.width / 2 - x, 12, width - 12)}px`);
    this.tooltip.style.setProperty("--ar-tooltip-arrow-y", `${clamp(rect.top + rect.height / 2 - y, 12, height - 12)}px`);
  }

  destroy() {
    this.cancelOpen();
    this.cancelClose();
    if (this.ariaConnected) {
      const remaining = (this.target.getAttribute("aria-describedby") || "")
        .split(/\s+/)
        .filter((id) => id && id !== this.tooltip.id);
      if (remaining.length) this.target.setAttribute("aria-describedby", remaining.join(" "));
      else this.target.removeAttribute("aria-describedby");
    }
    if (this.addedTabindex) this.target.removeAttribute("tabindex");
    super.destroy();
  }
}

export default {
  mounted() {
    this.tooltip = new Tooltip(this.el, this);
    this.tooltip.init();
  },

  updated() {
    this.tooltip.update();
  },

  destroyed() {
    this.tooltip.destroy();
    delete this.tooltip;
  },
};
