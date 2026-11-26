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

function parseRange(value) {
  const dates = (value || "").split(",").map(parseDate);
  if (dates.length !== 2 || !dates[0] || !dates[1]) return [];
  return toISO(dates[0]) <= toISO(dates[1]) ? dates : [dates[1], dates[0]];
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
    this.value = this.parseValue();
    this.committedValue = this.rangeMode() ? [...this.value] : this.value;
    this.serverValue = this.el.dataset.value || "";
    this.active = this.focusDate() || today();
    this.month = monthOf(this.active);
    this.open = false;
    this.hoverDate = null;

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

      const confirm = event.target.closest("[data-part='confirm']");
      if (confirm && this.el.contains(confirm) && !confirm.disabled) {
        event.preventDefault();
        this.confirmRange();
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

    this.listen(this.el, "mouseover", (event) => this.onDayHover(event));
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
      this.value = this.parseValue();
      this.committedValue = this.rangeMode() ? [...this.value] : this.value;
      this.active = this.focusDate() || today();
      this.month = monthOf(this.active);
      this.serverValue = value;
      this.hoverDate = null;
    }

    this.render();
  }

  mode() {
    return this.el.dataset.mode || "date";
  }

  rangeMode() {
    return this.mode() === "range";
  }

  parseValue() {
    const value = this.el.dataset.value || "";
    if (this.rangeMode()) return parseRange(value);
    return normalizeValue(parseDate(value), this.mode(), this.weekStart());
  }

  focusDate() {
    return this.rangeMode() ? this.value[0] || null : this.value;
  }

  weekStart() {
    return Number(this.el.dataset.startOfWeek || 0);
  }

  calendarMode() {
    return ["date", "range", "week"].includes(this.mode());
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

  onDayHover(event) {
    if (!this.rangeMode() || !this.open || this.value.length !== 1) return;
    const cell = event.target.closest("[data-part='day']");
    if (!cell || !this.el.contains(cell)) return;

    const date = parseDate(cell.dataset.date);
    if (!date) return;
    const hoverDate = this.disabledDate(date) ? null : date;
    const current = this.hoverDate && toISO(this.hoverDate);
    const next = hoverDate && toISO(hoverDate);
    if (current === next) return;

    this.hoverDate = hoverDate;
    this.renderDays();
  }

  setOpen(open) {
    this.open = open;
    this.hoverDate = null;
    if (this.rangeMode()) this.value = [...this.committedValue];
    const positioner = this.el.querySelector("[data-part='positioner']");
    const trigger = this.el.querySelector("[data-part='trigger']");
    if (positioner) positioner.hidden = !open;
    trigger?.setAttribute("aria-expanded", String(open));

    if (open) {
      const focusDate = this.focusDate();
      if (focusDate) {
        this.month = monthOf(focusDate);
        this.active = focusDate;
      }
      this.render();
    }
  }

  navigate(amount) {
    this.hoverDate = null;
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

    if (!this.rangeMode()) this.month = monthOf(selected);
    this.active = selected;

    if (this.rangeMode()) {
      if (this.value.length === 1) {
        const start = this.value[0];
        const range = toISO(selected) < toISO(start) ? [selected, start] : [start, selected];
        this.setDraftRange(range);
      } else {
        this.setDraftRange([selected]);
      }
      return;
    }

    this.setValue(selected, true);
    this.setOpen(false);
    this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
  }

  setDraftRange(value) {
    this.value = value;
    this.hoverDate = null;
    this.render();
  }

  confirmRange() {
    if (!this.rangeMode() || this.value.length !== 2) return;
    this.setValue([...this.value], true);
    this.setOpen(false);
    this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
  }

  setValue(value, emit = false) {
    const range = this.rangeMode();
    this.value = range ? value || [] : value;
    if (range) this.committedValue = [...this.value];
    this.hoverDate = null;
    const input = this.el.querySelector(range ? "[data-part='range-end']" : "[data-part='input']");
    const iso = !range && value ? toISO(value) : "";
    if (!range && input) input.value = iso;
    this.render();

    if (emit) {
      input?.dispatchEvent(new Event("change", { bubbles: true }));
      const event = this.el.dataset.onChange;
      const payload = range
        ? this.value.length === 2 ? this.value.map(toISO) : null
        : iso || null;
      if (event) this.hook.pushEvent(event, { value: payload });
    }
  }

  render() {
    if (this.rangeMode()) {
      const startInput = this.el.querySelector("[data-part='range-start']");
      const endInput = this.el.querySelector("[data-part='range-end']");
      for (const [input, date] of [[startInput, this.committedValue[0]], [endInput, this.committedValue[1]]]) {
        if (!input) continue;
        input.value = date ? toISO(date) : "";
        input.min = this.el.dataset.min || "";
        input.max = this.el.dataset.max || "";
      }
      this.el.toggleAttribute("data-selecting-range", this.value.length === 1);
    } else {
      const input = this.el.querySelector("[data-part='input']");
      if (input) {
        input.value = this.value ? toISO(this.value) : "";
        input.min = this.el.dataset.min || "";
        input.max = this.el.dataset.max || "";
      }
      this.el.removeAttribute("data-selecting-range");
    }

    if (this.rangeMode()) {
      for (const [part, date] of [["start", this.committedValue[0]], ["end", this.committedValue[1]]]) {
        const rangeValue = this.el.querySelector(`[data-part='range-value-${part}']`);
        if (!rangeValue) continue;
        rangeValue.textContent = date ? toISO(date) : rangeValue.dataset.placeholder;
        rangeValue.dataset.placeholderActive = String(!date);
      }
    } else {
      const value = this.el.querySelector("[data-part='value']");
      if (value) {
        value.textContent = displayValue(this.value, this.mode()) || this.el.dataset.placeholder;
        value.dataset.placeholderActive = String(!this.value);
      }
    }

    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = this.rangeMode() ? this.committedValue.length === 0 : !this.value;

    const confirm = this.el.querySelector("[data-part='confirm']");
    if (confirm) {
      const disabled = this.el.dataset.disabled === "" || this.el.dataset.disabled === "true";
      confirm.disabled = disabled || this.value.length !== 2;
    }

    this.renderLabel();
    this.renderWeekdays();
    if (this.calendarMode()) this.renderDays();
    else this.renderPeriods();
  }

  renderLabel() {
    const locale = this.el.dataset.locale || "zh-CN";
    const labels = this.el.querySelectorAll("[data-part='month-label']");
    if (labels.length === 0) return;

    labels.forEach((label, index) => {
      const month = monthOf(addMonths({ ...this.month, day: 1 }, index));
      if (this.calendarMode()) {
        label.textContent = new Intl.DateTimeFormat(locale, {
          year: "numeric",
          month: "long",
          timeZone: "UTC",
        }).format(new Date(Date.UTC(month.year, month.month - 1, 1)));
      } else if (this.mode() === "year") {
        const start = Math.floor(this.month.year / 10) * 10;
        label.textContent = `${start} - ${start + 9}`;
      } else {
        label.textContent = new Intl.DateTimeFormat(locale, {
          year: "numeric",
          timeZone: "UTC",
        }).format(new Date(Date.UTC(this.month.year, 0, 1)));
      }
    });
  }

  renderWeekdays() {
    const locale = this.el.dataset.locale || "zh-CN";
    const startOfWeek = this.weekStart();
    const weekdays = this.el.querySelector(".ar-date-picker-weekdays");
    if (weekdays) weekdays.hidden = !this.calendarMode();
    const format = new Intl.DateTimeFormat(locale, { weekday: "short", timeZone: "UTC" });

    this.el.querySelectorAll("[data-part='weekday']").forEach((weekday, index) => {
      weekday.textContent = format.format(new Date(Date.UTC(2023, 0, ((startOfWeek + index) % 7) + 1)));
    });
  }

  renderDays() {
    const currentISO = toISO(today());
    const range = this.rangeMode();
    const selectedISO = !range && this.value ? toISO(this.value) : null;
    const rangeStart = range && this.value[0] ? toISO(this.value[0]) : null;
    const rangeEnd = range && this.value[1] ? toISO(this.value[1]) : null;
    const rangePreviewEnd = rangeEnd || rangeStart;
    const hoverEnd = range && this.value.length === 1 && this.hoverDate ? toISO(this.hoverDate) : null;
    const hoverStart = hoverEnd && hoverEnd < rangeStart ? hoverEnd : rangeStart;
    const hoverRangeEnd = hoverEnd && hoverEnd < rangeStart ? rangeStart : hoverEnd;
    const activeISO = toISO(this.active);
    const selectedWeekEnd = this.mode() === "week" && this.value ? toISO(addDays(this.value, 6)) : null;

    this.el.querySelectorAll("[data-part='days']").forEach((panel, panelIndex) => {
      const first = monthOf(addMonths({ ...this.month, day: 1 }, panelIndex));
      const firstWeekday = new Date(Date.UTC(first.year, first.month - 1, 1)).getUTCDay();
      const start = addDays({ ...first, day: 1 }, -((firstWeekday - this.weekStart() + 7) % 7));

      panel.querySelectorAll("[data-part='day']").forEach((button, index) => {
        const date = addDays(start, index);
        const iso = toISO(date);
        const outside = date.month !== first.month || date.year !== first.year;
        const inRange = Boolean(rangeStart && iso >= rangeStart && iso <= rangePreviewEnd);
        const hoverInRange = Boolean(
          hoverStart && hoverRangeEnd && iso >= hoverStart && iso <= hoverRangeEnd
        );
        const selected = range
          ? iso === rangeStart || iso === rangeEnd
          : this.mode() === "week"
            ? selectedISO && iso >= selectedISO && iso <= selectedWeekEnd
            : iso === selectedISO;
        const isToday = iso === currentISO;
        const disabled = this.disabledDate(date);
        let dayValue = button.querySelector(".ar-date-picker-day-value");

        if (!dayValue) {
          dayValue = document.createElement("span");
          dayValue.className = "ar-date-picker-day-value";
          button.replaceChildren(dayValue);
        }

        dayValue.textContent = String(date.day);
        button.dataset.date = iso;
        button.toggleAttribute("data-outside", outside);
        button.toggleAttribute("data-selected", Boolean(selected));
        button.toggleAttribute("data-in-range", inRange);
        button.toggleAttribute("data-hover-in-range", hoverInRange);
        button.toggleAttribute("data-hover-range-start", hoverInRange && iso === hoverStart);
        button.toggleAttribute("data-hover-range-end", hoverInRange && iso === hoverRangeEnd);
        button.toggleAttribute("data-range-start", iso === rangeStart);
        button.toggleAttribute("data-range-end", iso === rangeEnd);
        button.toggleAttribute("data-today", isToday);
        button.disabled = disabled;
        button.tabIndex = iso === activeISO && !disabled ? 0 : -1;
        button.setAttribute("aria-label", iso);
        button.setAttribute("aria-pressed", String(Boolean(selected || inRange)));
        if (isToday) button.setAttribute("aria-current", "date");
        else button.removeAttribute("aria-current");
      });
    });
  }

  renderPeriods() {
    const container = this.el.querySelector("[data-part='periods']");
    if (!container) return;

    const locale = this.el.dataset.locale || "zh-CN";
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
