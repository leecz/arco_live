// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import TimePickerHook, { parseTime } from "../../js/TimePicker.js";

let hook;

function mount({ value = "09:30:15", min = "09:00:00", max = "17:00:00", twelve = false, disabled = false, open = false } = {}) {
  const option = (unit, value, label = String(value).padStart(2, "0")) => `<button data-part="option" data-unit="${unit}" data-value="${value}">${label}</button>`;
  document.body.innerHTML = `<div id="time" data-value="${value}" data-min="${min}" data-max="${max}" data-twelve-hours="${twelve}" data-show-seconds="true" data-disabled="${disabled}" data-default-open="${open}" data-placeholder="Select time" data-on-change="changed" data-hide-disabled-options="false">
    <button data-part="trigger"><span data-part="value"></span></button>
    <input data-part="input" type="time" name="time" step="1"><button data-part="clear">Clear</button>
    <div data-part="positioner" hidden>
      <div data-part="column" data-unit="hour">${[8, 9, 10, 17, 18].map((v) => option("hour", v)).join("")}</div>
      <div data-part="column" data-unit="minute">${[0, 15, 30, 45].map((v) => option("minute", v)).join("")}</div>
      <div data-part="column" data-unit="second">${[0, 15, 30, 45].map((v) => option("second", v)).join("")}</div>
      <div data-part="column" data-unit="period">${option("period", 0, "AM")}${option("period", 1, "PM")}</div>
    </div>
  </div>`;
  hook = { ...TimePickerHook, el: document.getElementById("time"), pushEvent: vi.fn() };
  hook.mounted();
}

const part = (name) => hook.el.querySelector(`[data-part=${name}]`);
const option = (unit, value) => hook.el.querySelector(`[data-part=option][data-unit=${unit}][data-value='${value}']`);

afterEach(() => {
  if (hook?.timePicker) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("time parsing", () => {
  it("parses 24-hour and 12-hour values and rejects invalid times", () => {
    expect(parseTime("09:30:15")).toBe(34215);
    expect(parseTime("02:30 PM")).toBe(52200);
    expect(parseTime("12:00 AM")).toBe(0);
    expect(parseTime("24:00")).toBeNull();
    expect(parseTime("invalid")).toBeNull();
  });
});

describe("ArcoLiveTimePicker", () => {
  it("opens the panel and selects hour, minute, and second options", () => {
    mount();
    part("trigger").click();
    expect(part("positioner").hidden).toBe(false);
    option("hour", 10).click();
    expect(part("input").value).toBe("10:30:15");
    option("minute", 45).click();
    expect(part("input").value).toBe("10:45:15");
    option("second", 30).click();
    expect(part("input").value).toBe("10:45:30");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { value: "10:45:30" });
  });

  it("disables out-of-range options as other columns change", () => {
    mount({ value: "16:30:15", open: true });
    expect(option("hour", 8).disabled).toBe(true);
    expect(option("hour", 18).disabled).toBe(true);
    expect(option("hour", 9).disabled).toBe(false);
    option("minute", 0).click();
    option("second", 0).click();
    option("hour", 17).click();
    expect(option("minute", 15).disabled).toBe(true);
    expect(option("minute", 0).disabled).toBe(false);
  });

  it("supports 12-hour display and AM/PM selection", () => {
    mount({ value: "14:30:00", min: "", max: "", twelve: true, open: true });
    expect(part("value").textContent).toBe("02:30:00 PM");
    option("period", 0).click();
    expect(part("input").value).toBe("02:30");
    expect(part("value").textContent).toBe("02:30:00 AM");
  });

  it("clears the value and emits nil", () => {
    mount();
    part("clear").click();
    expect(part("input").value).toBe("");
    expect(part("value").textContent).toBe("Select time");
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { value: null });
  });

  it("supports keyboard navigation and Escape", () => {
    mount();
    part("trigger").dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(part("positioner").hidden).toBe(false);
    option("hour", 9).dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowDown", bubbles: true }));
    expect(part("input").value).toBe("10:30:15");
    option("hour", 10).dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
    expect(part("positioner").hidden).toBe(true);
    expect(document.activeElement).toBe(part("trigger"));
  });

  it("accepts explicit server updates and preserves unchanged local state", () => {
    mount();
    option("hour", 10).click();
    hook.updated();
    expect(part("input").value).toBe("10:30:15");
    hook.el.dataset.value = "12:15:30";
    hook.updated();
    expect(part("input").value).toBe("12:15:30");
  });

  it("does not open while disabled and removes listeners on destroy", () => {
    mount({ disabled: true });
    part("trigger").click();
    expect(part("positioner").hidden).toBe(true);
    hook.destroyed();
    mount();
    hook.destroyed();
    part("trigger").click();
    expect(part("positioner").hidden).toBe(true);
  });
});
