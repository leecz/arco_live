// @vitest-environment happy-dom
import { afterEach, describe, expect, it } from "vitest";
import CheckboxHook from "../../js/Checkbox.js";

let hook;

function createCheckbox({ indeterminate = false } = {}) {
  document.body.innerHTML = `
    <div ${indeterminate ? "data-indeterminate" : ""}>
      <input type="checkbox" data-checkbox-control>
    </div>`;

  const el = document.querySelector("div");
  hook = { ...CheckboxHook, el };
  hook.mounted();

  return { el, input: el.querySelector("input") };
}

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveCheckbox", () => {
  it("sets the DOM-only indeterminate property and mixed ARIA state on mount", () => {
    const { input } = createCheckbox({ indeterminate: true });

    expect(input.indeterminate).toBe(true);
    expect(input.getAttribute("aria-checked")).toBe("mixed");
  });

  it("clears indeterminate after native interaction without reapplying unchanged patches", () => {
    const { input } = createCheckbox({ indeterminate: true });

    input.click();
    input.dispatchEvent(new Event("change", { bubbles: true }));

    expect(input.indeterminate).toBe(false);
    expect(input.hasAttribute("aria-checked")).toBe(false);

    hook.updated();
    expect(input.indeterminate).toBe(false);
  });

  it("follows explicit LiveView indeterminate changes", () => {
    const { el, input } = createCheckbox();
    expect(input.indeterminate).toBe(false);

    el.setAttribute("data-indeterminate", "");
    hook.updated();

    expect(input.indeterminate).toBe(true);
    expect(input.getAttribute("aria-checked")).toBe("mixed");

    el.removeAttribute("data-indeterminate");
    hook.updated();

    expect(input.indeterminate).toBe(false);
    expect(input.hasAttribute("aria-checked")).toBe(false);
  });
});
