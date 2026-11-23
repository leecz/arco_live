// @vitest-environment happy-dom
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import SwitchHook from "../../js/Switch.js";

let hook;

beforeEach(() => {
  HTMLInputElement.prototype.switch = true;
});

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveSwitch", () => {
  it("sets switch semantics and conditionally loads the fallback", async () => {
    document.body.innerHTML = `<label><input type="checkbox"></label>`;
    const el = document.querySelector("label");
    hook = { ...SwitchHook, el };
    hook.mounted();

    expect(el.querySelector("input").getAttribute("role")).toBe("switch");
    await hook.component.ready;
  });

  it("cleans up without changing native checkbox behavior", () => {
    document.body.innerHTML = `<label><input type="checkbox"></label>`;
    const el = document.querySelector("label");
    const input = el.querySelector("input");
    hook = { ...SwitchHook, el };
    hook.mounted();

    input.click();
    expect(input.checked).toBe(true);

    hook.destroyed();
    hook = undefined;
    input.click();
    expect(input.checked).toBe(false);
  });
});
