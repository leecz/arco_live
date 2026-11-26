import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Pagination extends Component {
  init() {
    this.current = Number(this.el.dataset.current || 0);
    this.pageSize = Number(this.el.dataset.pageSize || 10);
    this.serverCurrent = this.el.dataset.current || "";
    this.serverPageSize = this.el.dataset.pageSize || "";

    this.listen(this.el, "click", (event) => {
      const control = event.target.closest("[data-part='page'], [data-part='jump'], [data-part='previous'], [data-part='next']");
      if (!control || !this.el.contains(control) || control.disabled || this.disabled()) return;

      let page;
      if (control.dataset.part === "previous") page = this.current - 1;
      else if (control.dataset.part === "next") page = this.current + 1;
      else page = Number(control.dataset.page);

      this.setCurrent(page, true);
    });

    this.listen(this.el, "change", (event) => {
      const select = event.target.closest("[data-part='hidden-select']");
      const container = event.target.closest("[data-part='page-size-container']");
      if (select && container && this.el.contains(container) && !this.disabled()) {
        this.setPageSize(Number(select.value));
      }
    });

    this.listen(this.el, "keydown", (event) => {
      const input = event.target.closest("[data-part='jumper']");
      if (!input || !this.el.contains(input) || event.key !== "Enter" || event.isComposing) return;
      event.preventDefault();
      this.jump(input);
    });

    this.listen(this.el, "focusout", (event) => {
      const input = event.target.closest("[data-part='jumper']");
      if (input && this.el.contains(input)) this.jump(input);
    });

    this.render();
  }

  update() {
    const current = this.el.dataset.current || "";
    const pageSize = this.el.dataset.pageSize || "";

    if (current !== this.serverCurrent) {
      this.current = Number(current || 0);
      this.serverCurrent = current;
    }

    if (pageSize !== this.serverPageSize) {
      this.pageSize = Number(pageSize || 10);
      this.serverPageSize = pageSize;
    }

    this.render();
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  pageCount() {
    return Math.ceil(Number(this.el.dataset.total || 0) / this.pageSize);
  }

  clamp(page) {
    const count = this.pageCount();
    if (count <= 0 || !Number.isFinite(page)) return 0;
    return Math.min(Math.max(Math.trunc(page), 1), count);
  }

  setCurrent(page, emit = false) {
    const next = this.clamp(page);
    const changed = next !== this.current;
    this.current = next;
    this.render();

    if (emit && changed) this.emitChange();
  }

  setPageSize(pageSize) {
    if (!Number.isInteger(pageSize) || pageSize <= 0 || pageSize === this.pageSize) return;
    this.pageSize = pageSize;
    this.current = dataEnabled(this.el.dataset.resetCurrent) ? 1 : this.clamp(this.current);
    this.render();

    const pageSizeEvent = this.el.dataset.onPageSizeChange;
    if (pageSizeEvent) {
      this.hook.pushEvent(pageSizeEvent, { page_size: this.pageSize, current: this.current });
    }
    this.emitChange();
  }

  emitChange() {
    const eventName = this.el.dataset.onChange;
    if (eventName) {
      this.hook.pushEvent(eventName, { current: this.current, page_size: this.pageSize });
    }
  }

  jump(input) {
    if (input.disabled || this.disabled()) return;
    const simple = input.dataset.simple === "true";
    const value = input.value.trim();
    const page = /^\d+$/.test(value) ? Number(value) : this.current;
    this.setCurrent(page, true);
    input.value = simple ? String(this.current) : "";
  }

  render() {
    const count = this.pageCount();
    this.current = this.clamp(this.current);
    const disabled = this.disabled();

    for (const button of this.el.querySelectorAll("[data-part='page']")) {
      const active = Number(button.dataset.page) === this.current;
      button.toggleAttribute("data-active", active);
      button.disabled = disabled;
      if (active) button.setAttribute("aria-current", "page");
      else button.removeAttribute("aria-current");
    }

    const previous = this.el.querySelector("[data-part='previous']");
    if (previous) {
      previous.dataset.page = String(Math.max(this.current - 1, 1));
      previous.disabled = disabled || count === 0 || this.current <= 1;
    }

    const next = this.el.querySelector("[data-part='next']");
    if (next) {
      next.dataset.page = String(Math.min(this.current + 1, count));
      next.disabled = disabled || count === 0 || this.current >= count;
    }

    for (const button of this.el.querySelectorAll("[data-part='jump']")) {
      const jump = Number(button.dataset.jump || 1);
      const direction = button.dataset.direction === "previous" ? -1 : 1;
      button.dataset.page = String(this.clamp(this.current + direction * jump));
      button.disabled = disabled;
    }

    const pageCount = this.el.querySelector("[data-part='page-count']");
    if (pageCount) pageCount.textContent = String(count);
    const simpleCurrent = this.el.querySelector("[data-part='simple-current']");
    if (simpleCurrent) simpleCurrent.textContent = String(this.current);

    for (const input of this.el.querySelectorAll("[data-part='jumper']")) {
      input.disabled = disabled || count === 0;
      if (input.dataset.simple === "true" && document.activeElement !== input) {
        input.value = String(this.current);
      }
    }

    const container = this.el.querySelector("[data-part='page-size-container']");
    const select = container?.querySelector("[data-part='hidden-select']");
    if (select) {
      select.value = String(this.pageSize);
      select.disabled = disabled;
    }
    const trigger = container?.querySelector("[data-part='trigger']");
    if (trigger) trigger.disabled = disabled;
  }
}

export default {
  mounted() {
    this.pagination = new Pagination(this.el, this);
    this.pagination.init();
  },

  updated() {
    this.pagination.update();
  },

  destroyed() {
    this.pagination.destroy();
    delete this.pagination;
  },
};
