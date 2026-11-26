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

  const inputs = mode === "range"
    ? '<input type="date" name="birthday[]" data-part="range-start"><input type="date" name="birthday[]" data-part="range-end">'
    : '<input type="date" name="birthday" data-part="input">';
  const triggerValue = mode === "range"
    ? '<span data-part="value"><span data-part="range-value-start" data-placeholder="开始日期"></span><span>-</span><span data-part="range-value-end" data-placeholder="结束日期"></span></span>'
    : '<span data-part="value"></span>';
  const panelCount = mode === "range" ? 2 : 1;
  const panels = Array.from({ length: panelCount }, () => `
    <span data-part="month-label"></span>
    ${weekdays}
    <div data-part="days">${days}</div>
  `).join("");
  const confirm = mode === "range" ? '<button type="button" data-part="confirm">确定</button>' : "";

  document.body.innerHTML = `<form><div id="birthday" data-value="${value}" data-mode="${mode}" data-placeholder="Select date" data-start-of-week="1" data-locale="en-US" data-on-change="changed">
    ${inputs}
    <button type="button" data-part="trigger">${triggerValue}</button>
    <button type="button" data-part="clear">Clear</button>
    <div data-part="positioner" hidden>
      <button type="button" data-part="prev">Previous</button>
      <button type="button" data-part="next">Next</button>
      ${panels}
      <div data-part="periods"></div>
      ${confirm}
    </div>
  </div></form>`;

  const el = document.getElementById("birthday");
  hook = { ...DatePickerHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const submitted = () => new FormData(document.querySelector("form")).get("birthday");
const submittedRange = () => new FormData(document.querySelector("form")).getAll("birthday[]");
const day = (value) => hook.el.querySelector(`[data-part="day"][data-date="${value}"]`);
const hover = (value) => day(value).dispatchEvent(new MouseEvent("mouseover", { bubbles: true }));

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

  it("uses Chinese fallback labels independently of direction", () => {
    mount();
    hook.el.removeAttribute("data-locale");
    hook.el.setAttribute("dir", "rtl");
    hook.el.setAttribute("data-placeholder", "请选择日期");
    hook.updated();

    expect(hook.el.querySelector("[data-part=month-label]").textContent).toBe("2024年6月");
    expect(hook.el.querySelector("[data-part=weekday]").textContent).toBe("周一");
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

  it("renders and submits a sorted inclusive range", () => {
    mount("2024-06-20,2024-06-10", "range");

    expect(submittedRange()).toEqual(["2024-06-10", "2024-06-20"]);
    expect(hook.el.querySelector("[data-part=range-value-start]").textContent).toBe("2024-06-10");
    expect(hook.el.querySelector("[data-part=range-value-end]").textContent).toBe("2024-06-20");
    expect(hook.el.querySelectorAll("[data-part=day]")).toHaveLength(84);
    expect(hook.el.querySelectorAll("[data-part=month-label]")[1].textContent).toBe("July 2024");
    expect(hook.el.querySelectorAll("[data-part=day][data-in-range]")).toHaveLength(11);
    expect(day("2024-06-10").hasAttribute("data-range-start")).toBe(true);
    expect(day("2024-06-20").hasAttribute("data-range-end")).toBe(true);
    expect(day("2024-06-15").getAttribute("aria-pressed")).toBe("true");
  });

  it("stages a completed range and commits only when confirmed", () => {
    mount("2024-06-01,2024-06-28", "range");
    hook.el.querySelector("[data-part=trigger]").click();
    day("2024-06-20").click();

    expect(submittedRange()).toEqual(["2024-06-01", "2024-06-28"]);
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(false);
    expect(hook.el.hasAttribute("data-selecting-range")).toBe(true);
    expect(hook.el.querySelector("[data-part=range-value-start]").textContent).toBe("2024-06-01");
    expect(hook.el.querySelector("[data-part=range-value-end]").textContent).toBe("2024-06-28");
    expect(hook.el.querySelector("[data-part=confirm]").disabled).toBe(true);
    expect(hook.pushEvent).not.toHaveBeenCalled();

    hook.updated();
    expect(day("2024-06-20").hasAttribute("data-range-start")).toBe(true);
    day("2024-06-10").click();

    expect(submittedRange()).toEqual(["2024-06-01", "2024-06-28"]);
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(false);
    expect(hook.el.querySelector("[data-part=confirm]").disabled).toBe(false);
    expect(hook.pushEvent).not.toHaveBeenCalled();

    hook.el.querySelector("[data-part=confirm]").click();
    expect(submittedRange()).toEqual(["2024-06-10", "2024-06-20"]);
    expect(hook.el.querySelector("[data-part=positioner]").hidden).toBe(true);
    expect(hook.el.hasAttribute("data-selecting-range")).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", {
      value: ["2024-06-10", "2024-06-20"],
    });
  });

  it("previews the hovered range without changing the selected value", () => {
    mount("2024-06-01,2024-06-28", "range");
    hook.el.querySelector("[data-part=trigger]").click();
    day("2024-06-10").click();
    hover("2024-06-20");

    expect(hook.el.querySelectorAll("[data-part=day][data-hover-in-range]")).toHaveLength(11);
    expect(day("2024-06-10").hasAttribute("data-hover-range-start")).toBe(true);
    expect(day("2024-06-20").hasAttribute("data-hover-range-end")).toBe(true);
    expect(day("2024-06-15").getAttribute("aria-pressed")).toBe("false");
    expect(submittedRange()).toEqual(["2024-06-01", "2024-06-28"]);
    expect(hook.pushEvent).not.toHaveBeenCalled();

    day("2024-06-20").click();
    expect(hook.el.querySelectorAll("[data-part=day][data-hover-in-range]")).toHaveLength(0);
    expect(hook.el.querySelectorAll("[data-part=day][data-in-range]")).toHaveLength(11);
  });

  it("previews a reversed hover range and ignores disabled dates", () => {
    mount("2024-06-01,2024-06-28", "range");
    hook.el.querySelector("[data-part=trigger]").click();
    day("2024-06-10").click();
    hover("2024-06-05");

    expect(hook.el.querySelectorAll("[data-part=day][data-hover-in-range]")).toHaveLength(6);
    expect(day("2024-06-05").hasAttribute("data-hover-range-start")).toBe(true);
    expect(day("2024-06-10").hasAttribute("data-hover-range-end")).toBe(true);

    hook.el.dataset.min = "2024-06-10";
    hover("2024-06-04");
    expect(hook.el.querySelectorAll("[data-part=day][data-hover-in-range]")).toHaveLength(0);
  });

  it("selects across two visible months without shifting the panels", () => {
    mount("2024-06-01,2024-06-28", "range");
    hook.el.querySelector("[data-part=trigger]").click();
    day("2024-07-10").click();
    day("2024-06-20").click();
    hook.el.querySelector("[data-part=confirm]").click();

    expect(submittedRange()).toEqual(["2024-06-20", "2024-07-10"]);
    const labels = hook.el.querySelectorAll("[data-part=month-label]");
    expect(labels[0].textContent).toBe("June 2024");
    expect(labels[1].textContent).toBe("July 2024");
  });

  it("allows a same-day range", () => {
    mount("2024-06-01,2024-06-28", "range");
    hook.el.querySelector("[data-part=trigger]").click();
    day("2024-06-15").click();
    day("2024-06-15").click();
    hook.el.querySelector("[data-part=confirm]").click();

    expect(submittedRange()).toEqual(["2024-06-15", "2024-06-15"]);
    expect(day("2024-06-15").hasAttribute("data-range-start")).toBe(true);
    expect(day("2024-06-15").hasAttribute("data-range-end")).toBe(true);
  });

  it("discards an unconfirmed range when the calendar is closed", () => {
    mount("2024-06-01,2024-06-28", "range");
    const trigger = hook.el.querySelector("[data-part=trigger]");
    trigger.click();
    day("2024-06-20").click();
    day("2024-06-10").click();
    trigger.click();
    trigger.click();

    expect(submittedRange()).toEqual(["2024-06-01", "2024-06-28"]);
    expect(day("2024-06-01").hasAttribute("data-range-start")).toBe(true);
    expect(day("2024-06-28").hasAttribute("data-range-end")).toBe(true);
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });

  it("clears both range values and emits null", () => {
    mount("2024-06-10,2024-06-20", "range");
    hook.el.querySelector("[data-part=clear]").click();

    expect(submittedRange()).toEqual(["", ""]);
    expect(hook.el.querySelector("[data-part=range-value-start]").textContent).toBe("开始日期");
    expect(hook.el.querySelector("[data-part=range-value-end]").textContent).toBe("结束日期");
    expect(hook.el.querySelectorAll("[data-part=day][data-in-range]")).toHaveLength(0);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("changed", { value: null });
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
