// @vitest-environment happy-dom
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import StatisticHook from "../../js/Statistic.js";

let hook;
let frames;
let frameId;
let motion;

function mount({ value = "12345.67", integer = "12,345", decimal = "67", countUp = true, duration = "1000", precision = "2" } = {}) {
  document.body.innerHTML = `<div id="statistic"
    data-value="${value}" data-integer="${integer}" data-decimal="${decimal}"
    data-count-up="${countUp}" data-count-from="0" data-count-duration="${duration}"
    data-precision="${precision}" data-group-separator="true">
    <span data-part="number"><span data-part="integer">${integer}</span><span data-part="decimal">.${decimal}</span></span>
  </div>`;
  hook = { ...StatisticHook, el: document.getElementById("statistic") };
  hook.mounted();
}

function flushFrame(timestamp) {
  const pending = Array.from(frames.entries());
  frames.clear();
  pending.forEach(([id, callback]) => {
    if (id) callback(timestamp);
  });
}

const integer = () => hook.el.querySelector("[data-part=integer]");
const decimal = () => hook.el.querySelector("[data-part=decimal]");

beforeEach(() => {
  frames = new Map();
  frameId = 0;
  motion = { matches: false, addEventListener: vi.fn() };
  vi.stubGlobal("matchMedia", vi.fn(() => motion));
  vi.stubGlobal("requestAnimationFrame", vi.fn((callback) => {
    const id = ++frameId;
    frames.set(id, callback);
    return id;
  }));
  vi.stubGlobal("cancelAnimationFrame", vi.fn((id) => frames.delete(id)));
});

afterEach(() => {
  if (hook?.statistic) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
  vi.unstubAllGlobals();
});

describe("ArcoLiveStatistic", () => {
  it("counts up with grouping and fixed precision, then keeps the exact final value", () => {
    mount();
    expect(integer().textContent).toBe("0");
    expect(decimal().textContent).toBe(".00");
    flushFrame(0);
    flushFrame(500);
    expect(integer().textContent).toBe("11,574");
    expect(decimal().textContent).toBe(".07");
    flushFrame(1000);
    expect(integer().textContent).toBe("12,345");
    expect(decimal().textContent).toBe(".67");
    expect(hook.el.dataset.state).toBe("idle");
  });

  it("animates server value changes from the currently displayed number", () => {
    mount();
    flushFrame(0);
    flushFrame(500);
    const current = hook.statistic.current;
    hook.el.dataset.value = "20000";
    hook.el.dataset.integer = "20,000";
    hook.el.dataset.decimal = "00";
    hook.updated();
    expect(hook.statistic.animation.from).toBe(current);
    flushFrame(1000);
    flushFrame(1500);
    flushFrame(2000);
    expect(integer().textContent).toBe("20,000");
  });

  it("shows the final value immediately without count-up", () => {
    mount({ countUp: false });
    expect(integer().textContent).toBe("12,345");
    expect(requestAnimationFrame).not.toHaveBeenCalled();
  });

  it("shows the final value when reduced motion is preferred", () => {
    motion.matches = true;
    mount();
    expect(integer().textContent).toBe("12,345");
    expect(requestAnimationFrame).not.toHaveBeenCalled();
  });

  it("cancels an active animation when reduced motion changes", () => {
    mount();
    flushFrame(0);
    flushFrame(250);
    motion.matches = true;
    const listener = motion.addEventListener.mock.calls[0][1];
    listener();
    expect(integer().textContent).toBe("12,345");
    expect(frames.size).toBe(0);
  });

  it("supports zero-duration animations and hides an empty decimal", () => {
    mount({ value: "1000", integer: "1,000", decimal: "", duration: "0", precision: "" });
    expect(integer().textContent).toBe("1,000");
    expect(decimal().hidden).toBe(true);
    expect(requestAnimationFrame).not.toHaveBeenCalled();
  });

  it("cancels scheduled frames on destroy", () => {
    mount();
    expect(frames.size).toBe(1);
    hook.destroyed();
    expect(frames.size).toBe(0);
  });
});
