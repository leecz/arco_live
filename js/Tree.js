import { Component } from "./component.js";

function readKeys(value) {
  return new Set(value ? value.split(",").map((key) => decodeURIComponent(key)) : []);
}

function dataEnabled(value) {
  return value === "" || value === "true";
}

function own(node, selector) {
  const row = Array.from(node.children).find((child) => child.classList.contains("ar-tree-node"));
  return row?.querySelector(selector) || null;
}

function childNodes(node) {
  const group = Array.from(node.children).find((child) => child.getAttribute("role") === "group");
  return group ? Array.from(group.children).filter((child) => child.hasAttribute("data-node-key")) : [];
}

class Tree extends Component {
  init() {
    this.expanded = readKeys(this.el.dataset.expandedKeys);
    this.selected = readKeys(this.el.dataset.selectedKeys);
    this.checked = readKeys(this.el.dataset.checkedKeys);
    this.halfChecked = readKeys(this.el.dataset.halfCheckedKeys);
    this.loading = readKeys(this.el.dataset.loadingKeys);
    this.serverExpanded = this.el.dataset.expandedKeys || "";
    this.serverSelected = this.el.dataset.selectedKeys || "";
    this.serverChecked = this.el.dataset.checkedKeys || "";
    this.serverHalfChecked = this.el.dataset.halfCheckedKeys || "";
    this.serverLoading = this.el.dataset.loadingKeys || "";
    this.dragKey = null;
    this.dropKey = null;

    this.listen(this.el, "click", (event) => {
      const expand = event.target.closest("[data-part='expand']");
      if (expand && this.el.contains(expand)) {
        event.preventDefault();
        this.setExpanded(expand.dataset.key, !this.expanded.has(expand.dataset.key), true);
        return;
      }

      const select = event.target.closest("[data-part='node-select']");
      if (select && this.el.contains(select) && !select.disabled) {
        event.preventDefault();
        this.onNodeClick(select.dataset.key);
      }
    });

    this.listen(this.el, "change", (event) => {
      const checkbox = event.target.closest("[data-part='check']");
      if (checkbox && this.el.contains(checkbox)) {
        this.check(checkbox.dataset.key, checkbox.checked, true);
      }
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(this.el, "dragstart", (event) => this.onDragStart(event));
    this.listen(this.el, "dragover", (event) => this.onDragOver(event));
    this.listen(this.el, "dragleave", (event) => this.onDragLeave(event));
    this.listen(this.el, "drop", (event) => this.onDrop(event));
    this.listen(this.el, "dragend", (event) => this.onDragEnd(event));
    this.render();
  }

  update() {
    const expanded = this.el.dataset.expandedKeys || "";
    const selected = this.el.dataset.selectedKeys || "";
    const checked = this.el.dataset.checkedKeys || "";
    const halfChecked = this.el.dataset.halfCheckedKeys || "";
    const loading = this.el.dataset.loadingKeys || "";

    if (expanded !== this.serverExpanded) {
      this.expanded = readKeys(expanded);
      this.serverExpanded = expanded;
    }
    if (selected !== this.serverSelected) {
      this.selected = readKeys(selected);
      this.serverSelected = selected;
    }
    if (checked !== this.serverChecked) {
      this.checked = readKeys(checked);
      this.serverChecked = checked;
    }
    if (halfChecked !== this.serverHalfChecked) {
      this.halfChecked = readKeys(halfChecked);
      this.serverHalfChecked = halfChecked;
    }
    if (loading !== this.serverLoading) {
      this.loading = readKeys(loading);
      this.serverLoading = loading;
    }

    for (const node of this.nodes()) {
      if (childNodes(node).length > 0) this.loading.delete(node.dataset.nodeKey);
    }
    this.render();
  }

  nodes() {
    return Array.from(this.el.querySelectorAll("[data-node-key]"));
  }

  node(key) {
    return this.nodes().find((node) => node.dataset.nodeKey === key);
  }

  setExpanded(key, expanded, emit = false) {
    if (expanded) this.expanded.add(key);
    else this.expanded.delete(key);
    if (expanded) this.maybeLoad(key);
    this.render();

    if (emit) {
      const event = this.el.dataset.onExpand;
      if (event) this.hook.pushEvent(event, { key, expanded, expanded_keys: [...this.expanded] });
    }
  }

  maybeLoad(key) {
    const node = this.node(key);
    const row = node && Array.from(node.children).find((child) => child.classList.contains("ar-tree-node"));
    const event = this.el.dataset.onLoadMore;
    if (!row || !row.hasAttribute("data-load-more") || this.loading.has(key) || childNodes(node).length > 0) return;

    this.loading.add(key);
    if (event) this.hook.pushEvent(event, { key });
  }

  onNodeClick(key) {
    const actions = [...readKeys(this.el.dataset.actionOnClick || "select")];

    for (const action of actions) {
      const select = own(this.node(key), "[data-part='node-select']");
      const checkbox = own(this.node(key), "[data-part='check']");
      const expand = own(this.node(key), "[data-part='expand']");

      if (action === "select" && this.el.dataset.selectable !== "false" && select?.dataset.selectable !== "false") {
        this.select(key, true);
      } else if (action === "check" && checkbox && !checkbox.disabled) {
        this.check(key, !this.checked.has(key), true);
      } else if (action === "expand" && expand) {
        this.setExpanded(key, !this.expanded.has(key), true);
      }
    }
  }

  select(key, emit = false) {
    if (!dataEnabled(this.el.dataset.multiple)) {
      this.selected = new Set([key]);
    } else if (this.selected.has(key)) {
      this.selected.delete(key);
    } else {
      this.selected.add(key);
    }
    this.render();

    if (emit) {
      const event = this.el.dataset.onSelect;
      const selected = this.selected.has(key);
      if (event) this.hook.pushEvent(event, { key, selected, selected_keys: [...this.selected] });
    }
  }

  check(key, checked, emit = false) {
    if (dataEnabled(this.el.dataset.checkStrictly)) {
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

    if (emit) {
      const event = this.el.dataset.onCheck;
      if (event) {
        this.hook.pushEvent(event, {
          key,
          checked,
          checked_keys: this.checkedKeysForEvent(),
          half_checked_keys: [...this.halfChecked],
        });
      }
    }
  }

  setChecked(key, checked) {
    if (checked) this.checked.add(key);
    else this.checked.delete(key);
    this.halfChecked.delete(key);
  }

  recomputeChecks() {
    this.halfChecked.clear();

    for (const node of [...this.nodes()].reverse()) {
      const checkboxes = childNodes(node).map((child) => own(child, "[data-part='check']")).filter(Boolean);
      if (checkboxes.length === 0) continue;

      const key = node.dataset.nodeKey;
      const allChecked = checkboxes.every((checkbox) => this.checked.has(checkbox.dataset.key));
      const anyChecked = checkboxes.some((checkbox) =>
        this.checked.has(checkbox.dataset.key) || this.halfChecked.has(checkbox.dataset.key)
      );

      if (allChecked) this.checked.add(key);
      else this.checked.delete(key);
      if (anyChecked && !allChecked) this.halfChecked.add(key);
    }
  }

  checkedKeysForEvent() {
    const keys = [...this.checked];
    const strategy = this.el.dataset.checkedStrategy || "all";

    if (strategy === "child") {
      return keys.filter((key) => !own(this.node(key), "[data-part='expand']"));
    }
    if (strategy === "parent") {
      return keys.filter((key) => {
        let parent = this.node(key)?.parentElement.closest("[data-node-key]");
        while (parent) {
          if (this.checked.has(parent.dataset.nodeKey)) return false;
          parent = parent.parentElement.closest("[data-node-key]");
        }
        return true;
      });
    }
    return keys;
  }

  render() {
    for (const node of this.nodes()) {
      const key = node.dataset.nodeKey;
      const expanded = this.expanded.has(key);
      const loading = this.loading.has(key);
      const select = own(node, "[data-part='node-select']");
      const expand = own(node, "[data-part='expand']");
      const checkbox = own(node, "[data-part='check']");
      const groupId = select?.getAttribute("aria-controls");
      const group = groupId && document.getElementById(groupId);
      const row = Array.from(node.children).find((child) => child.classList.contains("ar-tree-node"));

      row?.toggleAttribute("data-expanded", expanded);
      row?.toggleAttribute("data-loading", loading);
      if (group) group.hidden = !expanded;
      if (expand) {
        expand.setAttribute("aria-expanded", String(expanded));
        expand.setAttribute("aria-label", expanded ? "收起" : "展开");
      }
      if (select) {
        if (select.getAttribute("aria-controls")) select.setAttribute("aria-expanded", String(expanded));
        if (this.el.dataset.selectable !== "false") {
          select.setAttribute("aria-selected", String(this.selected.has(key)));
        } else {
          select.removeAttribute("aria-selected");
        }
        select.toggleAttribute("data-selected", this.selected.has(key));
      }
      if (checkbox) {
        const indeterminate = this.halfChecked.has(key);
        checkbox.checked = this.checked.has(key);
        checkbox.indeterminate = indeterminate;
        checkbox.setAttribute("aria-checked", indeterminate ? "mixed" : String(this.checked.has(key)));
        checkbox.toggleAttribute("data-indeterminate", indeterminate);
      }
    }

    this.el.setAttribute("aria-busy", String(this.loading.size > 0));
  }

  visibleSelects() {
    return Array.from(this.el.querySelectorAll("[data-part='node-select']")).filter(
      (item) => !item.disabled && !item.closest("ul[hidden]"),
    );
  }

  onKeydown(event) {
    const item = event.target.closest("[data-part='node-select']");
    if (!item || !this.el.contains(item)) return;
    const key = item.dataset.key;

    if (event.altKey && (event.key === "ArrowUp" || event.key === "ArrowDown")) {
      if (this.moveByKeyboard(key, event.key === "ArrowUp" ? "before" : "after")) {
        event.preventDefault();
      }
      return;
    }

    const items = this.visibleSelects();
    const index = items.indexOf(item);

    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      const direction = event.key === "ArrowDown" ? 1 : -1;
      const next = Math.max(0, Math.min(items.length - 1, index + direction));
      items[next]?.focus();
    } else if (event.key === "Home" || event.key === "End") {
      event.preventDefault();
      const target = event.key === "Home" ? items[0] : items[items.length - 1];
      target?.focus();
    } else if (event.key === "ArrowRight" && item.getAttribute("aria-expanded") === "false") {
      event.preventDefault();
      this.setExpanded(key, true, true);
    } else if (event.key === "ArrowLeft" && item.getAttribute("aria-expanded") === "true") {
      event.preventDefault();
      this.setExpanded(key, false, true);
    } else if (event.key === "ArrowLeft") {
      const parent = item.closest("ul[role='group']")?.closest("[data-node-key]");
      event.preventDefault();
      parent?.querySelector("[data-part='node-select']")?.focus();
    }
  }

  moveByKeyboard(key, position) {
    if (!dataEnabled(this.el.dataset.draggable)) return false;
    const node = this.node(key);
    const handle = own(node, "[data-part='drag']");
    if (!handle || handle.disabled) return false;

    const siblings = node ? Array.from(node.parentElement.children).filter((child) => child.hasAttribute("data-node-key")) : [];
    const index = siblings.indexOf(node);
    const target = position === "before" ? siblings[index - 1] : siblings[index + 1];
    if (!target) return false;

    this.emitDrop(key, target.dataset.nodeKey, position);
    return true;
  }

  onDragStart(event) {
    const handle = event.target.closest("[data-part='drag']");
    if (!handle || handle.disabled || !this.el.contains(handle)) return;
    this.dragKey = handle.dataset.key;
    this.el.setAttribute("data-dragging", "");
    event.dataTransfer?.setData("text/plain", this.dragKey);
    if (event.dataTransfer) event.dataTransfer.effectAllowed = "move";

    const eventName = this.el.dataset.onDragStart;
    if (eventName) this.hook.pushEvent(eventName, { key: this.dragKey });
  }

  onDragOver(event) {
    if (!this.dragKey) return;
    const target = event.target.closest("[data-node-key]");
    const source = this.node(this.dragKey);
    if (!target || !this.el.contains(target) || target === source || source?.contains(target)) return;

    event.preventDefault();
    const row = Array.from(target.children).find((child) => child.classList.contains("ar-tree-node"));
    const rect = row?.getBoundingClientRect();
    const ratio = rect && rect.height ? (event.clientY - rect.top) / rect.height : 0.5;
    const position = ratio < 1 / 3 ? "before" : ratio > 2 / 3 ? "after" : "inside";

    this.clearDropTarget();
    this.dropKey = target.dataset.nodeKey;
    this.dropPosition = position;
    target.setAttribute("data-drop-position", position);
    if (event.dataTransfer) event.dataTransfer.dropEffect = "move";
  }

  onDragLeave(event) {
    const target = event.target.closest("[data-node-key]");
    if (target && !target.contains(event.relatedTarget)) this.clearDropTarget();
  }

  onDrop(event) {
    if (!this.dragKey || !this.dropKey) return;
    event.preventDefault();
    this.emitDrop(this.dragKey, this.dropKey, this.dropPosition);
    const eventName = this.el.dataset.onDragEnd;
    if (eventName) this.hook.pushEvent(eventName, { key: this.dragKey });
    this.clearDrag();
  }

  onDragEnd(_event) {
    if (!this.dragKey) return;
    const eventName = this.el.dataset.onDragEnd;
    if (eventName) this.hook.pushEvent(eventName, { key: this.dragKey });
    this.clearDrag();
  }

  emitDrop(dragKey, dropKey, position) {
    const event = this.el.dataset.onDrop;
    if (event) this.hook.pushEvent(event, { drag_key: dragKey, drop_key: dropKey, position });
  }

  clearDropTarget() {
    for (const node of this.nodes()) node.removeAttribute("data-drop-position");
    this.dropKey = null;
    this.dropPosition = null;
  }

  clearDrag() {
    this.clearDropTarget();
    this.el.removeAttribute("data-dragging");
    this.dragKey = null;
  }

  destroy() {
    this.clearDrag();
    super.destroy();
  }
}

export default {
  mounted() {
    this.tree = new Tree(this.el, this);
    this.tree.init();
  },
  updated() {
    this.tree.update();
  },
  destroyed() {
    this.tree.destroy();
    delete this.tree;
  },
};
