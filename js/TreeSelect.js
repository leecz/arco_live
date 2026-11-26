import { Component } from "./component.js";

function decodeValues(value) {
  return value ? value.split(",").map((item) => decodeURIComponent(item)) : [];
}

function dataEnabled(value) {
  return value === "" || value === "true";
}

function own(node, selector) {
  const row = node && Array.from(node.children).find((child) => child.classList.contains("ar-tree-select-node"));
  return row?.querySelector(selector) || null;
}

function childNodes(node) {
  const group = node && Array.from(node.children).find((child) => child.getAttribute("role") === "group");
  return group ? Array.from(group.children).filter((child) => child.hasAttribute("data-node-key")) : [];
}

class TreeSelect extends Component {
  init() {
    const checked = this.el.dataset.checkedKeys;
    this.value = decodeValues(this.treeCheckable() && checked !== undefined ? checked : this.el.dataset.value);
    this.expanded = new Set(decodeValues(this.el.dataset.expandedKeys));
    this.halfChecked = new Set(decodeValues(this.el.dataset.halfCheckedKeys));
    this.loading = new Set(decodeValues(this.el.dataset.loadingKeys));
    this.serverValue = this.el.dataset.value || "";
    this.serverChecked = checked;
    this.serverHalfChecked = this.el.dataset.halfCheckedKeys || "";
    this.serverExpanded = this.el.dataset.expandedKeys || "";
    this.serverLoading = this.el.dataset.loadingKeys || "";
    this.searchValue = this.el.dataset.inputValue || "";
    this.open = false;
    this.activeKey = null;

    this.listen(this.el, "click", (event) => {
      const remove = event.target.closest("[data-part='tag-remove']");
      if (remove && this.el.contains(remove)) {
        event.preventDefault();
        this.selectValue(remove.dataset.value, true);
        return;
      }

      const trigger = event.target.closest("[data-part='trigger']");
      if (trigger && this.el.contains(trigger) && trigger.getAttribute("aria-disabled") !== "true") {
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

      const expand = event.target.closest("[data-part='expand']");
      if (expand && this.el.contains(expand)) {
        event.preventDefault();
        this.setExpanded(expand.dataset.key, !this.expanded.has(expand.dataset.key));
        return;
      }

      if (event.target.closest("[data-part='check']")) return;
      const item = event.target.closest("[data-part='item']");
      if (item && this.el.contains(item) && !this.disabled(item)) {
        event.preventDefault();
        this.selectValue(item.dataset.value, true);
      }
    });

    this.listen(this.el, "change", (event) => {
      const checkbox = event.target.closest("[data-part='check']");
      if (checkbox && this.el.contains(checkbox)) {
        this.check(checkbox.dataset.key, checkbox.checked, true);
      }
    });

    this.listen(this.el, "input", (event) => {
      const search = event.target.closest("[data-part='search-input']");
      if (search) this.setSearchValue(search.value, "manual", true);
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(this.el, "mousemove", (event) => {
      const item = event.target.closest("[data-part='item']");
      if (item && this.el.contains(item) && !this.disabled(item)) {
        this.setActive(item.dataset.value, false);
      }
    });
    this.listen(document, "click", (event) => {
      if (this.open && !this.el.contains(event.target)) this.setOpen(false);
    });

    this.syncDisabled();
    this.render();
    this.setOpen(this.el.hasAttribute("data-default-open"), false);
  }

  update() {
    const value = this.el.dataset.value || "";
    const checked = this.el.dataset.checkedKeys;
    const halfChecked = this.el.dataset.halfCheckedKeys || "";
    const expanded = this.el.dataset.expandedKeys || "";
    const loading = this.el.dataset.loadingKeys || "";
    this.syncDisabled();

    const nextValue = this.treeCheckable() && checked !== undefined ? checked : value;
    if (nextValue !== (this.treeCheckable() ? this.serverChecked : this.serverValue)) {
      this.value = decodeValues(nextValue);
      this.serverValue = value;
      this.serverChecked = checked;
    } else {
      this.serverValue = value;
      this.serverChecked = checked;
    }
    if (halfChecked !== this.serverHalfChecked) {
      this.halfChecked = new Set(decodeValues(halfChecked));
      this.serverHalfChecked = halfChecked;
    }
    if (expanded !== this.serverExpanded) {
      this.expanded = new Set(decodeValues(expanded));
      this.serverExpanded = expanded;
    }
    if (loading !== this.serverLoading) {
      this.loading = new Set(decodeValues(loading));
      this.serverLoading = loading;
    }

    const inputValue = this.el.dataset.inputValue;
    if (inputValue !== undefined && inputValue !== this.searchValue) {
      this.setSearchValue(inputValue, "manual", false);
    }

    for (const node of this.el.querySelectorAll("[data-node-key]")) {
      if (childNodes(node).length > 0) this.loading.delete(node.dataset.nodeKey);
    }

    this.render();
    const open = this.el.dataset.open;
    if (open !== undefined && dataEnabled(open) !== this.open) this.setOpen(dataEnabled(open), false);

    if (this.open) {
      const active = this.visibleItems().find((item) => item.value === this.activeKey);
      const first = this.visibleItems().find((item) => !this.disabled(item.el));
      this.setActive((active || first)?.value || null, false);
    }
  }

  multiple() {
    return this.el.dataset.mode === "multiple";
  }

  treeCheckable() {
    return dataEnabled(this.el.dataset.treeCheckable);
  }

  values() {
    if (!this.treeCheckable()) return this.value;
    const strategy = this.el.dataset.treeCheckedStrategy || "all";
    if (strategy === "all") return this.value;

    if (strategy === "child") {
      return this.value.filter((key) => !own(this.node(key), "[data-part='expand']"));
    }

    return this.value.filter((key) => {
      let parent = this.node(key)?.parentElement.closest("[data-node-key]");
      while (parent) {
        if (this.value.includes(parent.dataset.nodeKey)) return false;
        parent = parent.parentElement.closest("[data-node-key]");
      }
      return true;
    });
  }

  node(key) {
    return Array.from(this.el.querySelectorAll("[data-node-key]")).find(
      (node) => node.dataset.nodeKey === key,
    );
  }

  items() {
    return Array.from(this.el.querySelectorAll("[data-part='item']")).map((el) => ({
      el,
      value: el.dataset.value,
      label: el.dataset.label,
    }));
  }

  visibleItems() {
    return this.items().filter((item) => !item.el.closest("ul[hidden], li[hidden]"));
  }

  disabled(item) {
    return item.dataset.disabled === "" || item.dataset.disabled === "true";
  }

  syncDisabled() {
    const disabled = this.el.dataset.disabled === "" || this.el.dataset.disabled === "true";
    const trigger = this.el.querySelector("[data-part='trigger']");
    if (trigger) {
      trigger.disabled = disabled;
      trigger.setAttribute("aria-disabled", String(disabled));
    }
    if (disabled && this.open) this.setOpen(false, false);
  }

  setExpanded(key, expanded) {
    if (expanded) this.expanded.add(key);
    else this.expanded.delete(key);
    if (expanded) this.maybeLoad(key);
    this.renderExpansion();

    const event = this.el.dataset.onExpand;
    if (event) this.hook.pushEvent(event, { key, expanded, expanded_keys: [...this.expanded] });

    if (this.activeKey && !this.visibleItems().some((item) => item.value === this.activeKey)) {
      this.setActive(key);
    }
  }

  maybeLoad(key) {
    const row = this.node(key) && Array.from(this.node(key).children).find((child) =>
      child.classList.contains("ar-tree-select-node")
    );
    const event = this.el.dataset.onLoadMore;
    if (!row || !row.hasAttribute("data-load-more") || this.loading.has(key) || childNodes(this.node(key)).length > 0) return;

    this.loading.add(key);
    this.renderExpansion();
    if (event) this.hook.pushEvent(event, { key });
  }

  render() {
    this.renderValue();
    this.renderExpansion();
    this.syncNative();
    this.applyFilter();
  }

  renderExpansion() {
    for (const node of this.el.querySelectorAll("[data-node-key]")) {
      const key = node.dataset.nodeKey;
      const expanded = this.expanded.has(key);
      const item = own(node, "[data-part='item']");
      const expand = own(node, "[data-part='expand']");
      const groupId = item?.getAttribute("aria-controls");
      const group = groupId && document.getElementById(groupId);
      const row = Array.from(node.children).find((child) => child.classList.contains("ar-tree-select-node"));
      const loading = this.loading.has(key);

      row?.toggleAttribute("data-loading", loading);
      if (group && !this.searchValue) group.hidden = !expanded;
      if (item?.getAttribute("aria-controls")) item.setAttribute("aria-expanded", String(expanded));
      if (expand) {
        expand.setAttribute("aria-expanded", String(expanded));
        expand.setAttribute("aria-label", expanded ? "收起" : "展开");
      }
    }
  }

  writeContent(target, item, fallback) {
    const content = item?.el.querySelector("[data-node-content]");
    target.replaceChildren();
    if (content) target.append(content.cloneNode(true));
    else target.textContent = item?.label || fallback;
  }

  renderValue() {
    const values = this.values();
    const selectedItems = this.items().filter((item) => values.includes(item.value));
    const wrapper = this.el.querySelector("[data-part='label-wrapper']");
    const label = this.el.querySelector("[data-part='label']");
    const placeholder = wrapper?.dataset.placeholder || "请选择";

    if (this.multiple()) {
      if (label) {
        label.textContent = placeholder;
        label.hidden = values.length > 0;
      }
      const tags = this.el.querySelector("[data-part='tags']");
      if (tags) {
        const maxTagCount = this.el.dataset.maxTagCount;
        const limit = maxTagCount === undefined ? selectedItems.length : Math.max(0, Number(maxTagCount));
        const visible = selectedItems.slice(0, limit);
        const children = visible.map((item) => this.renderTag(item));
        if (selectedItems.length > visible.length) {
          const overflow = document.createElement("span");
          overflow.className = "ar-select-tag";
          overflow.dataset.part = "overflow";
          overflow.textContent = `+${selectedItems.length - visible.length}`;
          children.push(overflow);
        }
        tags.replaceChildren(...children);
      }
    } else if (label) {
      this.writeContent(label, selectedItems[0], placeholder);
    }

    wrapper?.setAttribute("data-placeholder-active", String(values.length === 0));
    for (const option of this.items()) {
      const selected = this.value.includes(option.value);
      option.el.setAttribute("aria-selected", String(selected));
      option.el.dataset.state = selected ? "checked" : "unchecked";
      const checkbox = option.el.parentElement?.querySelector("[data-part='check']");
      if (checkbox) {
        const indeterminate = this.halfChecked.has(option.value);
        checkbox.checked = selected;
        checkbox.indeterminate = indeterminate;
        checkbox.setAttribute("aria-checked", indeterminate ? "mixed" : String(selected));
      }
    }

    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = values.length === 0;
  }

  renderTag(item) {
    const tag = document.createElement("span");
    tag.className = "ar-select-tag";
    tag.dataset.part = "tag";
    tag.dataset.value = item.value;
    const content = document.createElement("span");
    content.dataset.tagContent = "";
    this.writeContent(content, item, item.label);
    tag.append(content);

    if (this.el.dataset.removableTags !== "false" && !this.disabled(item.el)) {
      const remove = document.createElement("button");
      remove.type = "button";
      remove.className = "ar-select-tag-remove";
      remove.dataset.part = "tag-remove";
      remove.dataset.value = item.value;
      remove.setAttribute("aria-label", `删除 ${item.label}`);
      remove.textContent = "×";
      tag.append(remove);
    }
    return tag;
  }

  syncNative() {
    const select = this.el.querySelector("[data-part='hidden-select']");
    if (!select) return;
    for (const option of select.options) option.selected = this.values().includes(option.value);
  }

  selectValue(value, emit = false) {
    if (this.treeCheckable()) {
      this.check(value, !this.value.includes(value), emit);
      return;
    }

    let selected;
    if (this.multiple()) {
      selected = !this.value.includes(value);
      this.value = selected ? [...this.value, value] : this.value.filter((item) => item !== value);
    } else {
      this.value = [value];
      selected = true;
    }

    this.finishSelection(value, selected, emit);
  }

  check(key, checked, emit = false) {
    if (dataEnabled(this.el.dataset.treeCheckStrictly)) {
      this.setChecked(key, checked);
    } else {
      const node = this.node(key);
      this.setChecked(key, checked);
      for (const checkbox of node?.querySelectorAll("[data-part='check']") || []) {
        if (!checkbox.disabled) this.setChecked(checkbox.dataset.key, checked);
      }
      this.recomputeChecks();
    }
    this.render();
    this.finishSelection(key, checked, emit, false);
  }

  setChecked(key, checked) {
    if (checked) this.value = [...new Set([...this.value, key])];
    else this.value = this.value.filter((item) => item !== key);
    this.halfChecked.delete(key);
  }

  recomputeChecks() {
    this.halfChecked.clear();

    for (const node of Array.from(this.el.querySelectorAll("[data-node-key]")).reverse()) {
      const checkboxes = childNodes(node).map((child) => own(child, "[data-part='check']")).filter(Boolean);
      if (checkboxes.length === 0) continue;
      const key = node.dataset.nodeKey;
      const allChecked = checkboxes.every((checkbox) => this.value.includes(checkbox.dataset.key));
      const anyChecked = checkboxes.some((checkbox) =>
        this.value.includes(checkbox.dataset.key) || this.halfChecked.has(checkbox.dataset.key)
      );
      if (allChecked) this.setChecked(key, true);
      else this.setChecked(key, false);
      if (anyChecked && !allChecked) this.halfChecked.add(key);
    }
  }

  finishSelection(key, selected, emit, render = true) {
    if (render) this.render();
    this.setActive(key, false);
    if (emit) {
      this.emitChange();
      const item = this.items().find((entry) => entry.value === key);
      const event = this.el.dataset[selected ? "onSelect" : "onDeselect"];
      if (event) this.hook.pushEvent(event, { key, label: item?.label || key });
    }

    if (!this.multiple()) {
      this.setOpen(false);
      this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
    } else if (!dataEnabled(this.el.dataset.retainSearch)) {
      this.setSearchValue("", "optionChecked", true);
    }
  }

  emitChange() {
    const select = this.el.querySelector("[data-part='hidden-select']");
    select?.dispatchEvent(new Event("change", { bubbles: true }));
    const event = this.el.dataset.onValueChange;
    if (!event) return;

    const selected = this.items().filter((item) => this.values().includes(item.value));
    const values = this.values();
    const labelInValue = dataEnabled(this.el.dataset.labelInValue);
    this.hook.pushEvent(event, {
      value: labelInValue
        ? values.map((value) => ({ value, label: this.items().find((item) => item.value === value)?.label || value }))
        : values,
      valueAsString: this.multiple() ? selected.map((item) => item.label) : selected[0]?.label || "",
      half_checked_keys: [...this.halfChecked],
    });
  }

  clear() {
    this.value = [];
    this.halfChecked.clear();
    this.render();
    this.emitChange();
    const event = this.el.dataset.onClear;
    if (event) this.hook.pushEvent(event, { open: this.open });
  }

  setOpen(open, emit = true) {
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
    }
    trigger?.setAttribute("aria-expanded", String(open));

    if (open) {
      const enabled = this.visibleItems().filter((item) => !this.disabled(item.el));
      const selected = enabled.find((item) => this.values().includes(item.value));
      this.setActive((selected || enabled[0])?.value || null);
      this.el.querySelector("[data-part='search-input']")?.focus({ preventScroll: true });
    } else {
      this.setActive(null, false);
      if (this.searchValue) this.setSearchValue("", "optionListHide", true);
    }

    if (emit) {
      const event = this.el.dataset.onVisibleChange;
      if (event) this.hook.pushEvent(event, { open });
    }
  }

  setActive(key, focus = true) {
    this.activeKey = key;
    for (const item of this.items()) item.el.toggleAttribute("data-highlighted", item.value === key);

    const trigger = this.el.querySelector("[data-part='trigger']");
    if (key) {
      const item = this.items().find((entry) => entry.value === key);
      trigger?.setAttribute("aria-activedescendant", item?.el.id || "");
      if (focus) item?.el.focus({ preventScroll: true });
    } else {
      trigger?.removeAttribute("aria-activedescendant");
    }
  }

  moveActive(direction) {
    const items = this.visibleItems().filter((item) => !this.disabled(item.el));
    if (items.length === 0) return;
    const current = items.findIndex((item) => item.value === this.activeKey);
    const next = current < 0
      ? direction > 0 ? 0 : items.length - 1
      : (current + direction + items.length) % items.length;
    this.setActive(items[next].value);
  }

  setSearchValue(value, reason, emit) {
    const changed = value !== this.searchValue;
    this.searchValue = value;
    const input = this.el.querySelector("[data-part='search-input']");
    if (input && input.value !== value) input.value = value;
    this.applyFilter();

    if (emit && changed) {
      const inputEvent = this.el.dataset.onInputValueChange;
      if (inputEvent) this.hook.pushEvent(inputEvent, { value, reason });
      const searchEvent = this.el.dataset.onSearch;
      if (searchEvent) this.hook.pushEvent(searchEvent, { value });
    }
  }

  applyFilter() {
    const query = this.searchValue.trim().toLocaleLowerCase();
    const nodes = Array.from(this.el.querySelectorAll("[data-node-key]"));
    if (!query) {
      for (const node of nodes) node.hidden = false;
      this.renderExpansion();
    } else {
      const visible = new Set();
      for (const item of this.items()) {
        if (!item.label.toLocaleLowerCase().includes(query)) continue;
        let node = item.el.closest("[data-node-key]");
        while (node) {
          visible.add(node);
          node = node.parentElement.closest("[data-node-key]");
        }
      }
      for (const node of nodes) node.hidden = !visible.has(node);
      for (const group of this.el.querySelectorAll(".ar-tree-select-group")) group.hidden = false;
    }

    const empty = this.el.querySelector("[data-part='filter-empty']");
    if (empty) empty.hidden = this.visibleItems().length > 0;
  }

  onKeydown(event) {
    const trigger = event.target.closest("[data-part='trigger']");
    const item = event.target.closest("[data-part='item']");
    const search = event.target.closest("[data-part='search-input']");
    if ((!trigger && !item && !search) || event.defaultPrevented) return;
    if (trigger && trigger.getAttribute("aria-disabled") === "true") return;

    if (event.key === "Escape" && this.open) {
      event.preventDefault();
      this.setOpen(false);
      this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
      return;
    }

    if (event.key === "Enter" || (event.key === " " && (item || trigger))) {
      event.preventDefault();
      if (this.open && item) this.selectValue(item.dataset.value, true);
      else if (this.open && search && this.activeKey) this.selectValue(this.activeKey, true);
      else this.setOpen(!this.open);
      return;
    }

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      if (!this.open) this.setOpen(true);
      this.moveActive(event.key === "ArrowDown" ? 1 : -1);
      return;
    }

    if (item && (event.key === "ArrowRight" || event.key === "ArrowLeft")) {
      const expanded = this.expanded.has(item.dataset.value);
      if (item.hasAttribute("data-has-children") && ((event.key === "ArrowRight" && !expanded) || (event.key === "ArrowLeft" && expanded))) {
        event.preventDefault();
        this.setExpanded(item.dataset.value, !expanded);
      }
      return;
    }

    if (event.key === "Home" || event.key === "End") {
      event.preventDefault();
      const enabled = this.visibleItems().filter((entry) => !this.disabled(entry.el));
      const target = event.key === "Home" ? enabled[0] : enabled[enabled.length - 1];
      if (target) this.setActive(target.value);
      return;
    }

    if (event.key === "Tab" && this.open) this.setOpen(false);
  }
}

export default {
  mounted() {
    this.treeSelect = new TreeSelect(this.el, this);
    this.treeSelect.init();
  },
  updated() {
    this.treeSelect.update();
  },
  destroyed() {
    this.treeSelect.destroy();
    delete this.treeSelect;
  },
};
