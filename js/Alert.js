import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Alert extends Component {
  init() {
    this.open = dataEnabled(this.el.dataset.open);
    this.serverOpen = this.el.dataset.open || "false";

    this.listen(this.el, "click", (event) => {
      const close = event.target.closest("[data-part='close']");
      if (close && this.el.contains(close)) {
        event.preventDefault();
        this.setOpen(false);
      }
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

  setOpen(open) {
    if (this.open === open) return;
    this.open = open;
    this.render();

    const closeEvent = this.el.dataset.onClose;
    const openEvent = this.el.dataset.onOpenChange;
    if (!open && closeEvent) this.hook.pushEvent(closeEvent, { id: this.el.id });
    if (openEvent) this.hook.pushEvent(openEvent, { open });
  }

  render() {
    this.el.hidden = !this.open;
    this.el.dataset.state = this.open ? "open" : "closed";
  }
}

export default {
  mounted() {
    this.alert = new Alert(this.el, this);
    this.alert.init();
  },

  updated() {
    this.alert.update();
  },

  destroyed() {
    this.alert.destroy();
    delete this.alert;
  },
};
