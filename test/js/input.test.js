// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import InputHook from "../../js/Input.js";

let hook;

function createInput({ value = "Arco", localClear = true, password = false } = {}) {
  const type = password ? "password" : "text";
  document.body.innerHTML = `
    <div
      ${localClear ? "data-clear-local" : ""}
      data-visibility="false"
      data-show-label="Show password"
      data-hide-label="Hide password"
    >
      <input data-input-control type="${type}" value="${value}">
      <button data-input-clear type="button">Clear</button>
      ${
        password
          ? '<button data-input-password-toggle type="button" aria-pressed="false">Toggle</button>'
          : ""
      }
      <span data-input-current-count></span>
    </div>`;

  const el = document.querySelector("div");
  hook = { ...InputHook, el };
  hook.mounted();

  return {
    el,
    input: el.querySelector("input"),
    clear: el.querySelector("[data-input-clear]"),
    toggle: el.querySelector("[data-input-password-toggle]"),
    count: el.querySelector("[data-input-current-count]"),
  };
}

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveInput", () => {
  it("clears locally, dispatches form events, and restores focus", () => {
    const { input, clear } = createInput();
    const inputListener = vi.fn();
    const changeListener = vi.fn();
    input.addEventListener("input", inputListener);
    input.addEventListener("change", changeListener);

    clear.click();

    expect(input.value).toBe("");
    expect(inputListener).toHaveBeenCalledOnce();
    expect(changeListener).toHaveBeenCalledOnce();
    expect(document.activeElement).toBe(input);
    expect(clear.hidden).toBe(true);
  });

  it("leaves server-controlled clearing to LiveView", () => {
    const { input, clear } = createInput({ localClear: false });
    clear.click();
    expect(input.value).toBe("Arco");
    expect(clear.hidden).toBe(false);
  });

  it("updates Unicode character counts and clear visibility on input", () => {
    const { input, clear, count } = createInput();
    expect(count.textContent).toBe("4");

    input.value = "A😀中";
    input.dispatchEvent(new Event("input", { bubbles: true }));

    expect(count.textContent).toBe("3");
    expect(clear.hidden).toBe(false);

    input.value = "";
    input.dispatchEvent(new Event("input", { bubbles: true }));
    expect(clear.hidden).toBe(true);
  });

  it("toggles password accessibly and preserves local state across unchanged patches", () => {
    const { el, input, toggle } = createInput({ password: true });

    toggle.click();
    expect(input.type).toBe("text");
    expect(toggle.getAttribute("aria-pressed")).toBe("true");
    expect(toggle.getAttribute("aria-label")).toBe("Hide password");
    expect(el.dataset.passwordVisible).toBe("true");

    hook.updated();
    expect(input.type).toBe("text");

    el.dataset.visibility = "false";
    hook.updated();
    expect(input.type).toBe("text");

    el.dataset.visibility = "true";
    hook.updated();
    expect(input.type).toBe("text");

    el.dataset.visibility = "false";
    hook.updated();
    expect(input.type).toBe("password");
  });

  it("removes listeners on destroy", () => {
    const { input, clear } = createInput();
    hook.destroyed();
    hook = undefined;

    clear.click();
    expect(input.value).toBe("Arco");
  });
});
