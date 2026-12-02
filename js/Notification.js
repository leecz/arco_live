import { Component } from "./component.js";

const EXIT_DURATION = 160;
const stacks = new Map();

function dataEnabled(value) {
  return value === "" || value === "true";
}

function layoutPosition(position) {
  const notices = (stacks.get(position) || []).filter((item) => item.isConnected);
  stacks.set(position, notices);
  let offset = 24;
  for (const notice of notices) {
    notice.style.left = "auto";
    notice.style.right = "auto";
    notice.style.top = "auto";
    notice.style.bottom = "auto";
    notice.style[position.endsWith("Left") ? "left" : "right"] = "24px";
    notice.style[position.startsWith("top") ? "top" : "bottom"] = `${offset}px`;
    offset += (notice.offsetHeight || 120) + 16;
  }
}

function layoutAll() {
  for (const position of stacks.keys()) layoutPosition(position);
}

class Notification extends Component {
  init() {
    this.notice = this.el.querySelector(".ar-notification");
    this.open = dataEnabled(this.el.dataset.open);
    this.serverOpen = this.el.dataset.open || "false";
    this.duration = Number(this.el.dataset.duration || 0);
    this.autoTimer = null;
    this.exitTimer = null;
    this.remaining = this.duration;
    this.startedAt = null;
    this.hovered = false;
    this.previousFocus = null;
    this.nativePopover = typeof this.notice?.showPopover === "function" && typeof this.notice?.hidePopover === "function";

    this.listen(this.el, "click", (event) => {
      const trigger = event.target.closest("[data-part='open']");
      if (trigger && this.el.contains(trigger)) {
        event.preventDefault();
        this.previousFocus = document.activeElement;
        this.setOpen(true);
        return;
      }
      const close = event.target.closest("[data-part='close']");
      if (close && this.el.contains(close)) {
        event.preventDefault();
        this.setOpen(false, { reason: "close" });
      }
    });
    this.listen(this.notice, "pointerenter", () => {
      this.hovered = true;
      this.pauseAutoClose();
    });
    this.listen(this.notice, "pointerleave", () => {
      this.hovered = false;
      this.resumeAutoClose();
    });
    this.listen(this.notice, "focusin", () => this.pauseAutoClose());
    this.listen(this.notice, "focusout", (event) => {
      if (!this.notice.contains(event.relatedTarget)) this.resumeAutoClose();
    });
    this.listen(window, "resize", layoutAll);
    this.applyOpen();
  }

  update() {
    const open = this.el.dataset.open || "false";
    const duration = Number(this.el.dataset.duration || 0);
    if (open !== this.serverOpen) {
      this.serverOpen = open;
      this.open = dataEnabled(open);
      this.applyOpen();
    } else if (duration !== this.duration && this.open) {
      this.cancelAutoClose();
      this.duration = duration;
      this.scheduleAutoClose();
    }
    this.duration = duration;
  }

  setOpen(open, { reason = null, emit = true } = {}) {
    if (this.open === open) return;
    this.open = open;
    this.applyOpen();
    if (emit) {
      const closeEvent = this.el.dataset.onClose;
      const openEvent = this.el.dataset.onOpenChange;
      if (!open && closeEvent) this.hook.pushEvent(closeEvent, { id: this.el.id, reason });
      if (openEvent) this.hook.pushEvent(openEvent, { open });
    }
  }

  applyOpen() {
    this.cancelAutoClose();
    if (this.exitTimer) clearTimeout(this.exitTimer);
    this.exitTimer = null;
    const position = this.notice.dataset.position;

    if (this.open) {
      this.notice.hidden = false;
      this.notice.dataset.state = "open";
      const stack = stacks.get(position) || [];
      if (!stack.includes(this.notice)) stack.push(this.notice);
      stacks.set(position, stack);
      if (this.nativePopover && !this.notice.matches(":popover-open")) this.notice.showPopover();
      layoutPosition(position);
      this.scheduleAutoClose();
      return;
    }

    this.notice.dataset.state = "closed";
    this.unregister();
    if (this.nativePopover && this.notice.matches(":popover-open")) this.notice.hidePopover();
    this.restoreFocus();
    this.exitTimer = setTimeout(() => {
      this.notice.hidden = true;
      this.exitTimer = null;
    }, EXIT_DURATION);
  }

  unregister() {
    const position = this.notice.dataset.position;
    stacks.set(position, (stacks.get(position) || []).filter((item) => item !== this.notice));
    layoutPosition(position);
  }

  scheduleAutoClose() {
    if (!this.open || this.duration <= 0 || this.hovered || this.notice.contains(document.activeElement)) return;
    this.startedAt = Date.now();
    this.autoTimer = setTimeout(() => {
      this.autoTimer = null;
      this.setOpen(false, { reason: "timeout" });
    }, this.remaining);
  }

  pauseAutoClose() {
    if (!this.autoTimer) return;
    clearTimeout(this.autoTimer);
    this.autoTimer = null;
    this.remaining = Math.max(0, this.remaining - (Date.now() - this.startedAt));
    this.startedAt = null;
  }

  resumeAutoClose() {
    if (this.open && !this.hovered && !this.notice.contains(document.activeElement) && !this.autoTimer) this.scheduleAutoClose();
  }

  cancelAutoClose() {
    if (this.autoTimer) clearTimeout(this.autoTimer);
    this.autoTimer = null;
    this.startedAt = null;
    this.remaining = Number(this.el.dataset.duration || 0);
  }

  restoreFocus() {
    if (!this.notice.contains(document.activeElement)) return;
    const trigger = this.el.querySelector("[data-part='open'] button, [data-part='open'] a");
    const target = trigger || this.previousFocus;
    if (target?.isConnected) target.focus({ preventScroll: true });
  }

  destroy() {
    this.cancelAutoClose();
    if (this.exitTimer) clearTimeout(this.exitTimer);
    this.exitTimer = null;
    this.unregister();
    if (this.nativePopover && this.notice.matches(":popover-open")) this.notice.hidePopover();
    super.destroy();
  }
}

export default {
  mounted() {
    this.notification = new Notification(this.el, this);
    this.notification.init();
  },
  updated() {
    this.notification.update();
  },
  destroyed() {
    this.notification.destroy();
    delete this.notification;
  },
};
