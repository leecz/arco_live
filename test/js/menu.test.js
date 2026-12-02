// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import MenuHook from "../../js/Menu.js";

let hook;

function mount({ selected = "home", open = "", collapsed = false, selectable = true, accordion = false, mode = "vertical" } = {}) {
  document.body.innerHTML = `<nav id="menu" data-mode="${mode}" data-collapsed="${collapsed}" data-selectable="${selectable}" data-accordion="${accordion}" data-selected-keys="${selected}" data-open-keys="${open}" data-on-select="select" data-on-open-change="open" data-on-collapse-change="collapse">
    <ul role="menu">
      <li data-item-key="home"><button type="button" data-part="item" data-key="home" data-label="Home" data-key-path="home">Home</button></li>
      <li data-item-key="workspace"><button type="button" data-part="item" data-key="workspace" data-label="Workspace" data-key-path="workspace" data-parent-path="" data-has-children="true" aria-controls="workspace-submenu">Workspace</button><ul id="workspace-submenu" role="menu" hidden>
        <li data-item-key="guides"><button type="button" data-part="item" data-key="guides" data-label="Guides" data-key-path="workspace,guides" data-parent-path="workspace">Guides</button></li>
        <li data-item-key="disabled"><button type="button" data-part="item" data-key="disabled" disabled>Disabled</button></li>
      </ul></li>
      <li data-item-key="reports"><button type="button" data-part="item" data-key="reports" data-label="Reports" data-key-path="reports" data-parent-path="" data-has-children="true" aria-controls="reports-submenu">Reports</button><ul id="reports-submenu" role="menu" hidden><li data-item-key="monthly"><a href="/monthly" data-part="item" data-key="monthly" data-label="Monthly" data-key-path="reports,monthly">Monthly</a></li></ul></li>
    </ul>
    <button type="button" data-part="collapse">Collapse</button>
  </nav>`;
  const el = document.getElementById("menu");
  hook = { ...MenuHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const item = (key) => hook.el.querySelector(`[data-part="item"][data-key="${key}"]`);
const submenu = (key) => document.getElementById(`${key}-submenu`);
const keydown = (target, key) => target.dispatchEvent(new KeyboardEvent("keydown", { key, bubbles: true, cancelable: true }));

afterEach(() => {
  if (hook?.menu) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveMenu", () => {
  it("renders selection and one visible roving tab stop", () => {
    mount();
    expect(item("home").getAttribute("aria-current")).toBe("true");
    expect(item("home").tabIndex).toBe(0);
    expect(item("workspace").tabIndex).toBe(-1);
    expect(submenu("workspace").hidden).toBe(true);
  });

  it("selects commands and emits key path and selected keys", () => {
    mount({ open: "workspace" });
    item("guides").click();
    expect(item("guides").getAttribute("aria-current")).toBe("true");
    expect(item("home").hasAttribute("aria-current")).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("select", {
      key: "guides",
      key_path: ["workspace", "guides"],
      selected_keys: ["guides"],
    });
  });

  it("emits activation without changing selection when not selectable", () => {
    mount({ selectable: false });
    item("workspace").click();
    item("home").click();
    expect(item("home").getAttribute("aria-current")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("select", expect.objectContaining({ key: "home" }));
  });

  it("opens and closes submenus with events", () => {
    mount();
    item("workspace").click();
    expect(submenu("workspace").hidden).toBe(false);
    expect(item("workspace").getAttribute("aria-expanded")).toBe("true");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open", {
      key: "workspace",
      key_path: ["workspace"],
      open: true,
      open_keys: ["workspace"],
    });
    item("workspace").click();
    expect(submenu("workspace").hidden).toBe(true);
  });

  it("closes sibling submenus in accordion mode", () => {
    mount({ accordion: true, open: "workspace" });
    item("reports").click();
    expect(submenu("workspace").hidden).toBe(true);
    expect(submenu("reports").hidden).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("open", expect.objectContaining({ open_keys: ["reports"] }));
  });

  it("supports vertical keyboard navigation, disabled skipping, Home, and End", () => {
    mount();
    item("home").focus();
    keydown(item("home"), "ArrowDown");
    expect(document.activeElement).toBe(item("workspace"));
    keydown(item("workspace"), "ArrowDown");
    expect(document.activeElement).toBe(item("reports"));
    keydown(item("reports"), "Home");
    expect(document.activeElement).toBe(item("home"));
    keydown(item("home"), "End");
    expect(document.activeElement).toBe(item("reports"));
  });

  it("enters, leaves, and closes nested submenus with keyboard focus restoration", () => {
    mount();
    item("workspace").focus();
    keydown(item("workspace"), "ArrowRight");
    expect(submenu("workspace").hidden).toBe(false);
    expect(document.activeElement).toBe(item("guides"));
    keydown(item("guides"), "ArrowLeft");
    expect(submenu("workspace").hidden).toBe(true);
    expect(document.activeElement).toBe(item("workspace"));
    keydown(item("workspace"), "ArrowRight");
    keydown(item("guides"), "Escape");
    expect(submenu("workspace").hidden).toBe(true);
    expect(document.activeElement).toBe(item("workspace"));
  });

  it("supports horizontal arrow navigation and ArrowDown to enter submenus", () => {
    mount({ mode: "horizontal" });
    item("home").focus();
    keydown(item("home"), "ArrowRight");
    expect(document.activeElement).toBe(item("workspace"));
    keydown(item("workspace"), "ArrowDown");
    expect(submenu("workspace").hidden).toBe(false);
    expect(document.activeElement).toBe(item("guides"));
  });

  it("closes popups on outside interaction and Tab", () => {
    mount({ mode: "horizontal", open: "workspace" });
    document.body.click();
    expect(submenu("workspace").hidden).toBe(true);
    item("workspace").click();
    keydown(item("workspace"), "Tab");
    expect(submenu("workspace").hidden).toBe(true);
  });

  it("toggles collapsed state with an event", () => {
    mount({ open: "workspace" });
    hook.el.querySelector("[data-part=collapse]").click();
    expect(hook.el.dataset.collapsed).toBe("true");
    expect(hook.el.querySelector("[data-item-key=workspace]").dataset.popup).toBe("true");
    expect(submenu("workspace").hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("collapse", { collapsed: true });
  });

  it("preserves local state on unchanged echoes and accepts explicit server updates", () => {
    mount();
    item("workspace").click();
    hook.updated();
    expect(submenu("workspace").hidden).toBe(false);

    hook.el.dataset.selectedKeys = "guides";
    hook.el.dataset.openKeys = "workspace";
    hook.el.dataset.collapsed = "true";
    hook.updated();
    expect(item("guides").getAttribute("aria-current")).toBe("true");
    expect(hook.el.dataset.collapsed).toBe("true");
    expect(submenu("workspace").hidden).toBe(true);
  });

  it("cleans up listeners on destroy", () => {
    mount();
    hook.destroyed();
    item("workspace").click();
    expect(submenu("workspace").hidden).toBe(true);
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });
});
