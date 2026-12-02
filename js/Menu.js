import { Component } from "./component.js";

function readKeys(value) {
  return new Set(value ? value.split(",").map((key) => decodeURIComponent(key)) : []);
}

function dataEnabled(value) {
  return value === "" || value === "true";
}

function own(entry, selector) {
  return Array.from(entry?.children || []).find((child) => child.matches(selector)) || null;
}

class Menu extends Component {
  init() {
    this.selected = readKeys(this.el.dataset.selectedKeys);
    this.open = readKeys(this.el.dataset.openKeys);
    this.collapsed = dataEnabled(this.el.dataset.collapsed);
    this.serverSelected = this.el.dataset.selectedKeys || "";
    this.serverOpen = this.el.dataset.openKeys || "";
    this.serverCollapsed = this.el.dataset.collapsed || "false";
    this.focusKey = null;

    this.listen(this.el, "click", (event) => {
      const collapse = event.target.closest("[data-part='collapse']");
      if (collapse && this.el.contains(collapse)) {
        event.preventDefault();
        this.toggleCollapsed();
        return;
      }

      const item = event.target.closest("[data-part='item']");
      if (!item || !this.el.contains(item) || item.disabled) return;
      const hasChildren = dataEnabled(item.dataset.hasChildren);

      if (hasChildren) {
        event.preventDefault();
        this.toggleOpen(item.dataset.key);
        return;
      }

      if (item.tagName !== "A") event.preventDefault();
      this.select(item, true);
      if (this.popup()) this.closePopups();
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(this.el, "focusin", (event) => {
      const item = event.target.closest("[data-part='item']");
      if (item && this.el.contains(item)) {
        this.focusKey = item.dataset.key;
        this.renderTabindex();
      }
    });
    this.listen(document, "click", (event) => {
      if (this.popup() && !this.el.contains(event.target)) this.closePopups();
    });
    this.listen(document, "focusin", (event) => {
      if (this.popup() && !this.el.contains(event.target)) this.closePopups();
    });

    this.render();
    if (dataEnabled(this.el.dataset.autoScroll)) this.scrollSelected();
  }

  update() {
    const selected = this.el.dataset.selectedKeys || "";
    const open = this.el.dataset.openKeys || "";
    const collapsed = this.el.dataset.collapsed || "false";
    const selectionChanged = selected !== this.serverSelected;

    if (selectionChanged) {
      this.selected = readKeys(selected);
      this.serverSelected = selected;
    }
    if (open !== this.serverOpen) {
      this.open = readKeys(open);
      this.serverOpen = open;
    }
    if (collapsed !== this.serverCollapsed) {
      this.collapsed = dataEnabled(collapsed);
      this.serverCollapsed = collapsed;
      if (this.collapsed) this.open.clear();
    }

    this.render();
    if (selectionChanged && dataEnabled(this.el.dataset.autoScroll)) this.scrollSelected();
  }

  popup() {
    return this.el.dataset.mode === "horizontal" || this.collapsed;
  }

  entries() {
    return Array.from(this.el.querySelectorAll("[data-item-key]"));
  }

  controls() {
    return Array.from(this.el.querySelectorAll("[data-part='item']"));
  }

  visibleControls() {
    return this.controls().filter((item) => !item.disabled && !item.closest("[hidden]"));
  }

  entry(key) {
    return this.entries().find((entry) => entry.dataset.itemKey === key);
  }

  render() {
    for (const entry of this.entries()) {
      const item = own(entry, "[data-part='item']");
      if (!item) continue;
      const selected = this.selected.has(item.dataset.key);
      item.toggleAttribute("data-selected", selected);
      if (selected) item.setAttribute("aria-current", item.tagName === "A" ? "page" : "true");
      else item.removeAttribute("aria-current");

      if (dataEnabled(item.dataset.hasChildren)) {
        const submenu = own(entry, "ul[role='menu']");
        const open = this.open.has(item.dataset.key);
        entry.dataset.open = String(open);
        entry.dataset.popup = String(this.popup());
        item.setAttribute("aria-expanded", String(open));
        if (submenu) submenu.hidden = !open;
      }
    }

    this.renderTabindex();
    const collapse = this.el.querySelector("[data-part='collapse']");
    if (collapse) {
      collapse.setAttribute("aria-expanded", String(!this.collapsed));
      collapse.setAttribute("aria-label", this.collapsed ? "展开菜单" : "收起菜单");
    }
  }

  renderTabindex() {
    const visible = this.visibleControls();
    if (!visible.some((item) => item.dataset.key === this.focusKey)) {
      this.focusKey = visible.find((item) => this.selected.has(item.dataset.key))?.dataset.key || visible[0]?.dataset.key || null;
    }
    for (const item of this.controls()) {
      item.tabIndex = item.dataset.key === this.focusKey && !item.closest("[hidden]") ? 0 : -1;
    }
  }

  select(item, emit = false) {
    const key = item.dataset.key;
    if (dataEnabled(this.el.dataset.selectable)) this.selected = new Set([key]);
    this.focusKey = key;
    this.render();

    if (emit) {
      const eventName = this.el.dataset.onSelect;
      if (eventName) {
        this.hook.pushEvent(eventName, {
          key,
          key_path: [...readKeys(item.dataset.keyPath)],
          selected_keys: [...this.selected],
        });
      }
    }
  }

  toggleOpen(key) {
    const entry = this.entry(key);
    const item = own(entry, "[data-part='item']");
    if (!item || item.disabled) return;
    const open = !this.open.has(key);

    if (open && dataEnabled(this.el.dataset.accordion) && !this.popup()) {
      for (const other of this.entries()) {
        const otherItem = own(other, "[data-part='item']");
        if (otherItem?.dataset.parentPath === item.dataset.parentPath && other.dataset.itemKey !== key) {
          this.open.delete(other.dataset.itemKey);
        }
      }
    }

    const submenu = own(entry, "ul[role='menu']");
    if (!open && submenu?.contains(document.activeElement)) item.focus({ preventScroll: true });
    if (open) this.open.add(key);
    else this.open.delete(key);
    this.focusKey = key;
    this.render();

    const eventName = this.el.dataset.onOpenChange;
    if (eventName) {
      this.hook.pushEvent(eventName, {
        key,
        key_path: [...readKeys(item.dataset.keyPath)],
        open,
        open_keys: [...this.open],
      });
    }
  }

  openAndEnter(item) {
    if (!dataEnabled(item.dataset.hasChildren)) return;
    if (!this.open.has(item.dataset.key)) this.toggleOpen(item.dataset.key);
    const submenu = own(this.entry(item.dataset.key), "ul[role='menu']");
    this.visibleControls().find((child) => child.closest("[role='menu']") === submenu)?.focus({ preventScroll: true });
  }

  closeSubmenu(list) {
    const entry = list?.closest("[data-item-key]");
    if (!entry) return false;
    const item = own(entry, "[data-part='item']");
    item?.focus({ preventScroll: true });
    if (this.open.has(entry.dataset.itemKey)) this.toggleOpen(entry.dataset.itemKey);
    return true;
  }

  closePopups() {
    this.open.clear();
    this.render();
  }

  moveWithin(item, key) {
    const list = item.closest("[role='menu'], [role='group']");
    const items = this.visibleControls().filter((child) => child.closest("[role='menu'], [role='group']") === list);
    if (items.length === 0) return;
    const current = items.indexOf(item);
    const next = key === "Home" ? 0 : key === "End" ? items.length - 1 :
      (current + (key === "ArrowUp" || key === "ArrowLeft" ? -1 : 1) + items.length) % items.length;
    items[next]?.focus({ preventScroll: true });
  }

  onKeydown(event) {
    const item = event.target.closest("[data-part='item']");
    if (!item || !this.el.contains(item) || item.disabled || event.defaultPrevented) return;
    const list = item.closest("[role='menu'], [role='group']");
    const rootList = this.el.querySelector("ul[role='menu']");
    const horizontalRoot = this.el.dataset.mode === "horizontal" && list === rootList;

    if (event.key === "ArrowDown" && horizontalRoot && dataEnabled(item.dataset.hasChildren)) {
      event.preventDefault();
      this.openAndEnter(item);
    } else if (["ArrowDown", "ArrowUp", "Home", "End"].includes(event.key)) {
      event.preventDefault();
      this.moveWithin(item, event.key);
    } else if (event.key === "ArrowRight" && dataEnabled(item.dataset.hasChildren)) {
      event.preventDefault();
      this.openAndEnter(item);
    } else if ((horizontalRoot && ["ArrowLeft", "ArrowRight"].includes(event.key))) {
      event.preventDefault();
      this.moveWithin(item, event.key);
    } else if (event.key === "ArrowLeft" && list !== rootList) {
      event.preventDefault();
      event.stopPropagation();
      this.closeSubmenu(list);
    } else if (event.key === "Escape") {
      if (this.closeSubmenu(list)) {
        event.preventDefault();
        event.stopPropagation();
      } else if (this.popup()) {
        event.preventDefault();
        this.closePopups();
      }
    } else if (event.key === "Tab" && this.popup()) {
      this.closePopups();
    }
  }

  toggleCollapsed() {
    this.collapsed = !this.collapsed;
    this.serverCollapsed = String(this.collapsed);
    this.el.dataset.collapsed = String(this.collapsed);
    this.open.clear();
    this.render();

    const eventName = this.el.dataset.onCollapseChange;
    if (eventName) this.hook.pushEvent(eventName, { collapsed: this.collapsed });
  }

  scrollSelected() {
    const item = this.visibleControls().find((control) => this.selected.has(control.dataset.key));
    try {
      item?.scrollIntoView?.({ block: "nearest", inline: "nearest", container: "nearest" });
    } catch {
      item?.scrollIntoView?.({ block: "nearest", inline: "nearest" });
    }
  }
}

export default {
  mounted() {
    this.menu = new Menu(this.el, this);
    this.menu.init();
  },

  updated() {
    this.menu.update();
  },

  destroyed() {
    this.menu.destroy();
    delete this.menu;
  },
};
