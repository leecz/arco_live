// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import TreeSelectHook from "../../js/TreeSelect.js";

let hook;

function mount(value = "guides", mode = "single") {
  const multiple = mode === "multiple";
  const values = value ? value.split(",") : [];
  const selected = (key) => values.includes(key) ? "selected" : "";
  document.body.innerHTML = `<form><div id="category" data-value="${value}" data-expanded-keys="" data-mode="${mode}" data-disabled="false" data-on-value-change="changed">
    <select data-part="hidden-select" name="${multiple ? "category[]" : "category"}" ${multiple ? "multiple" : ""}>${multiple ? "" : '<option value=""></option>'}<option value="documents" ${selected("documents")}>文档</option><option value="guides" ${selected("guides")}>指南</option><option value="downloads" ${selected("downloads")}>下载</option><option value="api" ${selected("api")}>API</option></select>
    <div role="combobox" tabindex="0" data-part="trigger"><span data-part="label-wrapper" data-placeholder="请选择"><span data-part="label">请选择</span><span data-part="tags"></span></span></div>
    <button type="button" data-part="clear">清除</button>
    <div data-part="positioner" hidden><ul data-part="content" hidden>
      <li data-node-key="documents"><div class="ar-tree-select-node"><button type="button" data-part="expand" data-key="documents">展开</button><input type="checkbox" data-part="check" data-key="documents"><div id="category-documents" data-part="item" data-value="documents" data-label="文档" data-has-children aria-controls="documents-group" tabindex="-1">文档</div></div><ul id="documents-group" class="ar-tree-select-group" role="group" hidden><li data-node-key="guides"><div class="ar-tree-select-node"><input type="checkbox" data-part="check" data-key="guides"><div id="category-guides" data-part="item" data-value="guides" data-label="指南" tabindex="-1">指南</div></div></li><li data-node-key="api"><div class="ar-tree-select-node"><input type="checkbox" data-part="check" data-key="api"><div id="category-api" data-part="item" data-value="api" data-label="API" tabindex="-1">API</div></div></li></ul></li>
      <li data-node-key="downloads"><div id="category-downloads" data-part="item" data-value="downloads" data-label="下载" tabindex="-1">下载</div></li>
    </ul></div>
  </div></form>`;
  const el = document.getElementById("category");
  hook = { ...TreeSelectHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const item = (key) => hook.el.querySelector(`[data-part="item"][data-value="${key}"]`);
const group = () => document.getElementById("documents-group");
const submitted = () => new FormData(document.querySelector("form")).get("category");
const submittedMultiple = () => new FormData(document.querySelector("form")).getAll("category[]").filter(Boolean);
const nativeValues = () => Array.from(hook.el.querySelector("select").options).filter((option) => option.selected).map((option) => option.value);

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveTreeSelect", () => {
  it("renders selected values even in collapsed branches", () => {
    mount();
    expect(submitted()).toBe("guides");
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("指南");
    expect(group().hidden).toBe(true);
  });

  it("expands without selecting and selects a single value", () => {
    mount("");
    hook.el.querySelector("[data-part=expand]").click();
    expect(group().hidden).toBe(false);
    expect(submitted()).toBe("");
    item("guides").click();
    expect(submitted()).toBe("guides");
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("指南");
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { value: ["guides"], valueAsString: "指南", half_checked_keys: [] });
  });

  it("toggles multiple values, keeps the dropdown open, and clears", () => {
    mount("guides,downloads", "multiple");
    const native = hook.el.querySelector("select");
    expect(native.multiple).toBe(true);
    expect(Array.from(native.selectedOptions).map((option) => option.value)).toEqual(["guides", "downloads"]);
    expect(hook.el.querySelectorAll("[data-part=tag]")).toHaveLength(2);
    hook.el.querySelector("[data-part=trigger]").click();
    item("downloads").click();
    expect(submittedMultiple()).toEqual(["guides"]);
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(false);
    hook.el.querySelector("[data-part=clear]").click();
    expect(submittedMultiple()).toEqual([]);
    expect(hook.el.querySelectorAll("[data-part=tag]")).toHaveLength(0);
  });

  it("supports keyboard expansion, visible navigation, and selection", () => {
    mount("");
    const trigger = hook.el.querySelector("[data-part=trigger]");
    trigger.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    expect(document.activeElement).toBe(item("documents"));
    item("documents").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowRight", bubbles: true }));
    expect(group().hidden).toBe(false);
    item("documents").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(document.activeElement).toBe(item("guides"));
    item("guides").dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    expect(submitted()).toBe("guides");
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
  });

  it("filters matching nodes and their ancestors with search events", () => {
    mount("");
    hook.el.dataset.onSearch = "search";
    hook.el.dataset.onInputValueChange = "input";
    const positioner = hook.el.querySelector("[data-part=positioner]");
    positioner.insertAdjacentHTML("afterbegin", '<input type="search" data-part="search-input">');
    hook.el.querySelector("[data-part=content]").insertAdjacentHTML("beforeend", '<li data-part="filter-empty" hidden>暂无选项</li>');
    hook.el.querySelector("[data-part=trigger]").click();
    const input = hook.el.querySelector("[data-part=search-input]");
    input.value = "指南";
    input.dispatchEvent(new Event("input", { bubbles: true }));

    expect(item("guides").closest("li").hidden).toBe(false);
    expect(item("documents").closest("li").hidden).toBe(false);
    expect(item("downloads").closest("li").hidden).toBe(true);
    expect(group().hidden).toBe(false);
    expect(hook.pushEvent).toHaveBeenCalledWith("input", { value: "指南", reason: "manual" });
    expect(hook.pushEvent).toHaveBeenCalledWith("search", { value: "指南" });

    input.value = "不存在";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(hook.el.querySelector("[data-part=filter-empty]").hidden).toBe(false);
  });

  it("cascades checkbox selection and emits half-checked keys", () => {
    mount("", "multiple");
    hook.el.setAttribute("data-tree-checkable", "");
    hook.el.dataset.treeCheckStrictly = "false";
    hook.el.dataset.treeCheckedStrategy = "all";
    const documents = hook.el.querySelector("[data-part=check][data-key=documents]");
    const guides = hook.el.querySelector("[data-part=check][data-key=guides]");

    documents.click();
    expect(hook.treeSelect.value).toEqual(["documents", "guides", "api"]);
    expect(Array.from(hook.el.querySelector("select").selectedOptions).map((option) => option.value)).toEqual(["documents", "guides", "api"]);
    expect(nativeValues()).toEqual(["documents", "guides", "api"]);
    guides.click();
    expect(documents.indeterminate).toBe(true);
    expect(nativeValues()).toEqual(["api"]);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", expect.objectContaining({
      value: ["api"],
      half_checked_keys: ["documents"],
    }));

    hook.el.dataset.treeCheckedStrategy = "parent";
    documents.click();
    expect(nativeValues()).toEqual(["documents"]);
  });

  it("limits tags, removes values, and emits label_in_value payloads", () => {
    mount("guides,downloads", "multiple");
    hook.el.dataset.maxTagCount = "1";
    hook.el.setAttribute("data-label-in-value", "");
    hook.el.dataset.onDeselect = "deselect";
    hook.updated();

    expect(hook.el.querySelectorAll("[data-part=tag]")).toHaveLength(1);
    expect(hook.el.querySelector("[data-part=overflow]").textContent).toBe("+1");
    hook.el.querySelector("[data-part=tag-remove][data-value=guides]").click();

    expect(hook.treeSelect.value).toEqual(["downloads"]);
    expect(submittedMultiple()).toEqual(["downloads"]);
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", expect.objectContaining({
      value: [{ value: "downloads", label: "下载" }],
    }));
    expect(hook.pushEvent).toHaveBeenCalledWith("deselect", { key: "guides", label: "指南" });
  });

  it("honors controlled popup visibility and emits visibility changes", () => {
    mount("");
    hook.el.dataset.onVisibleChange = "visible";
    hook.el.querySelector("[data-part=trigger]").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("visible", { open: true });
    hook.el.dataset.open = "false";
    hook.updated();
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
  });

  it("loads remote children and clones custom selected content", () => {
    mount("");
    hook.el.dataset.onLoadMore = "load";
    hook.el.insertAdjacentHTML("beforeend", `<li data-node-key="remote"><div class="ar-tree-select-node" data-load-more><button type="button" data-part="expand" data-key="remote">展开</button><div id="category-remote" data-part="item" data-value="remote" data-label="远程" aria-controls="remote-group" tabindex="-1">远程</div></div><ul id="remote-group" role="group" hidden></ul></li>`);
    const remote = hook.el.querySelector("[data-node-key=remote]");
    remote.querySelector("[data-part=expand]").click();
    expect(remote.querySelector(".ar-tree-select-node").hasAttribute("data-loading")).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("load", { key: "remote" });

    document.getElementById("remote-group").insertAdjacentHTML("beforeend", '<li data-node-key="remote-child"><div class="ar-tree-select-node"><div data-part="item" data-value="remote-child" data-label="子节点"></div></div></li>');
    hook.el.dataset.loadingKeys = "";
    hook.updated();
    expect(remote.querySelector(".ar-tree-select-node").hasAttribute("data-loading")).toBe(false);

    item("downloads").innerHTML = '<span data-node-content><strong>自定义下载</strong></span>';
    item("downloads").click();
    expect(hook.el.querySelector("[data-part=label] strong").textContent).toBe("自定义下载");
  });

  it("preserves local changes on unchanged echoes and applies explicit updates", () => {
    mount("");
    item("downloads").click();
    hook.updated();
    expect(submitted()).toBe("downloads");
    hook.el.dataset.value = "guides";
    hook.el.dataset.expandedKeys = "documents";
    hook.updated();
    expect(submitted()).toBe("guides");
    expect(group().hidden).toBe(false);
  });
});
