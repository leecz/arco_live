// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import MentionsHook from "../../js/Mentions.js";

let hook;

function mount({
  value = "",
  prefix = "@",
  split = " ",
  filterOption = true,
  strict = false,
  defaultActiveFirstOption = true,
  disabled = false,
  readonly = false,
  allowClear = true,
} = {}) {
  const options = [
    { value: "alice", label: "Alice" },
    { value: "alex", label: "Alex" },
    { value: "bob", label: "Bob" },
    { value: "carol", label: "Carol", disabled: true },
  ];
  document.body.innerHTML = `<form><div id="comment" data-value="${value}" data-prefixes="${prefix}" data-split="${split}" data-filter-option="${filterOption}" data-strict="${strict}" data-default-active-first-option="${defaultActiveFirstOption}" data-disabled="${disabled}" data-readonly="${readonly}" data-on-search="searched" data-on-select="selected" data-on-change="changed" data-on-open-change="visibility" data-on-clear="cleared">
    <textarea id="comment-input" name="comment" data-part="textarea" role="combobox" ${disabled ? "disabled" : ""} ${readonly ? "readonly" : ""}>${value}</textarea>
    <button type="button" data-part="clear" ${value && allowClear ? "" : "hidden"}>Clear</button>
    <span data-part="current-count">0</span>
    <div data-part="positioner" hidden><ul data-part="listbox" hidden>
      <li data-part="empty" hidden>No matches</li>
      ${options.map((option, index) => `<li id="comment-option-${index}" data-part="option" data-value="${option.value}" data-label="${option.label}" ${option.disabled ? 'data-disabled="true"' : ""}>${option.label}</li>`).join("")}
    </ul></div>
  </div></form>`;
  const el = document.getElementById("comment");
  if (!allowClear) el.querySelector("[data-part=clear]").remove();
  hook = { ...MentionsHook, el, pushEvent: vi.fn() };
  hook.mounted();
}

const input = () => hook.el.querySelector("[data-part=textarea]");
const options = () => Array.from(hook.el.querySelectorAll("[data-part=option]"));
const visibleValues = () => options().filter((option) => !option.hidden).map((option) => option.dataset.value);
const active = () => hook.el.querySelector("[data-highlighted]");
const key = (value) => {
  const event = new KeyboardEvent("keydown", { key: value, bubbles: true, cancelable: true });
  input().dispatchEvent(event);
  return event;
};
const type = (value, caret = value.length) => {
  input().value = value;
  input().setSelectionRange(caret, caret);
  input().dispatchEvent(new Event("input", { bubbles: true }));
};
const setCaret = (caret) => {
  input().setSelectionRange(caret, caret);
  input().dispatchEvent(new Event("click", { bubbles: true }));
};

afterEach(() => {
  if (hook?.mentions) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveMentions", () => {
  it("opens at the caret, filters case-insensitively, and emits search and change events", () => {
    mount();
    type("Hello");
    expect(hook.mentions.open).toBe(false);
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "Hello", reason: "input" });

    type("Hello @AL");
    expect(visibleValues()).toEqual(["alice", "alex"]);
    expect(hook.mentions.open).toBe(true);
    expect(input().getAttribute("aria-expanded")).toBe("true");
    expect(active().dataset.value).toBe("alice");
    expect(input().getAttribute("aria-activedescendant")).toBe(active().id);
    expect(hook.pushEvent).toHaveBeenCalledWith("searched", { value: "AL", prefix: "@" });
  });

  it("supports multiple prefixes and replaces only the active mention", () => {
    mount({ prefix: "@\u001f#" });
    type("Hello #bo");
    expect(visibleValues()).toEqual(["bob"]);
    options()[2].click();

    expect(input().value).toBe("Hello #bob");
    expect(hook.mentions.open).toBe(false);
    expect(document.activeElement).toBe(input());
    expect(hook.pushEvent).toHaveBeenCalledWith("selected", { value: "bob", label: "Bob", prefix: "#" });
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "Hello #bob", reason: "select" });
    expect(new FormData(document.querySelector("form")).get("comment")).toBe("Hello #bob");
  });

  it("preserves surrounding text, separators, and the caret after selection", () => {
    mount();
    type("Hello @al world", 9);
    options()[1].click();

    expect(input().value).toBe("Hello @alex world");
    expect(input().selectionStart).toBe("Hello @alex ".length);
    expect(input().selectionEnd).toBe(input().selectionStart);
  });

  it("uses keyboard navigation without moving focus into the listbox", () => {
    mount();
    type("@");
    input().focus();
    key("ArrowDown");
    key("ArrowDown");
    expect(active().dataset.value).toBe("bob");
    key("ArrowDown");
    expect(active().dataset.value).toBe("alice");
    key("ArrowUp");
    expect(active().dataset.value).toBe("bob");
    const enter = key("Enter");

    expect(enter.defaultPrevented).toBe(true);
    expect(input().value).toBe("@bob");
    expect(document.activeElement).toBe(input());
    expect(hook.mentions.open).toBe(false);
  });

  it("allows a normal newline when no option is active", () => {
    mount({ defaultActiveFirstOption: false });
    type("@");
    expect(active()).toBeNull();
    const enter = key("Enter");
    expect(enter.defaultPrevented).toBe(false);

    key("ArrowDown");
    expect(active().dataset.value).toBe("alice");
    key("Enter");
    expect(input().value).toBe("@alice");
  });

  it("shows an empty result, supports strict and disabled filtering, and closes after a separator", () => {
    mount({ strict: true });
    type("@AL");
    expect(visibleValues()).toEqual([]);
    expect(hook.el.querySelector("[data-part=empty]").hidden).toBe(false);

    type("@al");
    expect(visibleValues()).toEqual(["alice", "alex"]);
    hook.el.dataset.filterOption = "false";
    type("@missing");
    expect(visibleValues()).toEqual(["alice", "alex", "bob", "carol"]);

    type("@alice ");
    expect(hook.mentions.open).toBe(false);
    type("hello\n@bob");
    expect(hook.mentions.open).toBe(true);
    type("hello\n@bob\n");
    expect(hook.mentions.open).toBe(false);
  });

  it("re-evaluates the active trigger when the caret moves", () => {
    mount();
    type("Hello @al there");
    expect(hook.mentions.open).toBe(false);
    setCaret(9);
    expect(hook.mentions.open).toBe(true);
    expect(visibleValues()).toEqual(["alice", "alex"]);
    key("Escape");
    expect(hook.mentions.open).toBe(false);
    expect(document.activeElement).not.toBe(options()[0]);
  });

  it("clears through the native control, updates word count, and honors explicit server values", () => {
    mount({ value: "@alice" });
    const clear = hook.el.querySelector("[data-part=clear]");
    clear.click();

    expect(input().value).toBe("");
    expect(clear.hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "", reason: "clear" });
    expect(hook.pushEvent).toHaveBeenCalledWith("cleared", {});
    hook.updated();
    expect(input().value).toBe("");

    hook.el.dataset.value = "Hi 👋 @bob";
    hook.updated();
    expect(input().value).toBe("Hi 👋 @bob");
    expect(hook.el.querySelector("[data-part=current-count]").textContent).toBe("9");
  });

  it("does not open or clear while disabled or readonly", () => {
    mount({ value: "@alice", disabled: true });
    type("@al");
    expect(hook.mentions.open).toBe(false);
    hook.el.querySelector("[data-part=clear]").click();
    expect(input().value).toBe("@al");

    hook.destroyed();
    mount({ value: "@alice", readonly: true });
    type("@al");
    expect(hook.mentions.open).toBe(false);
    expect(hook.el.querySelector("[data-part=clear]").hidden).toBe(true);
  });

  it("waits for IME composition before searching or selecting", () => {
    mount();
    input().dispatchEvent(new CompositionEvent("compositionstart", { bubbles: true }));
    type("@al");
    expect(hook.mentions.open).toBe(false);
    const enter = key("Enter");
    expect(enter.defaultPrevented).toBe(false);

    input().dispatchEvent(new CompositionEvent("compositionend", { bubbles: true }));
    expect(hook.mentions.open).toBe(true);
    expect(visibleValues()).toEqual(["alice", "alex"]);
  });

  it("cleans up global listeners on destroy", () => {
    mount();
    type("@");
    hook.destroyed();
    document.body.click();
    expect(hook.pushEvent).not.toHaveBeenCalledWith("visibility", { open: false, reason: "outside" });
  });
});
