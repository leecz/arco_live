// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import InputTagHook from "../../js/InputTag.js";

let hook;

function mount({ value = "alpha\u001fbeta", unique = false, maxTags = "", maxTagCount = "", disabled = false, readonly = false, addOnBlur = true } = {}) {
  document.body.innerHTML = `<div id="tags" data-value="${value}" data-name="tags[]" data-unique="${unique}" data-max-tags="${maxTags}" data-max-tag-count="${maxTagCount}" data-disabled="${disabled}" data-readonly="${readonly}" data-required="false" data-add-on-blur="${addOnBlur}" data-split="true" data-token-separators="," data-expand-label="Show all" data-collapse-label="Show less" data-on-change="changed" data-on-add="added" data-on-remove="removed" data-on-clear="cleared" data-on-input-change="typing">
    <div data-part="tags">
      ${value ? value.split("\u001f").map((tag, index) => `<div class="ar-tag" data-index="${index}"><span class="ar-tag-content">${tag}</span><button data-part="close">×</button></div>`).join("") : ""}
      ${maxTagCount ? '<button data-part="expander">+1</button>' : ""}
      <input data-part="input" type="text">
    </div>
    <div data-part="control"></div><button data-part="clear">Clear</button>
    ${value ? value.split("\u001f").map((tag) => `<input type="hidden" data-part="hidden-input" name="tags[]" value="${tag}">`).join("") : ""}
  </div>`;
  hook = { ...InputTagHook, el: document.getElementById("tags"), pushEvent: vi.fn() };
  hook.mounted();
}

const input = () => hook.el.querySelector("[data-part=input]");
const values = () => Array.from(hook.el.querySelectorAll("[data-part=hidden-input]"), (input) => input.value);
const close = (index = 0) => hook.el.querySelectorAll(".ar-tag [data-part=close]")[index];
const expander = () => hook.el.querySelector("[data-part=expander]");

afterEach(() => {
  if (hook?.inputTag) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveInputTag", () => {
  it("adds tags with Enter and syncs hidden values and events", () => {
    mount();
    input().value = "gamma";
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true, cancelable: true }));
    expect(values()).toEqual(["alpha", "beta", "gamma"]);
    expect(hook.el.querySelectorAll(".ar-tag").length).toBe(3);
    expect(input().value).toBe("");
    expect(hook.pushEvent).toHaveBeenCalledWith("added", { value: "gamma" });
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: ["alpha", "beta", "gamma"], reason: "add" });
  });

  it("supports duplicate prevention and max tags", () => {
    mount({ unique: true, maxTags: 2 });
    input().value = "alpha";
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    input().value = "gamma";
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    expect(values()).toEqual(["alpha", "beta"]);
  });

  it("removes by close button and Backspace", () => {
    mount();
    close(1).click();
    expect(values()).toEqual(["alpha"]);
    expect(hook.pushEvent).toHaveBeenCalledWith("removed", { value: "beta", index: 1 });
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "Backspace", bubbles: true }));
    expect(values()).toEqual([]);
  });

  it("clears all tags and pending text", () => {
    mount();
    input().value = "pending";
    hook.el.querySelector("[data-part=clear]").click();
    expect(values()).toEqual([]);
    expect(hook.el.querySelectorAll(".ar-tag").length).toBe(0);
    expect(input().value).toBe("");
    expect(hook.pushEvent).toHaveBeenCalledWith("cleared", {});
  });

  it("splits pasted values", () => {
    mount({ value: "" });
    const event = new Event("paste", { bubbles: true, cancelable: true });
    event.clipboardData = { getData: () => "one,two, three" };
    input().dispatchEvent(event);
    expect(values()).toEqual(["one", "two", "three"]);
  });

  it("adds pending text on blur and emits input changes", () => {
    mount();
    input().value = "pending";
    input().dispatchEvent(new Event("input", { bubbles: true }));
    expect(hook.pushEvent).toHaveBeenCalledWith("typing", { value: "pending" });
    input().dispatchEvent(new FocusEvent("focusout", { bubbles: true, relatedTarget: document.body }));
    expect(values()).toEqual(["alpha", "beta", "pending"]);
  });

  it("expands and collapses tags", () => {
    mount({ value: "one\u001ftwo\u001fthree", maxTagCount: 2 });
    expect(expander().textContent).toBe("+1");
    expect(hook.el.querySelectorAll(".ar-tag")[2].dataset.collapsed).toBe("true");
    expander().click();
    expect(hook.el.querySelectorAll(".ar-tag")[2].dataset.collapsed).toBe("false");
    expect(expander().textContent).toBe("Show less");
    expander().click();
    expect(expander().textContent).toBe("+1");
  });

  it("accepts explicit server updates", () => {
    mount();
    hook.el.dataset.value = "gamma\u001fdelta";
    hook.updated();
    expect(values()).toEqual(["gamma", "delta"]);
    expect(hook.el.querySelectorAll(".ar-tag").length).toBe(2);
  });

  it("does not modify values while disabled or readonly and cleans up listeners", () => {
    mount({ disabled: true });
    input().value = "gamma";
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    expect(values()).toEqual(["alpha", "beta"]);
    hook.destroyed();
    input().value = "gamma";
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    expect(values()).toEqual(["alpha", "beta"]);
  });
});
