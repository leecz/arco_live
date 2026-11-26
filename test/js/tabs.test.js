// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import TabsHook from "../../js/Tabs.js";

let hook;

function mount({ active = "one", activation = "automatic", position = "top" } = {}) {
  document.body.innerHTML = `<div id="settings" data-active="${active}" data-activation="${activation}" data-position="${position}" data-on-change="change" data-on-tab-click="tab-click" data-on-close="close" data-on-add="add">
    <div data-part="tablist">
      <button type="button" data-part="tab" data-key="one" data-closable="true">One</button>
      <button type="button" data-part="tab" data-key="two" data-closable="false" disabled>Two</button>
      <button type="button" data-part="tab" data-key="three" data-closable="true">Three <span data-part="close">×</span></button>
    </div>
    <button type="button" data-part="add">Add</button>
    <div data-part="panel" data-key="one">Panel one</div>
    <div data-part="panel" data-key="two" hidden="until-found">Panel two</div>
    <div data-part="panel" data-key="three" hidden="until-found">Panel three</div>
  </div>`;
  const el = document.getElementById("settings");
  hook = { ...TabsHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const tab = (key) => hook.el.querySelector(`[data-part="tab"][data-key="${key}"]`);
const panel = (key) => hook.el.querySelector(`[data-part="panel"][data-key="${key}"]`);
const keydown = (target, key) => target.dispatchEvent(new KeyboardEvent("keydown", { key, bubbles: true, cancelable: true }));

afterEach(() => {
  if (hook?.tabs) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveTabs", () => {
  it("renders one selected tab and hides the other panels on mount", () => {
    mount();
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    expect(tab("one").tabIndex).toBe(0);
    expect(tab("three").tabIndex).toBe(-1);
    expect(panel("one").hasAttribute("hidden")).toBe(false);
    expect(panel("one").getAttribute("tabindex")).toBe("0");
    expect(panel("three").getAttribute("hidden")).toBe("until-found");
    expect(panel("three").hasAttribute("tabindex")).toBe(false);
  });

  it("selects on click and emits click and change events", () => {
    mount();
    tab("three").click();
    expect(tab("three").getAttribute("aria-selected")).toBe("true");
    expect(panel("three").hasAttribute("hidden")).toBe(false);
    expect(panel("one").getAttribute("hidden")).toBe("until-found");
    expect(hook.pushEvent).toHaveBeenCalledWith("tab-click", { key: "three" });
    expect(hook.pushEvent).toHaveBeenCalledWith("change", { key: "three" });

    hook.pushEvent.mockClear();
    tab("three").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("tab-click", { key: "three" });
    expect(hook.pushEvent).not.toHaveBeenCalledWith("change", expect.anything());
  });

  it("ignores disabled tabs", () => {
    mount();
    tab("two").dispatchEvent(new MouseEvent("click", { bubbles: true }));
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });

  it("navigates horizontally with wrapping, disabled-item skipping, Home, and End", () => {
    mount();
    tab("one").focus();
    keydown(tab("one"), "ArrowRight");
    expect(document.activeElement).toBe(tab("three"));
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { key: "three" });
    keydown(tab("three"), "ArrowRight");
    expect(document.activeElement).toBe(tab("one"));
    keydown(tab("one"), "End");
    expect(document.activeElement).toBe(tab("three"));
    keydown(tab("three"), "Home");
    expect(document.activeElement).toBe(tab("one"));
    keydown(tab("one"), "ArrowLeft");
    expect(document.activeElement).toBe(tab("three"));
  });

  it("uses vertical arrow keys without handling horizontal keys", () => {
    mount({ position: "left" });
    keydown(tab("one"), "ArrowRight");
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    keydown(tab("one"), "ArrowDown");
    expect(tab("three").getAttribute("aria-selected")).toBe("true");
    keydown(tab("three"), "ArrowUp");
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
  });

  it("moves focus without selecting in manual mode until activated", () => {
    mount({ activation: "manual" });
    tab("one").focus();
    keydown(tab("one"), "ArrowRight");
    expect(document.activeElement).toBe(tab("three"));
    expect(tab("three").getAttribute("aria-selected")).toBe("false");
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    expect(hook.pushEvent).not.toHaveBeenCalledWith("change", expect.anything());

    tab("three").click();
    expect(tab("three").getAttribute("aria-selected")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { key: "three" });
  });

  it("emits close and add events without selecting or reordering server-owned tabs", () => {
    mount();
    tab("three").querySelector("[data-part=close]").click();
    expect(hook.pushEvent).toHaveBeenCalledWith("close", { key: "three" });
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    expect(hook.pushEvent).not.toHaveBeenCalledWith("tab-click", expect.anything());

    keydown(tab("three"), "Delete");
    expect(hook.pushEvent).toHaveBeenCalledTimes(2);
    hook.el.querySelector("[data-part=add]").click();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("add", {});
    expect(tab("three").isConnected).toBe(true);
  });

  it("selects a panel revealed by find-in-page", () => {
    mount();
    panel("three").dispatchEvent(new Event("beforematch", { bubbles: false }));
    expect(tab("three").getAttribute("aria-selected")).toBe("true");
    expect(panel("three").hasAttribute("hidden")).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { key: "three" });
  });

  it("preserves local selection on unchanged echoes and accepts explicit server updates", () => {
    mount();
    tab("three").click();
    hook.updated();
    expect(tab("three").getAttribute("aria-selected")).toBe("true");

    hook.el.dataset.active = "one";
    hook.el.insertAdjacentHTML("beforeend", '<button type="button" data-part="tab" data-key="four">Four</button><div data-part="panel" data-key="four">Panel four</div>');
    hook.el.dataset.active = "four";
    hook.updated();
    expect(tab("four").getAttribute("aria-selected")).toBe("true");
    expect(panel("four").hasAttribute("hidden")).toBe(false);
  });

  it("falls back to the first enabled tab when the active tab disappears", () => {
    mount({ active: "three" });
    tab("three").remove();
    panel("three").remove();
    hook.updated();
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    expect(panel("one").hasAttribute("hidden")).toBe(false);
  });

  it("cleans up listeners on destroy", () => {
    mount();
    hook.destroyed();
    tab("three").click();
    expect(tab("one").getAttribute("aria-selected")).toBe("true");
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });
});
