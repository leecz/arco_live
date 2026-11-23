import { describe, expect, it, vi } from "vitest";
import { Component } from "../../js/component.js";
import { createMachineHook } from "../../js/machine.js";

describe("Component", () => {
  it("requires a root element", () => {
    expect(() => new Component(null)).toThrow("root element");
  });

  it("removes registered listeners on destroy", () => {
    const target = new EventTarget();
    const listener = vi.fn();
    const component = new Component({});

    component.listen(target, "change", listener);
    target.dispatchEvent(new Event("change"));
    component.destroy();
    target.dispatchEvent(new Event("change"));

    expect(listener).toHaveBeenCalledTimes(1);
  });
});

describe("createMachineHook", () => {
  it("connects LiveView lifecycle callbacks to the component", () => {
    class TestComponent extends Component {
      init = vi.fn();
      update = vi.fn();
      destroy = vi.fn();
    }

    const hook = createMachineHook(TestComponent);
    const context = { el: {} };

    hook.mounted.call(context);
    expect(context.component.init).toHaveBeenCalledOnce();

    hook.updated.call(context);
    expect(context.component.update).toHaveBeenCalledOnce();

    const component = context.component;
    hook.destroyed.call(context);
    expect(component.destroy).toHaveBeenCalledOnce();
    expect(context.component).toBeUndefined();
  });
});
