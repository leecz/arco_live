import { Component } from "./component.js";

class Breadcrumb extends Component {
  init() {
    this.openKey = null;

    this.listen(this.el, "click", (event) => {
      const trigger = event.target.closest("[data-part='trigger']");
      if (trigger && this.el.contains(trigger)) {
        event.preventDefault();
        this.toggle(trigger);
        return;
      }

      const item = event.target.closest("[data-part='menu'] [data-part='item']");
      if (item && this.el.contains(item) && item.dataset.hasChildren !== "") {
        this.close();
      }
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(document, "click", (event) => {
      if (!this.el.contains(event.target)) this.close();
    });
    this.listen(document, "focusin", (event) => {
      if (!this.el.contains(event.target)) this.close();
    });
  }

  update() {
    if (this.openKey && !this.trigger(this.openKey)) this.openKey = null;
    this.render();
  }

  triggers() {
    return Array.from(this.el.querySelectorAll("[data-part='trigger']"));
  }

  trigger(key) {
    return this.triggers().find((trigger) => trigger.dataset.key === key);
  }

  toggle(trigger) {
    const key = trigger.dataset.key;
    if (this.openKey === key) {
      this.close(true);
      return;
    }

    this.openKey = key;
    this.render();
    this.emit(trigger, true);
  }

  close(restoreFocus = false) {
    const trigger = this.trigger(this.openKey);
    this.openKey = null;
    if (restoreFocus) trigger?.focus({ preventScroll: true });
    this.render();
    if (trigger) this.emit(trigger, false);
  }

  render() {
    for (const trigger of this.triggers()) {
      const open = trigger.dataset.key === this.openKey;
      const menu = document.getElementById(trigger.getAttribute("aria-controls"));
      trigger.setAttribute("aria-expanded", String(open));
      if (menu) menu.hidden = !open;
    }
  }

  emit(trigger, open) {
    const eventName = this.el.dataset.onOpenChange;
    if (eventName) this.hook.pushEvent(eventName, { key: trigger.dataset.key, open });
  }

  onKeydown(event) {
    const trigger = event.target.closest("[data-part='trigger']");
    if (trigger && this.el.contains(trigger) && event.key === "ArrowDown") {
      event.preventDefault();
      if (this.openKey !== trigger.dataset.key) this.toggle(trigger);
      const menu = document.getElementById(trigger.getAttribute("aria-controls"));
      menu?.querySelector("[data-part='item']:not(:disabled)")?.focus({ preventScroll: true });
      return;
    }

    if (event.key === "Escape" && this.openKey) {
      event.preventDefault();
      this.close(true);
    } else if (event.key === "Tab" && this.openKey) {
      this.close();
    }
  }
}

export default {
  mounted() {
    this.breadcrumb = new Breadcrumb(this.el, this);
    this.breadcrumb.init();
  },

  updated() {
    this.breadcrumb.update();
  },

  destroyed() {
    this.breadcrumb.destroy();
    delete this.breadcrumb;
  },
};
