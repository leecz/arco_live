// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import VerificationCodeHook from "../../js/VerificationCode.js";

let hook;

function mount({
  value = "",
  length = 6,
  format = "numeric",
  masked = false,
  disabled = false,
  readonly = false,
} = {}) {
  document.body.innerHTML = `<form><div id="code" data-value="${value}" data-length="${length}" data-format="${format}" data-masked="${masked}" data-disabled="${disabled}" data-readonly="${readonly}" data-on-change="changed" data-on-finish="finished">
    <input id="code-input" name="code" type="text" value="${value}" maxlength="${length}" data-part="input" ${disabled ? "disabled" : ""} ${readonly ? "readonly" : ""}>
    <div aria-hidden="true">${Array.from({ length }, (_, index) => `<span data-part="cell" data-index="${index}"></span>`).join("")}</div>
  </div></form>`;
  hook = { ...VerificationCodeHook, el: document.getElementById("code"), pushEvent: vi.fn() };
  hook.mounted();
}

const input = () => hook.el.querySelector("[data-part=input]");
const cells = () => Array.from(hook.el.querySelectorAll("[data-part=cell]"));
const characters = () => cells().map((cell) => cell.textContent);
const type = (value, caret = value.length) => {
  input().value = value;
  input().setSelectionRange(caret, caret);
  input().dispatchEvent(new Event("input", { bubbles: true }));
};
const insert = (text) => {
  input().dispatchEvent(new InputEvent("beforeinput", {
    inputType: "insertText",
    data: text,
    bubbles: true,
    cancelable: true,
  }));
  const start = input().selectionStart;
  const end = input().selectionEnd;
  input().value = `${input().value.slice(0, start)}${text}${input().value.slice(end)}`;
  input().setSelectionRange(start + text.length, start + text.length);
  input().dispatchEvent(new Event("input", { bubbles: true }));
};
const paste = (text) => {
  const event = new Event("paste", { bubbles: true, cancelable: true });
  event.clipboardData = { getData: () => text };
  input().dispatchEvent(event);
};

afterEach(() => {
  if (hook?.verificationCode) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveVerificationCode", () => {
  it("uses one form input, preserves leading zeroes, and renders decorative cells", () => {
    mount({ value: "012" });
    expect(document.querySelectorAll("input")).toHaveLength(1);
    expect(characters()).toEqual(["0", "1", "2", "", "", ""]);
    expect(new FormData(document.querySelector("form")).get("code")).toBe("012");

    input().focus();
    expect(cells()[3].hasAttribute("data-active")).toBe(true);
    expect(document.activeElement).toBe(input());
  });

  it("accepts sequential input and emits finish once the code becomes complete", () => {
    mount();
    input().focus();
    for (const character of "012345") insert(character);

    expect(input().value).toBe("012345");
    expect(characters()).toEqual(Array.from("012345"));
    expect(hook.pushEvent.mock.calls.filter(([event]) => event === "changed")).toHaveLength(6);
    expect(hook.pushEvent.mock.calls.filter(([event]) => event === "finished")).toHaveLength(1);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("finished", { value: "012345" });
    expect(document.activeElement).toBe(input());
  });

  it("replaces the active character instead of shifting a complete code", () => {
    mount({ value: "123456" });
    input().focus();
    input().setSelectionRange(2, 2);
    insert("9");

    expect(input().value).toBe("129456");
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "129456", reason: "input" });
    expect(hook.pushEvent).toHaveBeenCalledWith("finished", { value: "129456" });
  });

  it("sanitizes a complete pasted code and emits native and LiveView events", () => {
    mount();
    input().focus();
    paste(" 01-23ab45 ");

    expect(input().value).toBe("012345");
    expect(new FormData(document.querySelector("form")).get("code")).toBe("012345");
    expect(hook.pushEvent).toHaveBeenCalledWith("changed", { value: "012345", reason: "paste" });
    expect(hook.pushEvent).toHaveBeenCalledWith("finished", { value: "012345" });
    expect(input().selectionStart).toBe(6);
  });

  it("pastes over the current selection", () => {
    mount({ value: "129999" });
    input().focus();
    input().setSelectionRange(1, 3);
    paste("23");

    expect(input().value).toBe("123999");
    expect(input().selectionStart).toBe(3);
  });

  it("supports alphanumeric and Unicode text formats", () => {
    mount({ format: "alphanumeric" });
    paste(" a b-1C2! ");
    expect(input().value).toBe("ab1C2");

    hook.destroyed();
    mount({ format: "text", length: 4 });
    paste(" A B 好 C ");
    expect(input().value).toBe("AB好C");
  });

  it("shows the native selection and maps pointer clicks to cells", () => {
    mount({ value: "12" });
    input().focus();
    input().setSelectionRange(0, 2);
    input().dispatchEvent(new Event("select"));
    expect(cells()[0].hasAttribute("data-selected")).toBe(true);
    expect(cells()[1].hasAttribute("data-selected")).toBe(true);

    cells().forEach((cell, index) => {
      cell.getBoundingClientRect = () => ({ left: index * 40, width: 32 });
    });
    input().dispatchEvent(new MouseEvent("click", { clientX: 180, bubbles: true }));
    expect(input().selectionStart).toBe(2);
    expect(cells()[2].hasAttribute("data-active")).toBe(true);

    input().dispatchEvent(new MouseEvent("click", { clientX: 5, bubbles: true }));
    expect(input().selectionStart).toBe(0);
    expect(cells()[0].hasAttribute("data-active")).toBe(true);
  });

  it("masks only the visual cells while keeping the native value intact", () => {
    mount({ value: "123", masked: true });
    expect(characters()).toEqual(["•", "•", "•", "", "", ""]);
    expect(input().value).toBe("123");
  });

  it("preserves unacknowledged edits and accepts explicit server updates", () => {
    mount({ value: "123" });
    type("1234");
    hook.updated();
    expect(input().value).toBe("1234");

    hook.el.dataset.value = "000001";
    hook.updated();
    expect(input().value).toBe("000001");
    expect(characters()).toEqual(Array.from("000001"));
  });

  it("does not paste while disabled or readonly", () => {
    mount({ value: "123", disabled: true });
    paste("456");
    expect(input().value).toBe("123");

    hook.destroyed();
    mount({ value: "123", readonly: true });
    paste("456");
    expect(input().value).toBe("123");
  });

  it("removes listeners on destroy", () => {
    mount({ value: "123" });
    hook.destroyed();
    type("123456");
    expect(hook.pushEvent).not.toHaveBeenCalled();
    expect(characters()).toEqual(["1", "2", "3", "", "", ""]);
  });
});
