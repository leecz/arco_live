import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

export function parseTime(value) {
  const match = /^(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\s*(AM|PM|am|pm))?$/.exec(String(value || "").trim());
  if (!match) return null;
  let hour = Number(match[1]);
  const minute = Number(match[2]);
  const second = Number(match[3] || 0);
  const period = match[4]?.toLowerCase();
  if (minute > 59 || second > 59 || (period ? hour < 1 || hour > 12 : hour > 23)) return null;
  if (period) hour = (hour % 12) + (period === "pm" ? 12 : 0);
  return hour * 3600 + minute * 60 + second;
}

function parts(value) {
  return { hour: Math.floor(value / 3600), minute: Math.floor(value / 60) % 60, second: value % 60 };
}

function pad2(value) {
  return String(value).padStart(2, "0");
}

class TimePicker extends Component {
  init() {
    this.value = parseTime(this.el.dataset.value);
    this.serverValue = this.el.dataset.value || "";
    this.open = false;

    this.listen(this.el, "click", (event) => this.onClick(event));
    this.listen(this.el, "keydown", (event) => this.onKeydown(event));
    this.listen(document, "click", (event) => {
      if (this.open && !this.el.contains(event.target)) this.setOpen(false);
    });

    this.render();
    this.setOpen(dataEnabled(this.el.dataset.defaultOpen));
  }

  update() {
    const value = this.el.dataset.value || "";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.value = parseTime(value);
    }
    this.syncDisabled();
    this.render();
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  min() {
    return parseTime(this.el.dataset.min);
  }

  max() {
    return parseTime(this.el.dataset.max);
  }

  outsideRange(value) {
    return (this.min() !== null && value < this.min()) || (this.max() !== null && value > this.max());
  }

  format(value) {
    if (value === null) return "";
    const { hour, minute, second } = parts(value);
    const base = `${pad2(hour)}:${pad2(minute)}`;
    return dataEnabled(this.el.dataset.showSeconds) ? `${base}:${pad2(second)}` : base;
  }

  display(value) {
    if (value === null) return this.el.dataset.placeholder;
    const { hour, minute, second } = parts(value);
    if (!dataEnabled(this.el.dataset.twelveHours)) return this.format(value);
    const displayHour = pad2(hour % 12 || 12);
    const base = `${displayHour}:${pad2(minute)}`;
    const suffix = hour < 12 ? "AM" : "PM";
    return `${dataEnabled(this.el.dataset.showSeconds) ? `${base}:${pad2(second)}` : base} ${suffix}`;
  }

  onClick(event) {
    const clear = event.target.closest("[data-part='clear']");
    if (clear && this.el.contains(clear)) {
      event.preventDefault();
      this.setValue(null, true);
      this.setOpen(false);
      this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
      return;
    }

    const trigger = event.target.closest("[data-part='trigger']");
    if (trigger && this.el.contains(trigger) && !trigger.disabled) {
      event.preventDefault();
      this.setOpen(!this.open);
      return;
    }

    const option = event.target.closest("[data-part='option']");
    if (option && this.el.contains(option) && !option.disabled && !this.disabled()) {
      event.preventDefault();
      this.selectOption(option);
    }
  }

  selectOption(option) {
    let value = this.value ?? 0;
    const { hour, minute, second } = parts(value);
    const selected = Number(option.dataset.value);
    if (option.dataset.unit === "hour") {
      const periodOffset = dataEnabled(this.el.dataset.twelveHours) && hour >= 12 ? 12 : 0;
      value = (selected + periodOffset) * 3600 + minute * 60 + second;
    }
    if (option.dataset.unit === "minute") value = hour * 3600 + selected * 60 + second;
    if (option.dataset.unit === "second") value = hour * 3600 + minute * 60 + selected;
    if (option.dataset.unit === "period") value = (hour % 12 + selected * 12) * 3600 + minute * 60 + second;
    if (!this.outsideRange(value)) this.setValue(value, true);
    this.render();
  }

  setValue(value, emit = false) {
    this.value = value;
    const formatted = this.format(value);
    const input = this.el.querySelector("[data-part='input']");
    if (input) input.value = formatted;
    this.render();

    if (emit) {
      input?.dispatchEvent(new Event("change", { bubbles: true }));
      const event = this.el.dataset.onChange;
      if (event) this.hook.pushEvent(event, { value: formatted || null });
    }
  }

  render() {
    const value = this.el.querySelector("[data-part='value']");
    if (value) {
      value.textContent = this.display(this.value);
      value.dataset.placeholderActive = String(this.value === null);
    }
    const input = this.el.querySelector("[data-part='input']");
    if (input) input.value = this.format(this.value);
    const clear = this.el.querySelector("[data-part='clear']");
    if (clear) clear.hidden = this.value === null || this.disabled();
    this.renderOptions();
  }

  renderOptions() {
    const current = parts(this.value ?? 0);
    for (const option of this.el.querySelectorAll("[data-part='option']")) {
      const selected = Number(option.dataset.value);
      let hour = current.hour;
      if (option.dataset.unit === "hour") {
        hour = selected + (dataEnabled(this.el.dataset.twelveHours) && current.hour >= 12 ? 12 : 0);
      }
      if (option.dataset.unit === "period") hour = current.hour % 12 + selected * 12;
      const minute = option.dataset.unit === "minute" ? selected : current.minute;
      const second = option.dataset.unit === "second" ? selected : current.second;
      const candidate = hour * 3600 + minute * 60 + second;
      option.disabled = this.disabled() || this.outsideRange(candidate);
      option.hidden = dataEnabled(this.el.dataset.hideDisabledOptions) && this.outsideRange(candidate);
      const isSelected =
        this.value !== null &&
        ((option.dataset.unit === "hour" &&
          (dataEnabled(this.el.dataset.twelveHours) ? current.hour % 12 : current.hour) === selected) ||
          (option.dataset.unit === "minute" && current.minute === selected) ||
          (option.dataset.unit === "second" && current.second === selected) ||
          (option.dataset.unit === "period" && Math.floor(current.hour / 12) === selected));
      option.setAttribute("aria-selected", String(isSelected));
      option.tabIndex = isSelected ? 0 : -1;
    }
  }

  syncDisabled() {
    const trigger = this.el.querySelector("[data-part='trigger']");
    if (trigger) trigger.disabled = this.disabled();
    if (this.disabled() && this.open) this.setOpen(false);
  }

  setOpen(open) {
    if (this.disabled() && open) return;
    this.open = open;
    const panel = this.el.querySelector("[data-part='positioner']");
    if (panel) panel.hidden = !open;
    this.el.querySelector("[data-part='trigger']")?.setAttribute("aria-expanded", String(open));
    if (open) this.scrollSelected();
  }

  scrollSelected() {
    for (const option of this.el.querySelectorAll("[data-part='option'][aria-selected='true']")) {
      if (typeof option.scrollIntoView === "function") option.scrollIntoView({ block: "nearest" });
    }
  }

  moveOption(option, direction) {
    const options = Array.from(option.closest("[data-part='column']").querySelectorAll("[data-part='option']"))
      .filter((item) => !item.disabled && !item.hidden);
    const index = options.indexOf(option);
    const next = options[Math.max(0, Math.min(options.length - 1, index + direction))];
    next?.focus({ preventScroll: true });
    next?.click();
  }

  onKeydown(event) {
    const trigger = event.target.closest("[data-part='trigger']");
    if (trigger && event.key === "ArrowDown") {
      event.preventDefault();
      this.setOpen(true);
      this.el.querySelector("[data-part='option'][aria-selected='true']")?.focus({ preventScroll: true });
      return;
    }

    const option = event.target.closest("[data-part='option']");
    if (!option) return;

    if (event.key === "Escape") {
      event.preventDefault();
      this.setOpen(false);
      this.el.querySelector("[data-part='trigger']")?.focus({ preventScroll: true });
    } else if (event.key === "ArrowUp") {
      event.preventDefault();
      this.moveOption(option, -1);
    } else if (event.key === "ArrowDown") {
      event.preventDefault();
      this.moveOption(option, 1);
    } else if (event.key === "Home" || event.key === "End") {
      event.preventDefault();
      const options = Array.from(option.closest("[data-part='column']").querySelectorAll("[data-part='option']"))
        .filter((item) => !item.disabled && !item.hidden);
      const next = event.key === "Home" ? options[0] : options[options.length - 1];
      next?.focus({ preventScroll: true });
      next?.click();
    } else if (event.key === "ArrowLeft" || event.key === "ArrowRight") {
      event.preventDefault();
      const columns = Array.from(this.el.querySelectorAll("[data-part='column']"));
      const index = columns.indexOf(option.closest("[data-part='column']"));
      const column = columns[index + (event.key === "ArrowRight" ? 1 : -1)];
      const next = column?.querySelector("[data-part='option'][aria-selected='true']") || column?.querySelector("[data-part='option']:not(:disabled)");
      next?.focus({ preventScroll: true });
    }
  }
}

export default {
  mounted() {
    this.timePicker = new TimePicker(this.el, this);
    this.timePicker.init();
  },

  updated() {
    this.timePicker.update();
  },

  destroyed() {
    this.timePicker.destroy();
    delete this.timePicker;
  },
};
