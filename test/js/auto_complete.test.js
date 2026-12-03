// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import AutoCompleteHook from "../../js/AutoComplete.js";
import InputHook from "../../js/Input.js";

let hook;
let inputHook;

function mount({
  value = "",
  strict = false,
  filterOption = true,
  defaultActiveFirstOption = true,
  closeOnSelect = true,
  openOnFocus = true,
  defaultOpen = false,
  disabled = false,
  readonly = false,
} = {}) {
  const options = [
    { value: "Elixir", label: "Elixir language" },
    { value: "Erlang", label: "Erlang language" },
    { value: "Java", label: "Java language", disabled: true },
    { value: "JavaScript", label: "JavaScript language" },
  ];
  document.body.innerHTML = `<div id="language" data-value="${value}" data-filter-option="${filterOption}" data-strict="${strict}" data-default-active-first-option="${defaultActiveFirstOption}" data-open-on-focus="${openOnFocus}" data-close-on-select="${closeOnSelect}" data-default-open="${defaultOpen}" data-disabled="${disabled}" data-readonly="${readonly}" data-on-search="searched" data-on-select="selected" data-on-change="changed" data-on-open-change="visibility" data-on-clear="cleared">
    <div id="language-input-root" data-clear-local="true">
      <input id="language-input" data-input-control role="combobox" value="${value}" ${disabled ? "disabled" : ""} ${readonly ? "readonly" : ""}>
      <button type="button" data-input-clear ${value ? "" : "hidden"}>Clear</button>
    </div>
    <div data-part="positioner" hidden><ul data-part="listbox" hidden>
      <li data-part="empty" hidden>No matches</li>
      ${options.map((option, index) => `<li id="language-option-${index}" data-part="option" data-value="${option.value}" data-label="${option.label}" ${option.disabled ? 'data-disabled="true"' : ""}>${option.label}</li>`).join("")}
    </ul></div>
  </div>`;
  const el = document.getElementById("language");
  inputHook = { ...InputHook, el: document.getElementById("language-input-root") };
  inputHook.mounted();
  hook = { ...AutoCompleteHook, el, pushEvent: vi.fn() };
  hook.mounted();
}

const input = () => hook.el.querySelector("[data-input-control]");
const options = () => Array.from(hook.el.querySelectorAll("[data-part=option]"));
const visibleValues = () => options().filter((option) => !option.hidden).map((option) => option.dataset.value);
const active = () => hook.el.querySelector("[data-highlighted]");
const key = (value) => input().dispatchEvent(new KeyboardEvent("keydown", { key: value, bubbles: true, cancelable: true }));
const type = (value) => {
  input().value = value;
  input().dispatchEvent(new Event("input", { bubbles: true }));
};

afterEach(() => {
  if (hook?.autoComplete) hook.destroyed();
  if (inputHook?.component) inputHook.destroyed();
  hook = undefined;
  inputHook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveAutoComplete", () => {
  it("filters case-insensitively, opens, and emits search and change events", () => {
    mount();
    type("e");

    expect(visibleValues()).toEqual(["Elixir", "Erlang"]);
    expect(hook.autoComplete.open).toBe(true);
    expect(input().getAttribute("aria-expanded")).toBe("true");
    expect(input().getAttribute("aria-activedescendant")).toBe(active().id);
    expect(active().dataset.value).toBe("Elixir");
    expect(hook.pushEvent).toHaveBeenCalledWith("searched", { value: "e" });
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "e", reason: "input" });
  });

  it("supports strict matching, disabled filtering, and an empty result", () => {
    mount({ strict: true });
    type("e");
    expect(visibleValues()).toEqual([]);
    expect(hook.el.querySelector("[data-part=empty]").hidden).toBe(false);
    expect(active()).toBeNull();

    type("E");
    expect(visibleValues()).toEqual(["Elixir", "Erlang"]);

    hook.el.dataset.filterOption = "false";
    type("missing");
    expect(visibleValues()).toEqual(["Elixir", "Erlang", "Java", "JavaScript"]);
  });

  it("keeps focus on the input and selects with keyboard navigation", () => {
    mount({ defaultOpen: true });
    input().focus();
    key("ArrowDown");
    key("ArrowDown");
    expect(active().dataset.value).toBe("JavaScript");
    key("Enter");

    expect(input().value).toBe("JavaScript");
    expect(document.activeElement).toBe(input());
    expect(hook.autoComplete.open).toBe(false);
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "JavaScript", reason: "select" });
    expect(hook.pushEvent).toHaveBeenCalledWith("selected", { value: "JavaScript", label: "JavaScript language" });
  });

  it("can disable initial highlighting and supports Home and End", () => {
    mount({ defaultOpen: true, defaultActiveFirstOption: false });
    expect(active()).toBeNull();
    key("Enter");
    expect(input().value).toBe("");

    key("ArrowUp");
    expect(active().dataset.value).toBe("JavaScript");
    key("Home");
    expect(active().dataset.value).toBe("Elixir");
    key("End");
    expect(active().dataset.value).toBe("JavaScript");
  });

  it("selects by pointer, closes on Escape and outside click, and keeps selection open when configured", () => {
    mount({ closeOnSelect: false });
    input().focus();
    options()[1].click();
    expect(input().value).toBe("Erlang");
    expect(hook.autoComplete.open).toBe(true);
    key("Escape");
    expect(hook.autoComplete.open).toBe(false);

    key("ArrowDown");
    expect(hook.autoComplete.open).toBe(true);
    document.body.click();
    expect(hook.autoComplete.open).toBe(false);
    expect(hook.pushEvent).toHaveBeenCalledWith("visibility", { open: false, reason: "outside" });
  });

  it("uses the Input clear action and preserves unacknowledged client text", () => {
    mount({ value: "Elixir" });
    const clear = hook.el.querySelector("[data-input-clear]");
    clear.click();

    expect(input().value).toBe("");
    expect(clear.hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("searched", { value: "" });
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "", reason: "clear" });
    expect(hook.pushEvent).toHaveBeenCalledWith("cleared", {});
    hook.updated();
    expect(input().value).toBe("");

    hook.el.dataset.value = "Erlang";
    hook.updated();
    expect(input().value).toBe("Erlang");
  });

  it("honors controlled open updates and disables interaction for readonly inputs", () => {
    mount({ readonly: true });
    input().dispatchEvent(new Event("focus"));
    expect(hook.autoComplete.open).toBe(false);

    hook.el.dataset.readonly = "false";
    input().readOnly = false;
    hook.el.dataset.open = "true";
    hook.updated();
    expect(hook.autoComplete.open).toBe(true);
    hook.el.dataset.open = "false";
    hook.updated();
    expect(hook.autoComplete.open).toBe(false);
  });

  it("cleans up document listeners on destroy", () => {
    mount({ defaultOpen: true });
    hook.destroyed();
    document.body.click();
    expect(hook.pushEvent).not.toHaveBeenCalledWith("visibility", { open: false, reason: "outside" });
  });
});
