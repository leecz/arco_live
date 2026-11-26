import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Tabs extends Component {
  init() {
    this.active = this.el.dataset.active || "";
    this.serverActive = this.active;
    this.boundPanels = new WeakSet();

    this.listen(this.el, "click", (event) => {
      const close = event.target.closest("[data-part='close']");
      if (close && this.el.contains(close)) {
        const tab = close.closest("[data-part='tab']");
        if (tab && !tab.disabled && dataEnabled(tab.dataset.closable)) {
          event.preventDefault();
          event.stopPropagation();
          this.emitClose(tab.dataset.key);
        }
        return;
      }

      const add = event.target.closest("[data-part='add']");
      if (add && this.el.contains(add)) {
        event.preventDefault();
        const eventName = this.el.dataset.onAdd;
        if (eventName) this.hook.pushEvent(eventName, {});
        return;
      }

      const tab = event.target.closest("[data-part='tab']");
      if (!tab || !this.el.contains(tab) || tab.disabled) return;
      event.preventDefault();
      const eventName = this.el.dataset.onTabClick;
      if (eventName) this.hook.pushEvent(eventName, { key: tab.dataset.key });
      this.select(tab.dataset.key, true);
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(this.el, "focusout", (event) => {
      const tablist = this.el.querySelector("[data-part='tablist']");
      if (this.manual() && tablist?.contains(event.target) && !tablist.contains(event.relatedTarget)) {
        this.render(false);
      }
    });

    this.bindPanels();
    this.render(false);
  }

  update() {
    const active = this.el.dataset.active || "";
    const changed = active !== this.serverActive;

    if (changed) {
      this.active = active;
      this.serverActive = active;
    }

    this.bindPanels();
    this.render(changed);
  }

  bindPanels() {
    for (const panel of this.el.querySelectorAll("[data-part='panel']")) {
      if (this.boundPanels.has(panel)) continue;
      this.boundPanels.add(panel);
      this.listen(panel, "beforematch", () => this.select(panel.dataset.key, true));
    }
  }

  manual() {
    return this.el.dataset.activation === "manual";
  }

  vertical() {
    return ["left", "right"].includes(this.el.dataset.position);
  }

  tabs() {
    return Array.from(this.el.querySelectorAll("[data-part='tab']"));
  }

  enabledTabs() {
    return this.tabs().filter((tab) => !tab.disabled);
  }

  panel(key) {
    return Array.from(this.el.querySelectorAll("[data-part='panel']")).find(
      (panel) => panel.dataset.key === key,
    );
  }

  select(key, emit = false) {
    const tab = this.tabs().find((item) => item.dataset.key === key);
    if (!tab || tab.disabled) return;
    const changed = this.active !== key;
    this.active = key;
    this.render(true);

    if (emit && changed) {
      const eventName = this.el.dataset.onChange;
      if (eventName) this.hook.pushEvent(eventName, { key });
    }
  }

  render(scroll = true) {
    const tabs = this.tabs();
    const enabled = this.enabledTabs();

    if (!enabled.some((tab) => tab.dataset.key === this.active)) {
      this.active = enabled[0]?.dataset.key || "";
    }

    for (const tab of tabs) {
      const selected = tab.dataset.key === this.active;
      const panel = this.panel(tab.dataset.key);
      tab.setAttribute("aria-selected", String(selected));
      tab.tabIndex = selected ? 0 : -1;

      if (panel) {
        if (selected) {
          panel.removeAttribute("hidden");
          panel.setAttribute("tabindex", "0");
        } else {
          panel.setAttribute("hidden", "until-found");
          panel.removeAttribute("tabindex");
        }
      }
    }

    if (scroll) {
      const selected = tabs.find((tab) => tab.dataset.key === this.active);
      try {
        selected?.scrollIntoView?.({ block: "nearest", inline: "nearest", container: "nearest" });
      } catch {
        selected?.scrollIntoView?.({ block: "nearest", inline: "nearest" });
      }
    }
  }

  focusTab(tab) {
    if (!tab) return;
    for (const item of this.tabs()) item.tabIndex = item === tab ? 0 : -1;
    tab.focus({ preventScroll: true });
    try {
      tab.scrollIntoView?.({ block: "nearest", inline: "nearest", container: "nearest" });
    } catch {
      tab.scrollIntoView?.({ block: "nearest", inline: "nearest" });
    }
  }

  moveFocus(tab, key) {
    const enabled = this.enabledTabs();
    if (enabled.length === 0) return;
    const index = enabled.indexOf(tab);
    let target;

    if (key === "Home") target = enabled[0];
    else if (key === "End") target = enabled[enabled.length - 1];
    else {
      const direction = ["ArrowRight", "ArrowDown"].includes(key) ? 1 : -1;
      target = enabled[(index + direction + enabled.length) % enabled.length];
    }

    if (this.manual()) this.focusTab(target);
    else {
      this.select(target.dataset.key, true);
      target.focus({ preventScroll: true });
    }
  }

  emitClose(key) {
    const eventName = this.el.dataset.onClose;
    if (eventName) this.hook.pushEvent(eventName, { key });
  }

  onKeydown(event) {
    const tab = event.target.closest("[data-part='tab']");
    if (!tab || !this.el.contains(tab) || tab.disabled || event.defaultPrevented) return;

    if (event.key === "Delete" && dataEnabled(tab.dataset.closable)) {
      event.preventDefault();
      this.emitClose(tab.dataset.key);
      return;
    }

    const previous = this.vertical() ? "ArrowUp" : "ArrowLeft";
    const next = this.vertical() ? "ArrowDown" : "ArrowRight";
    if (![previous, next, "Home", "End"].includes(event.key)) return;
    event.preventDefault();
    this.moveFocus(tab, event.key);
  }
}

export default {
  mounted() {
    this.tabs = new Tabs(this.el, this);
    this.tabs.init();
  },

  updated() {
    this.tabs.update();
  },

  destroyed() {
    this.tabs.destroy();
    delete this.tabs;
  },
};
