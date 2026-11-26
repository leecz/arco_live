// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import Select from "../../js/Select.js";

let hook;

function mount(value = "json", disabled = false, mode = "single") {
  const multiple = mode === "multiple";
  const emptyOption = multiple ? "" : '<option value=""></option>';
  document.body.innerHTML = `<form><div id="language" data-name="language" data-value="${value}" data-disabled="${disabled}" data-mode="${mode}">
    <select data-part="hidden-select" name="${multiple ? "language[]" : "language"}" ${multiple ? "multiple" : ""}>${emptyOption}<option value="json">JSON</option><option value="javascript">JavaScript</option></select>
    <button data-part="trigger"><span data-part="label-wrapper" data-placeholder="Language"><span data-part="label">Language</span></span><span data-part="tags"></span></button>
    <button data-part="clear" type="button">Clear</button>
    <div data-part="positioner"><div data-part="content">
      <div data-part="item" data-value="json" data-label="JSON">JSON</div>
      <div data-part="item" data-value="javascript" data-label="JavaScript">JavaScript</div>
    </div></div>
  </div></form>`;
  const el = document.getElementById("language");
  hook = { ...Select, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const submitted = () => new FormData(document.querySelector("form")).get("language");

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveSelect", () => {
  it("submits the initial selection and renders its label", async () => {
    mount();
    await vi.waitFor(() => expect(submitted()).toBe("json"));
    expect(hook.select.api.value).toEqual(["json"]);
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("JSON");
  });

  it("preserves client changes through unchanged echoes and honors an explicit reset", async () => {
    mount();
    hook.select.api.setValue(["javascript"]);
    await vi.waitFor(() => expect(submitted()).toBe("javascript"));

    hook.updated();
    expect(hook.select.api.value).toEqual(["javascript"]);

    hook.el.dataset.value = "javascript";
    hook.updated();
    hook.el.dataset.value = "json";
    hook.updated();

    await vi.waitFor(() => expect(submitted()).toBe("json"));
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("JSON");
  });

  it("clears the selection and restores placeholder and focus", async () => {
    mount();
    const clear = hook.el.querySelector("[data-part=clear]");
    const trigger = hook.el.querySelector("[data-part=trigger]");

    clear.click();

    await vi.waitFor(() => expect(submitted()).toBe(""));
    expect(hook.select.api.value).toEqual([]);
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("Language");
    expect(clear.hidden).toBe(true);
    expect(document.activeElement).toBe(trigger);
  });

  it("uses the Chinese fallback placeholder in RTL", async () => {
    mount();
    hook.el.setAttribute("dir", "rtl");
    hook.el.querySelector("[data-part=label-wrapper]").removeAttribute("data-placeholder");
    hook.el.querySelector("[data-part=clear]").click();

    await vi.waitFor(() => expect(submitted()).toBe(""));
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("请选择");
  });

  it("syncs disabled state after a server patch", () => {
    mount("json", true);
    const trigger = hook.el.querySelector("[data-part=trigger]");
    expect(trigger.disabled).toBe(true);

    hook.el.dataset.disabled = "false";
    hook.updated();
    expect(trigger.disabled).toBe(false);

    hook.el.dataset.disabled = "true";
    hook.updated();
    expect(trigger.disabled).toBe(true);
  });

  it("accepts refreshed options without losing an unacknowledged selection", async () => {
    mount();
    hook.select.api.setValue(["javascript"]);
    await vi.waitFor(() => expect(submitted()).toBe("javascript"));

    hook.el.querySelector("select").insertAdjacentHTML("beforeend", '<option value="text">Text</option>');
    hook.el
      .querySelector("[data-part=content]")
      .insertAdjacentHTML("beforeend", '<div data-part="item" data-value="text" data-label="Text">Text</div>');
    hook.updated();

    await vi.waitFor(() => expect(submitted()).toBe("javascript"));
    hook.el.querySelector("[data-part=trigger]").click();
    await vi.waitFor(() => expect(hook.el.querySelector("[data-part=content]").dataset.state).toBe("open"));
    expect(hook.el.querySelector("[data-part=content]").hidden).toBe(false);
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(false);

    hook.el.querySelector('[data-value="text"]').click();
    await vi.waitFor(() => expect(submitted()).toBe("text"));
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("Text");
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
  });

  it("toggles multiple values, keeps the list open, submits arrays, and clears all", async () => {
    mount("json,javascript", false, "multiple");
    const form = document.querySelector("form");
    const submittedValues = () => new FormData(form).getAll("language[]").filter(Boolean);

    expect(hook.select.api.value).toEqual(["json", "javascript"]);
    expect(hook.el.querySelectorAll("[data-part=tag]")).toHaveLength(2);
    expect(hook.el.querySelector("[data-part=content]").getAttribute("aria-multiselectable")).toBe("true");

    hook.el.dataset.onValueChange = "changed";
    hook.el.querySelector("[data-part=trigger]").click();
    hook.el.querySelector('[data-part="item"][data-value="javascript"]').click();

    await vi.waitFor(() => expect(submittedValues()).toEqual(["json"]));
    expect(hook.select.api.value).toEqual(["json"]);
    expect(hook.select.open).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", {
      value: ["json"],
      valueAsString: ["JSON"],
    });

    hook.el.querySelector("[data-part=clear]").click();
    await vi.waitFor(() => expect(submittedValues()).toEqual([]));
    expect(hook.el.querySelectorAll("[data-part=tag]")).toHaveLength(0);
    expect(hook.el.querySelector("[data-part=label]").textContent).toBe("Language");
    expect(hook.el.querySelector("[data-part=label]").hidden).toBe(false);
  });
});
