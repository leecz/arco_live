// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import TreeHook from "../../js/Tree.js";

let hook;

function mount({ multiple = false, selected = "", checked = "", strict = false } = {}) {
  document.body.innerHTML = `<ul id="files" data-selectable data-multiple="${multiple}" data-expanded-keys="" data-selected-keys="${selected}" data-checked-keys="${checked}" data-on-expand="expanded" data-on-select="selected" data-on-check="checked" data-check-strictly="${strict}" data-checked-strategy="all" data-action-on-click="select" data-loading-keys="" data-draggable="false">
    <li data-node-key="documents"><div class="ar-tree-node"><button type="button" data-part="expand" data-key="documents">展开</button><input type="checkbox" data-part="check" data-key="documents"><button type="button" data-part="node-select" data-key="documents" aria-controls="documents-group">文档</button></div><ul id="documents-group" role="group" hidden>
      <li data-node-key="guides"><div class="ar-tree-node"><input type="checkbox" data-part="check" data-key="guides"><button type="button" data-part="node-select" data-key="guides">指南</button></div></li>
      <li data-node-key="api"><div class="ar-tree-node"><input type="checkbox" data-part="check" data-key="api"><button type="button" data-part="node-select" data-key="api">API</button></div></li>
    </ul></li>
    <li data-node-key="downloads"><div class="ar-tree-node"><input type="checkbox" data-part="check" data-key="downloads"><button type="button" data-part="node-select" data-key="downloads">下载</button></div></li>
  </ul>`;
  const el = document.getElementById("files");
  hook = { ...TreeHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const select = (key) => hook.el.querySelector(`[data-part="node-select"][data-key="${key}"]`);
const group = () => document.getElementById("documents-group");

afterEach(() => {
  if (hook?.tree) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveTree", () => {
  it("expands and collapses nodes with events", () => {
    mount();
    const expand = hook.el.querySelector("[data-part=expand]");
    expand.click();
    expect(group().hidden).toBe(false);
    expect(expand.getAttribute("aria-expanded")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("expanded", {
      key: "documents",
      expanded: true,
      expanded_keys: ["documents"],
    });

    expand.click();
    expect(group().hidden).toBe(true);
  });

  it("selects single and multiple values", () => {
    mount();
    select("documents").click();
    expect(select("documents").getAttribute("aria-selected")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("selected", {
      key: "documents",
      selected: true,
      selected_keys: ["documents"],
    });

    hook.destroyed();
    mount({ multiple: true });
    select("documents").click();
    select("downloads").click();
    expect(select("documents").getAttribute("aria-selected")).toBe("true");
    expect(select("downloads").getAttribute("aria-selected")).toBe("true");
    select("documents").click();
    expect(select("documents").getAttribute("aria-selected")).toBe("false");
  });

  it("checks nodes and applies explicit server updates", () => {
    mount({ checked: "documents" });
    const checkbox = hook.el.querySelector("[data-part=check][data-key=downloads]");
    checkbox.click();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("checked", {
      key: "downloads",
      checked: true,
      checked_keys: ["downloads"],
      half_checked_keys: [],
    });

    hook.el.dataset.checkedKeys = "downloads";
    hook.updated();
    expect(checkbox.checked).toBe(true);
  });

  it("supports keyboard expansion and visible-node navigation", () => {
    mount();
    select("documents").focus();
    select("documents").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowRight", bubbles: true }));
    expect(group().hidden).toBe(false);
    select("documents").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(document.activeElement).toBe(select("guides"));
    select("guides").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowLeft", bubbles: true }));
    expect(document.activeElement).toBe(select("documents"));
  });

  it("cascades checks and reports half-checked parents", () => {
    mount();
    const documents = hook.el.querySelector("[data-part=check][data-key=documents]");
    const guides = hook.el.querySelector("[data-part=check][data-key=guides]");

    documents.click();
    expect(guides.checked).toBe(true);
    expect(documents.indeterminate).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("checked", expect.objectContaining({
      checked_keys: ["documents", "guides", "api"],
      half_checked_keys: [],
    }));

    guides.click();
    expect(documents.checked).toBe(false);
    expect(documents.indeterminate).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("checked", expect.objectContaining({
      checked_keys: ["api"],
      half_checked_keys: ["documents"],
    }));

    hook.el.dataset.checkedStrategy = "child";
    documents.click();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("checked", expect.objectContaining({
      checked_keys: ["api", "guides"],
    }));
  });

  it("keeps checks independent in strict mode", () => {
    mount({ strict: true });
    hook.el.querySelector("[data-part=check][data-key=documents]").click();
    expect(hook.el.querySelector("[data-part=check][data-key=guides]").checked).toBe(false);
    expect(hook.el.querySelector("[data-part=check][data-key=downloads]").checked).toBe(false);
  });

  it("supports combined click actions", () => {
    mount();
    hook.el.dataset.actionOnClick = "check,expand";
    select("documents").click();

    expect(group().hidden).toBe(false);
    expect(hook.el.querySelector("[data-part=check][data-key=documents]").checked).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("expanded", expect.any(Object));
    expect(hook.pushEvent).toHaveBeenCalledWith("checked", expect.any(Object));
    expect(hook.pushEvent).not.toHaveBeenCalledWith("selected", expect.any(Object));
  });

  it("requests and finishes asynchronous child loading", () => {
    mount();
    hook.el.dataset.onLoadMore = "load";
    hook.el.insertAdjacentHTML("beforeend", `<li data-node-key="remote"><div class="ar-tree-node" data-load-more><button type="button" data-part="expand" data-key="remote">展开</button><button type="button" data-part="node-select" data-key="remote">远程</button></div><ul id="remote-group" role="group" hidden></ul></li>`);
    const remote = hook.el.querySelector("[data-node-key=remote]");
    const expand = remote.querySelector("[data-part=expand]");
    remote.querySelector("[data-part=node-select]").setAttribute("aria-controls", "remote-group");

    expand.click();
    expect(remote.querySelector(".ar-tree-node").hasAttribute("data-loading")).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("load", { key: "remote" });

    document.getElementById("remote-group").insertAdjacentHTML("beforeend", '<li data-node-key="remote-child"><div class="ar-tree-node"><button type="button" data-part="node-select" data-key="remote-child">子节点</button></div></li>');
    hook.el.dataset.loadingKeys = "";
    hook.updated();
    expect(remote.querySelector(".ar-tree-node").hasAttribute("data-loading")).toBe(false);
  });

  it("emits pointer and keyboard drop events without local reordering", () => {
    mount();
    hook.el.setAttribute("data-draggable", "");
    hook.el.dataset.onDragStart = "drag-start";
    hook.el.dataset.onDragEnd = "drag-end";
    hook.el.dataset.onDrop = "drop";
    for (const key of ["documents", "downloads"]) {
      hook.el.querySelector(`[data-node-key=${key}] > .ar-tree-node`).insertAdjacentHTML("beforeend", `<button type="button" draggable="true" data-part="drag" data-key="${key}">拖动</button>`);
    }

    const handle = hook.el.querySelector("[data-part=drag][data-key=documents]");
    const start = new Event("dragstart", { bubbles: true });
    Object.defineProperty(start, "dataTransfer", { value: { setData: vi.fn(), effectAllowed: "" } });
    handle.dispatchEvent(start);
    expect(hook.pushEvent).toHaveBeenCalledWith("drag-start", { key: "documents" });

    const target = hook.el.querySelector("[data-node-key=downloads] > .ar-tree-node");
    target.getBoundingClientRect = () => ({ top: 0, height: 30 });
    const over = new Event("dragover", { bubbles: true, cancelable: true });
    Object.defineProperties(over, {
      clientY: { value: 25 },
      dataTransfer: { value: { dropEffect: "" } },
    });
    target.dispatchEvent(over);
    const drop = new Event("drop", { bubbles: true, cancelable: true });
    target.dispatchEvent(drop);

    expect(hook.pushEvent).toHaveBeenCalledWith("drop", {
      drag_key: "documents",
      drop_key: "downloads",
      position: "after",
    });
    expect(hook.pushEvent).toHaveBeenCalledWith("drag-end", { key: "documents" });
    expect(hook.el.querySelector("[data-node-key=documents]").nextElementSibling.dataset.nodeKey).toBe("downloads");

    select("documents").dispatchEvent(new KeyboardEvent("keydown", {
      key: "ArrowDown",
      altKey: true,
      bubbles: true,
    }));
    expect(hook.pushEvent).toHaveBeenCalledWith("drop", {
      drag_key: "documents",
      drop_key: "downloads",
      position: "after",
    });
  });

  it("preserves local state on unchanged echoes and cleans up listeners", () => {
    mount();
    const expand = hook.el.querySelector("[data-part=expand]");
    expand.click();
    hook.updated();
    expect(group().hidden).toBe(false);
    hook.destroyed();
    expand.click();
    expect(group().hidden).toBe(false);
  });
});
