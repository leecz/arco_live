import { Component } from "./component.js";
import { createMachineHook } from "./machine.js";

const DAY_MS = 24 * 60 * 60 * 1000;

function parseDate(value) {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value || "");
  if (!match) return null;

  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const date = new Date(Date.UTC(year, month - 1, day));

  if (
    date.getUTCFullYear() !== year ||
    date.getUTCMonth() !== month - 1 ||
    date.getUTCDate() !== day
  ) {
    return null;
  }

  return { year, month, day };
}

function toISO(value) {
  return `${value.year}-${String(value.month).padStart(2, "0")}-${String(value.day).padStart(2, "0")}`;
}

function monthOf(value) {
  return { year: value.year, month: value.month };
}

function addDays(value, amount) {
  const date = new Date(Date.UTC(value.year, value.month - 1, value.day) + amount * DAY_MS);
  return { year: date.getUTCFullYear(), month: date.getUTCMonth() + 1, day: date.getUTCDate() };
}

function addMonths(value, amount) {
  const target = new Date(Date.UTC(value.year, value.month - 1 + amount, 1));
  const day = Math.min(value.day, new Date(Date.UTC(target.getUTCFullYear(), target.getUTCMonth() + 1, 0)).getUTCDate());
  return { year: target.getUTCFullYear(), month: target.getUTCMonth() + 1, day };
}

function startOfWeek(value, start) {
  const weekday = new Date(Date.UTC(value.year, value.month - 1, value.day)).getUTCDay();
  return addDays(value, -((weekday - start + 7) % 7));
}

function normalizeValue(value, mode, weekStart) {
  if (!value) return null;
  if (mode === "week") return startOfWeek(value, weekStart);
  if (mode === "month") return { ...value, day: 1 };
  if (mode === "quarter") return { year: value.year, month: Math.floor((value.month - 1) / 3) * 3 + 1, day: 1 };
  if (mode === "year") return { year: value.year, month: 1, day: 1 };
  return value;
}

function weekLabel(value) {
  const date = new Date(Date.UTC(value.year, value.month - 1, value.day));
  const weekday = (date.getUTCDay() + 6) % 7;
  const thursday = addDays(value, 3 - weekday);
  const firstThursday = addDays({ year: thursday.year, month: 1, day: 1 }, 3 - ((new Date(Date.UTC(thursday.year, 0, 1)).getUTCDay() + 6) % 7));
  const week = Math.round((Date.UTC(thursday.year, thursday.month - 1, thursday.day) - Date.UTC(firstThursday.year, firstThursday.month - 1, firstThursday.day)) / (7 * DAY_MS)) + 1;
  return `${thursday.year}-W${String(week).padStart(2, "0")}`;
}

function displayValue(value, mode) {
  if (!value) return null;
  if (mode === "week") return weekLabel(value);
  if (mode === "month") return `${value.year}-${String(value.month).padStart(2, "0")}`;
  if (mode === "quarter") return `${value.year}-Q${Math.floor((value.month - 1) / 3) + 1}`;
  if (mode === "year") return String(value.year);
  return toISO(value);
}

function today() {
  const date = new Date();
  return { year: date.getFullYear(), month: date.getMonth() + 1, day: date.getDate() };
}

class DatePicker extends Component {
  init() {
    this.value = normalizeValue(parseDate(this.el.dataset.value), this.mode(), this.weekStart());
    this.serverValue = this.el.dataset.value || "";
    this.month = monthOf(this.value || today());
    this.active = this.value || today();
    this.open = false;

    this.listen(this.el, "click", (event) => {
      const clear = event.target.closest("[data-part='clear']");
      if (clear && this.el.contains(clear)) {
        event.preventDefault();
        this.setValue(null, true);
        this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
        return;
      }

      const trigger = event.target.closest("[data-part='trigger']");
      if (trigger && this.el.contains(trigger) && !trigger.disabled) {
        event.preventDefault();
        this.setOpen(!this.open);
        return;
      }

      const previous = event.target.closest("[data-part='prev']");
      if (previous && this.el.contains(previous)) {
        event.preventDefault();
        this.navigate(-1);
        return;
      }

      const next = event.target.closest("[data-part='next']");
      if (next && this.el.contains(next)) {
        event.preventDefault();
        this.navigate(1);
        return;
      }

      const cell = event.target.closest("[data-part='day'], [data-part='period']");
      if (cell && this.el.contains(cell) && !cell.disabled) this.selectDate(cell.dataset.date);
    });

    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(document, "click", (event) => {
      if (this.open && !this.el.contains(event.target)) this.setOpen(false);
    });

    this.syncDisabled();
    this.render();
    this.setOpen(this.el.hasAttribute("data-default-open"));
  }

  update() {
    const value = this.el.dataset.value || "";
    this.syncDisabled();

    if (value !== this.serverValue) {
      this.value = normalizeValue(parseDate(value), this.mode(), this.weekStart());
      this.month = monthOf(this.value || today());
      this.active = this.value || today();
      this.serverValue = value;
    }

    this.render();
  }

  mode() {
    return this.el.dataset.mode || "date";
  }

  weekStart() {
    return Number(this.el.dataset.startOfWeek || 0);
  }

  calendarMode() {
    return ["date", "week"].includes(this.mode());
  }

  syncDisabled() {
    const disabled = this.el.dataset.disabled === "" || this.el.dataset.disabled === "true";
    const trigger = this.el.querySelector("[data-part='trigger']");
    if (trigger) trigger.disabled = disabled;
    if (disabled && this.open) this.setOpen(false);
  }

  disabledDate(value) {
    const min = this.el.dataset.min;
    const max = this.el.dataset.max;
    const date = toISO(value);
    return (min && date < min) || (max && date > max);
  }

  setOpen(open) {
    this.open = open;
    const positioner = this.el.querySelector("[data-part='positioner']");
    const trigger = this.el.querySelector("[data-part='trigger']");
    if (positioner) positioner.hidden = !open;
    trigger?.setAttribute("aria-expanded", String(open));

    if (open) {
      if (this.value) {
        this.month = monthOf(this.value);
        this.active = this.value;
      }
      this.render();
    }
  }

  navigate(amount) {
    this.month = this.shiftPanel(this.month, amount);
    this.active = { ...this.month, day: 1 };
    this.render();
  }

  shiftPanel(value, amount) {
    if (this.calendarMode()) return monthOf(addMonths({ ...value, day: 1 }, amount));
    const years = this.mode() === "year" ? amount * 10 : amount;
    return { year: value.year + years, month: 1 };
  }

  selectDate(value) {
    const date = parseDate(value);
    if (!date) return;
    const selected = normalizeValue(date, this.mode(), this.weekStart());
    if (this.disabledDate(selected)) return;

    this.value = selected;
    this.month = monthOf(selected);
    this.active = selected;
    this.setValue(selected, true);
    this.setOpen(false);
    this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
  }

  setValue(value, emit = false) {
    this.value = value;
    const input = this.el.querySelector("[data-part='input']");
    const iso = value ? toISO(value) : "";
    if (input) input.value = iso;
    this.render();

    if (emit) {
      input?.dispatchEvent(new Event("change", { bubbles: true }));
      const event = this.el.dataset.onChange;
      if (event) this.hook.pushEvent(event, { value: iso || null });
    }
  }

  render() {
    const input = this.el.querySelector("[data-part='input']");
    if (input) {
      input.value = this.value ? toISO(this.value) : "";
      input.min = this.el.dataset.min || "";
      input.max = this.el.dataset.max || "";
    }

    const value = this.el.querySelector("[data-part='value']");
    if (value) {
      value.textContent = displayValue(this.value, this.mode()) || this.el.dataset.placeholder;
      value.dataset.placeholderActive = String(!this.value);
    }

    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = !this.value;

    this.renderLabel();
    this.renderWeekdays();
    if (this.calendarMode()) this.renderDays();
    else this.renderPeriods();
  }

  renderLabel() {
    const locale = this.el.dataset.locale || "en-US";
    const label = this.el.querySelector("[data-part='month-label']");
    if (!label) return;

    if (this.calendarMode()) {
      label.textContent = new Intl.DateTimeFormat(locale, {
        year: "numeric",
        month: "long",
        timeZone: "UTC",
      }).format(new Date(Date.UTC(this.month.year, this.month.month - 1, 1)));
    } else if (this.mode() === "year") {
      const start = Math.floor(this.month.year / 10) * 10;
      label.textContent = `${start} - ${start + 9}`;
    } else {
      label.textContent = new Intl.DateTimeFormat(locale, {
        year: "numeric",
        timeZone: "UTC",
      }).format(new Date(Date.UTC(this.month.year, 0, 1)));
    }
  }

  renderWeekdays() {
    const locale = this.el.dataset.locale || "en-US";
    const startOfWeek = this.weekStart();
    const weekdays = this.el.querySelector(".ar-date-picker-weekdays");
    if (weekdays) weekdays.hidden = !this.calendarMode();
    const format = new Intl.DateTimeFormat(locale, { weekday: "short", timeZone: "UTC" });

    this.el.querySelectorAll("[data-part='weekday']").forEach((weekday, index) => {
      weekday.textContent = format.format(new Date(Date.UTC(2023, 0, ((startOfWeek + index) % 7) + 1)));
    });
  }

  renderDays() {
    const first = { ...this.month, day: 1 };
    const firstWeekday = new Date(Date.UTC(first.year, first.month - 1, 1)).getUTCDay();
    const start = addDays(first, -((firstWeekday - this.weekStart() + 7) % 7));
    const currentISO = toISO(today());
    const selectedISO = this.value ? toISO(this.value) : null;
    const activeISO = toISO(this.active);
    const selectedWeekEnd = this.mode() === "week" && this.value ? toISO(addDays(this.value, 6)) : null;

    this.el.querySelectorAll("[data-part='day']").forEach((button, index) => {
      const date = addDays(start, index);
      const iso = toISO(date);
      const outside = date.month !== this.month.month || date.year !== this.month.year;
      const selected = this.mode() === "week"
        ? selectedISO && iso >= selectedISO && iso <= selectedWeekEnd
        : iso === selectedISO;
      const isToday = iso === currentISO;
      const disabled = this.disabledDate(date);

      button.textContent = String(date.day);
      button.dataset.date = iso;
      button.toggleAttribute("data-outside", outside);
      button.toggleAttribute("data-selected", Boolean(selected));
      button.toggleAttribute("data-today", isToday);
      button.disabled = disabled;
      button.tabIndex = iso === activeISO && !disabled ? 0 : -1;
      button.setAttribute("aria-label", iso);
      button.setAttribute("aria-pressed", String(Boolean(selected)));
      if (isToday) button.setAttribute("aria-current", "date");
      else button.removeAttribute("aria-current");
    });
  }

  renderPeriods() {
    const container = this.el.querySelector("[data-part='periods']");
    if (!container) return;

    const locale = this.el.dataset.locale || "en-US";
    const selectedISO = this.value ? toISO(this.value) : null;
    const activeISO = toISO(this.active);
    const decade = Math.floor(this.month.year / 10) * 10;
    const cells = [];

    if (this.mode() === "month") {
      const format = new Intl.DateTimeFormat(locale, { month: "short", timeZone: "UTC" });
      for (let month = 1; month <= 12; month++) {
        const date = { year: this.month.year, month, day: 1 };
        cells.push({ date, label: format.format(new Date(Date.UTC(date.year, month - 1, 1))), outside: false });
      }
    } else if (this.mode() === "quarter") {
      for (let quarter = 0; quarter < 4; quarter++) {
        const date = { year: this.month.year, month: quarter * 3 + 1, day: 1 };
        cells.push({ date, label: `Q${quarter + 1}`, outside: false });
      }
    } else {
      for (let year = decade - 1; year <= decade + 10; year++) {
        cells.push({ date: { year, month: 1, day: 1 }, label: String(year), outside: year < decade || year > decade + 9 });
      }
    }

    container.replaceChildren(...cells.map(({ date, label, outside }) => {
      const iso = toISO(date);
      const selected = iso === selectedISO;
      const button = document.createElement("button");
      button.type = "button";
      button.className = "ar-date-picker-day ar-date-picker-period";
      button.dataset.part = "period";
      button.dataset.date = iso;
      button.toggleAttribute("data-outside", outside);
      button.toggleAttribute("data-selected", selected);
      button.disabled = this.disabledDate(date);
      button.tabIndex = iso === activeISO && !button.disabled ? 0 : -1;
      button.setAttribute("aria-label", `${date.year} ${label}`);
      button.setAttribute("aria-pressed", String(selected));
      button.textContent = label;
      return button;
    }));
  }

  focusActive() {
    this.el.querySelector(`[data-date='${toISO(this.active)}']`)?.focus({ preventScroll: true });
  }

  moveActive(amount) {
    let target;
    if (this.mode() === "month") target = addMonths(this.active, amount);
    else if (this.mode() === "quarter") target = addMonths(this.active, amount * 3);
    else if (this.mode() === "year") target = addMonths(this.active, amount * 12);
    else target = addDays(this.active, amount);

    if (this.disabledDate(target)) return;
    this.active = target;
    this.month = monthOf(target);
    this.render();
    this.focusActive();
  }

  moveToWeekBoundary(end) {
    const current = (new Date(Date.UTC(this.active.year, this.active.month - 1, this.active.day)).getUTCDay() - this.weekStart() + 7) % 7;
    this.moveActive(end ? 6 - current : -current);
  }

  onKeydown(event) {
    const trigger = event.target.closest("[data-part='trigger']");
    const cell = event.target.closest("[data-part='day'], [data-part='period']");

    if (trigger && event.key === "ArrowDown") {
      event.preventDefault();
      this.setOpen(true);
      this.focusActive();
      return;
    }

    if (!cell) return;

    if (event.key === "Escape") {
      event.preventDefault();
      this.setOpen(false);
      this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
      return;
    }

    const verticalStep = this.calendarMode() ? 7 : this.mode() === "quarter" ? 2 : 3;
    const movements = {
      ArrowLeft: -1,
      ArrowRight: 1,
      ArrowUp: -verticalStep,
      ArrowDown: verticalStep,
    };

    if (event.key in movements) {
      event.preventDefault();
      this.moveActive(movements[event.key]);
    } else if ((event.key === "Home" || event.key === "End") && this.calendarMode()) {
      event.preventDefault();
      this.moveToWeekBoundary(event.key === "End");
    } else if (event.key === "PageUp" || event.key === "PageDown") {
      event.preventDefault();
      const amount = event.key === "PageUp" ? -1 : 1;
      const months = this.calendarMode() ? amount : amount * (this.mode() === "year" ? 120 : 12);
      this.active = addMonths(this.active, months);
      this.month = monthOf(this.active);
      this.render();
      this.focusActive();
    }
  }
}

export default createMachineHook(DatePicker);
