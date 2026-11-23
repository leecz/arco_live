// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import DatePickerHook from "../../js/DatePicker.js";

let hook;

function mount(value = "2024-06-15", mode = "date") {
  const days = Array.from(
    { length: 42 },
    () => '<button type="button" data-part="day"></button>',
  ).join("");
  const weekdays = Array.from(
    { length: 7 },
    () => '<span data-part="weekday"></span>',
  ).join("");

  document.body.innerHTML = `<form><div id="birthday" data-value="${value}" data-mode="${mode}" data-placeholder="Select date" data-start-of-week="1" data-locale="en-US" data-on-change="changed">
    <input type="date" name="birthday" data-part="input">
    <button type="button" data-part="trigger"><span data-part="value"></span></button>
    <button type="button" data-part="clear">Clear</button>
    <div data-part="positioner" hidden>
      <button type="button" data-part="prev">Previous</button>
      <span data-part="month-label"></span>
      <button type="button" data-part="next">Next</button>
      ${weekdays}
      <div data-part="days">${days}</div>
      <div data-part="periods"></div>
    </div>
  </div></form>`;

  const el = document.getElementById("birthday");
  hook = { ...DatePickerHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const submitted = () => new FormData(document.querySelector("form")).get("birthday");
const day = (value) => hook.el.querySelector(`[data-part="day"][data-date="${value}"]`);

afterEach(() => {
  hook?.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLiveDatePicker", () => {
  it("renders the selected date and submits the native value", () => {
    mount();
    expect(submitted()).toBe("2024-06-15");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2024-06-15");
    expect(day("2024-06-15").getAttribute("aria-pressed")).toBe("true");
    expect(hook.el.querySelector("[data-part=month-label]").textContent).toBe("June 2024");
  });

  it("navigates months, selects a day, and emits the ISO value", () => {
    mount();
    hook.el.querySelector("[data-part=trigger]").click();
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(false);

    hook.el.querySelector("[data-part=next]").click();
    expect(hook.el.querySelector("[data-part=month-label]").textContent).toBe("July 2024");

    day("2024-07-10").click();
    expect(submitted()).toBe("2024-07-10");
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { value: "2024-07-10" });
  });

  it("clears the value and restores the placeholder", () => {
    mount();
    hook.el.querySelector("[data-part=clear]").click();
    expect(submitted()).toBe("");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("Select date");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { value: null });
  });

  it("supports keyboard movement, escape, and explicit server updates", () => {
    mount();
    const trigger = hook.el.querySelector("[data-part=trigger]");
    trigger.dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));

    expect(document.activeElement).toBe(day("2024-06-15"));
    day("2024-06-15").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowRight", bubbles: true }));
    expect(document.activeElement).toBe(day("2024-06-16"));

    day("2024-06-16").dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
    expect(document.activeElement).toBe(trigger);

    hook.el.dataset.value = "2024-08-20";
    hook.updated();
    expect(submitted()).toBe("2024-08-20");
    expect(hook.el.querySelector("[data-part=month-label]").textContent).toBe("August 2024");
  });

  it("selects the whole week and submits its first day", () => {
    mount("2024-06-15", "week");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2024-W24");

    hook.el.querySelector("[data-part=trigger]").click();
    day("2024-06-19").click();

    expect(submitted()).toBe("2024-06-17");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2024-W25");
    expect(hook.el.querySelectorAll("[data-part=day][data-selected]")).toHaveLength(7);
  });

  it("selects month, quarter, and year periods", () => {
    mount("2024-06-15", "month");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2024-06");
    hook.el.querySelector("[data-part=trigger]").click();
    hook.el.querySelector("[data-part=next]").click();
    hook.el.querySelector('[data-part="period"][data-date="2025-03-01"]').click();
    expect(submitted()).toBe("2025-03-01");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2025-03");

    hook.destroyed();
    mount("2024-06-15", "quarter");
    hook.el.querySelector("[data-part=trigger]").click();
    hook.el.querySelector('[data-part="period"][data-date="2024-10-01"]').click();
    expect(submitted()).toBe("2024-10-01");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2024-Q4");

    hook.destroyed();
    mount("2024-06-15", "year");
    hook.el.querySelector("[data-part=trigger]").click();
    hook.el.querySelector('[data-part="period"][data-date="2024-01-01"]').click();
    expect(submitted()).toBe("2024-01-01");
    expect(hook.el.querySelector("[data-part=value]").textContent).toBe("2024");
  });

  it("moves between month cells with arrow keys", () => {
    mount("2024-06-15", "month");
    const trigger = hook.el.querySelector("[data-part=trigger]");
    trigger.dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    const june = hook.el.querySelector('[data-part="period"][data-date="2024-06-01"]');
    expect(document.activeElement).toBe(june);

    june.dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowRight", bubbles: true }));
    expect(document.activeElement).toBe(hook.el.querySelector('[data-part="period"][data-date="2024-07-01"]'));
  });
});
