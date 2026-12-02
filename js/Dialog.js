import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

const scrollLocks = new Set();
let previousOverflow = "";

function lockScroll(el) {
  if (scrollLocks.size === 0) previousOverflow = document.documentElement.style.overflow;
  scrollLocks.add(el);
  document.documentElement.style.overflow = "hidden";
}

function unlockScroll(el) {
  scrollLocks.delete(el);
  if (scrollLocks.size === 0) {
    document.documentElement.style.overflow = previousOverflow;
    previousOverflow = "";
  }
}

class Dialog extends Component {
  init() {
    this.open = dataEnabled(this.el.dataset.open);
    this.serverOpen = this.el.dataset.open || "false";
    this.previousFocus = null;

    this.listen(this.el, "cancel", (event) => {
      if (!dataEnabled(this.el.dataset.closeOnEsc)) {
        event.preventDefault();
        return;
      }
      this.emitCancel("escape");
      if (typeof this.el.close !== "function") this.finishClose();
    });
    this.listen(this.el, "close", () => this.finishClose());
    this.listen(this.el, "click", (event) => this.onClick(event));
    this.listen(document, "click", (event) => {
      const opener = event.target.closest("[data-part='open']");
      if (opener?.dataset.dialog === this.el.id) {
        event.preventDefault();
        this.show();
      }
    });

    if (this.open) this.present();
  }

  update() {
    const open = this.el.dataset.open || "false";
    if (open === this.serverOpen) return;
    this.serverOpen = open;
    if (dataEnabled(open)) this.show();
    else this.hide();
  }

  show() {
    if (this.open) return;
    this.previousFocus = document.activeElement;
    this.open = true;
    this.present();
    this.emitOpen(true);
  }

  present() {
    if (dataEnabled(this.el.dataset.showMask)) {
      lockScroll(this.el);
      if (typeof this.el.showModal === "function") this.el.showModal();
      else this.el.setAttribute("open", "");
    } else if (typeof this.el.show === "function") {
      this.el.show();
    } else {
      this.el.setAttribute("open", "");
    }
  }

  hide(reason) {
    if (!this.open) return;
    if (reason) this.emitCancel(reason);
    if (typeof this.el.close === "function") this.el.close();
    else this.el.removeAttribute("open");
    this.finishClose();
  }

  finishClose() {
    const changed = this.open;
    this.open = false;
    unlockScroll(this.el);
    if (this.previousFocus?.isConnected) this.previousFocus.focus({ preventScroll: true });
    this.previousFocus = null;
    if (changed) this.emitOpen(false);
  }

  onClick(event) {
    const close = event.target.closest("[data-part='close']");
    if (close && this.el.contains(close)) {
      event.preventDefault();
      this.hide("close");
      return;
    }

    const cancel = event.target.closest("[data-part='cancel']");
    if (cancel && this.el.contains(cancel)) {
      event.preventDefault();
      this.hide("button");
      return;
    }

    const ok = event.target.closest("[data-part='ok']");
    if (ok && this.el.contains(ok)) {
      event.preventDefault();
      const eventName = this.el.dataset.onOk;
      if (eventName) this.hook.pushEvent(eventName, {});
      if (dataEnabled(this.el.dataset.closeOnOk)) this.hide();
      return;
    }

    if (event.target === this.el && dataEnabled(this.el.dataset.closeOnMaskClick)) {
      const rect = this.el.getBoundingClientRect();
      const outside = event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom;
      if (outside) this.hide("mask");
    }
  }

  emitCancel(reason) {
    const eventName = this.el.dataset.onCancel;
    if (eventName) this.hook.pushEvent(eventName, { reason });
  }

  emitOpen(open) {
    const eventName = this.el.dataset.onOpenChange;
    if (eventName) this.hook.pushEvent(eventName, { open });
  }

  destroy() {
    unlockScroll(this.el);
    super.destroy();
  }
}

export default {
  mounted() {
    this.dialog = new Dialog(this.el, this);
    this.dialog.init();
  },

  updated() {
    this.dialog.update();
  },

  destroyed() {
    this.dialog.destroy();
    delete this.dialog;
  },
};
