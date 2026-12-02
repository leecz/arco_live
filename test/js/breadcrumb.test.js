// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import BreadcrumbHook from "../../js/Breadcrumb.js";

let hook;

function mount() {
  document.body.innerHTML = `<nav id="breadcrumb" data-on-open-change="open">
    <button type="button" data-part="trigger" data-key="channel" aria-controls="channel-menu">Channel</button>
    <div id="channel-menu" data-part="menu" hidden><button type="button" data-part="item">Users</button></div>
    <button type="button" data-part="trigger" data-key="more" aria-controls="more-menu">More</button>
    <div id="more-menu" data-part="menu" hidden><button type="button" data-part="item">Home</button></div>
  </nav>`;
  const el = document.getElementById("breadcrumb");
  hook = { ...BreadcrumbHook, el, pushEvent: vi.fn() };
  hook.mounted();
}

const trigger = (key) => hook.el.querySelector(`[data-key="${key}"]`);
const menu = (key) => document.getElementById(`${key}-menu`);

afterEach(() => {
  if (hook?.breadcrumb) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveBreadcrumb", () => {
  it("opens one menu at a time and emits open events", () => {
    mount();
    trigger("channel").click();
    expect(menu("channel").hidden).toBe(false);
    expect(trigger("channel").getAttribute("aria-expanded")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open", { key: "channel", open: true });

    trigger("more").click();
    expect(menu("channel").hidden).toBe(true);
    expect(menu("more").hidden).toBe(false);
  });

  it("closes on outside interaction and menu item selection", () => {
    mount();
    trigger("channel").click();
    document.body.click();
    expect(menu("channel").hidden).toBe(true);

    trigger("channel").click();
    menu("channel").querySelector("[data-part=item]").click();
    expect(menu("channel").hidden).toBe(true);
  });

  it("opens with ArrowDown and focuses the first item", () => {
    mount();
    trigger("channel").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(menu("channel").hidden).toBe(false);
    expect(document.activeElement).toBe(menu("channel").querySelector("[data-part=item]"));
  });

  it("closes with Escape and restores trigger focus", () => {
    mount();
    trigger("channel").click();
    trigger("channel").dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
    expect(menu("channel").hidden).toBe(true);
    expect(document.activeElement).toBe(trigger("channel"));
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open", { key: "channel", open: false });
  });

  it("handles updates and cleans up listeners", () => {
    mount();
    trigger("channel").click();
    hook.updated();
    expect(menu("channel").hidden).toBe(false);
    hook.destroyed();
    trigger("more").click();
    expect(menu("more").hidden).toBe(true);
  });
});
