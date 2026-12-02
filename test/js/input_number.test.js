// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import InputNumberHook from "../../js/InputNumber.js";

let hook;

function mount({ value = "1.0", min = "0", max = "3", step = "0.2", precision = "1", disabled = false, readonly = false, strict = false } = {}) {
  document.body.innerHTML = `<div id="root" data-value="${value}" data-display-value="${value}"
    data-min="${min}" data-max="${max}" data-step="${step}" data-precision="${precision}"
    data-disabled="${disabled}" data-readonly="${readonly}" data-strict-mode="${strict}"
    data-on-change="changed" data-on-input="inputting">
    <input id="amount" name="amount" type="number" value="${value}" ${disabled ? "disabled" : ""} ${readonly ? "readonly" : ""}>
    <button type="button" data-part="increase">+</button>
    <button type="button" data-part="decrease">−</button>
  </div>`;
  hook = { ...InputNumberHook, el: document.getElementById("root"), pushEvent: vi.fn() };
  hook.mounted();
}

const input = () => hook.el.querySelector("input");
const increase = () => hook.el.querySelector("[data-part=increase]");
const decrease = () => hook.el.querySelector("[data-part=decrease]");
const change = (value) => {
  input().value = value;
  input().dispatchEvent(new Event("change", { bubbles: true }));
};

afterEach(() => {
  if (hook?.inputNumber) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveInputNumber", () => {
  it("increments and decrements with decimal-safe precision and events", () => {
    mount();
    increase().click();
    expect(input().value).toBe("1.2");
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", {
      id: "amount", name: "amount", value: 1.2, reason: "increase",
    });
    expect(document.activeElement).toBe(input());
    decrease().click();
    expect(input().value).toBe("1.0");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", {
      id: "amount", name: "amount", value: 1, reason: "decrease",
    });
  });

  it("clamps manual input and disables the boundary control", () => {
    mount();
    change("5");
    expect(input().value).toBe("3.0");
    expect(increase().disabled).toBe(true);
    expect(decrease().disabled).toBe(false);
    change("-2");
    expect(input().value).toBe("0.0");
    expect(decrease().disabled).toBe(true);
  });

  it("supports ArrowUp and ArrowDown", () => {
    mount();
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowUp", bubbles: true }));
    expect(input().value).toBe("1.2");
    input().dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(input().value).toBe("1.0");
  });

  it("uses zero or the minimum when stepping from empty", () => {
    mount({ value: "", min: "", max: "" });
    increase().click();
    expect(input().value).toBe("0.0");

    mount({ value: "", min: "5", max: "10" });
    increase().click();
    expect(input().value).toBe("5.0");
  });

  it("emits valid manual input and supports strict string payloads", () => {
    mount({ strict: true });
    input().value = "1.6";
    input().dispatchEvent(new Event("input", { bubbles: true }));
    expect(hook.pushEvent).toHaveBeenCalledWith("inputting", {
      id: "amount", name: "amount", value: "1.6", reason: "manual",
    });
    change("1.6");
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", {
      id: "amount", name: "amount", value: "1.6", reason: "manual",
    });
  });

  it("does not step while disabled or readonly", () => {
    mount({ disabled: true });
    expect(increase().disabled).toBe(true);
    expect(decrease().disabled).toBe(true);

    mount({ readonly: true });
    increase().click();
    expect(input().value).toBe("1.0");
  });

  it("accepts explicit server updates without overwriting unchanged local edits", () => {
    mount();
    input().value = "2.2";
    hook.updated();
    expect(input().value).toBe("2.2");

    hook.el.dataset.value = "2.5";
    hook.el.dataset.displayValue = "2.5";
    hook.updated();
    expect(input().value).toBe("2.5");
  });

  it("removes listeners on destroy", () => {
    mount();
    hook.destroyed();
    increase().click();
    expect(input().value).toBe("1.0");
  });
});
