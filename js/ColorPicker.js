import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

function clamp(value, min = 0, max = 1) {
  return Math.min(max, Math.max(min, value));
}

function parseChannel(value, scale) {
  const text = String(value).trim();
  return text.endsWith("%") ? (Number.parseFloat(text) / 100) * scale : Number.parseFloat(text);
}

export function hsvToRgb({ h, s, v }) {
  h = ((h % 360) + 360) % 360;
  s = clamp(s);
  v = clamp(v);
  const c = v * s;
  const x = c * (1 - Math.abs(((h / 60) % 2) - 1));
  const m = v - c;
  const [r, g, b] = [
    [c, x, 0],
    [x, c, 0],
    [0, c, x],
    [0, x, c],
    [x, 0, c],
    [c, 0, x],
  ][Math.min(5, Math.floor(h / 60))];
  return { r: Math.round((r + m) * 255), g: Math.round((g + m) * 255), b: Math.round((b + m) * 255) };
}

export function rgbToHsv({ r, g, b }) {
  r = clamp(r, 0, 255) / 255;
  g = clamp(g, 0, 255) / 255;
  b = clamp(b, 0, 255) / 255;
  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const delta = max - min;
  let h = 0;
  if (delta !== 0) {
    if (max === r) h = 60 * (((g - b) / delta) % 6);
    else if (max === g) h = 60 * ((b - r) / delta + 2);
    else h = 60 * ((r - g) / delta + 4);
  }
  return { h: (h + 360) % 360, s: max === 0 ? 0 : delta / max, v: max };
}

export function parseColor(value) {
  const text = String(value || "").trim();
  const hex = text.match(/^#?([\da-f]{3,4}|[\da-f]{6}|[\da-f]{8})$/i);
  if (hex) {
    let digits = hex[1];
    if (digits.length <= 4) digits = Array.from(digits, (char) => char + char).join("");
    const rgb = {
      r: Number.parseInt(digits.slice(0, 2), 16),
      g: Number.parseInt(digits.slice(2, 4), 16),
      b: Number.parseInt(digits.slice(4, 6), 16),
    };
    return {
      ...rgbToHsv(rgb),
      a: digits.length === 8 ? Number.parseInt(digits.slice(6, 8), 16) / 255 : 1,
    };
  }

  const functional = text.match(/^(rgba?|hs[bv]a?)\((.*)\)$/i);
  if (!functional) return null;
  const parts = functional[2].trim().replace("/", ",").split(/[\s,]+/).filter(Boolean);
  if (![3, 4].includes(parts.length) || parts.some((part) => !Number.isFinite(Number.parseFloat(part)))) return null;
  const alpha = parts.length === 4 ? clamp(parseChannel(parts[3], 1)) : 1;
  const type = functional[1].toLowerCase();

  if (type.startsWith("rgb")) {
    return {
      ...rgbToHsv({
        r: clamp(parseChannel(parts[0], 255), 0, 255),
        g: clamp(parseChannel(parts[1], 255), 0, 255),
        b: clamp(parseChannel(parts[2], 255), 0, 255),
      }),
      a: alpha,
    };
  }

  return {
    h: ((Number.parseFloat(parts[0]) % 360) + 360) % 360,
    s: clamp(parseChannel(parts[1], 1)),
    v: clamp(parseChannel(parts[2], 1)),
    a: alpha,
  };
}

export function formatColor(color, format = "hex") {
  const rgb = hsvToRgb(color);
  const alpha = Number(clamp(color.a ?? 1).toFixed(2));
  if (format === "rgb") {
    return alpha < 1
      ? `rgba(${rgb.r}, ${rgb.g}, ${rgb.b}, ${alpha})`
      : `rgb(${rgb.r}, ${rgb.g}, ${rgb.b})`;
  }
  if (format === "hsb") {
    const h = Math.round(color.h);
    const s = Math.round(color.s * 100);
    const v = Math.round(color.v * 100);
    return alpha < 1 ? `hsba(${h}, ${s}%, ${v}%, ${alpha})` : `hsb(${h}, ${s}%, ${v}%)`;
  }
  const hex = [rgb.r, rgb.g, rgb.b].map((channel) => channel.toString(16).padStart(2, "0")).join("").toUpperCase();
  const alphaHex = alpha < 1 ? Math.round(alpha * 255).toString(16).padStart(2, "0").toUpperCase() : "";
  return `#${hex}${alphaHex}`;
}

function cssColor(color) {
  const { r, g, b } = hsvToRgb(color);
  return `rgba(${r}, ${g}, ${b}, ${Number((color.a ?? 1).toFixed(2))})`;
}

class ColorPicker extends Component {
  init() {
    this.trigger = this.el.querySelector("[data-part='trigger']");
    this.panel = this.el.querySelector("[data-part='panel']");
    this.palette = this.el.querySelector("[data-part='palette']");
    this.nativePopover =
      typeof this.panel?.showPopover === "function" && typeof this.panel?.hidePopover === "function";
    this.color = parseColor(this.el.dataset.value) || parseColor("#165DFF");
    this.format = this.el.dataset.format || "hex";
    this.serverValue = this.el.dataset.value || "";
    this.serverFormat = this.format;
    this.serverOpen = this.el.dataset.open || "false";
    this.open = dataEnabled(this.serverOpen);
    this.dragging = false;
    if (!dataEnabled(this.el.dataset.showAlpha)) this.color.a = 1;

    this.listen(this.el, "click", (event) => this.onClick(event));
    this.listen(this.el, "input", (event) => this.onInput(event));
    this.listen(this.el, "change", (event) => this.onChange(event));
    this.listen(this.palette, "pointerdown", (event) => this.startDrag(event));
    this.listen(this.palette, "pointermove", (event) => this.moveDrag(event));
    this.listen(this.palette, "pointerup", () => this.stopDrag());
    this.listen(this.palette, "pointercancel", () => this.stopDrag());
    this.listen(this.panel, "toggle", (event) => this.setOpenState(event.newState === "open"));
    this.listen(window, "resize", () => {
      if (this.open) this.positionPanel();
    });
    this.listen(document, "click", (event) => {
      if (!this.nativePopover && this.open && !this.el.contains(event.target)) this.setOpen(false);
    });
    this.listen(this.el, "keydown", (event) => {
      if (!this.nativePopover && event.key === "Escape" && this.open) {
        event.preventDefault();
        this.setOpen(false);
        this.trigger?.focus({ preventScroll: true });
      }
    });

    this.panel.hidden = this.nativePopover ? false : !this.open;
    this.render();
    if (this.open) {
      this.open = false;
      this.setOpen(true, false);
    }
  }

  update() {
    const value = this.el.dataset.value || "";
    const format = this.el.dataset.format || "hex";
    if (value !== this.serverValue) {
      this.serverValue = value;
      this.color = parseColor(value) || this.color;
      if (!dataEnabled(this.el.dataset.showAlpha)) this.color.a = 1;
    }
    if (format !== this.serverFormat) {
      this.serverFormat = format;
      this.format = format;
    }
    this.render();

    const open = this.el.dataset.open || "false";
    if (open !== this.serverOpen) {
      this.serverOpen = open;
      this.setOpen(dataEnabled(open), false);
    }
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  onClick(event) {
    const trigger = event.target.closest("[data-part='trigger']");
    if (trigger && this.el.contains(trigger) && !this.nativePopover) {
      event.preventDefault();
      if (!this.disabled()) this.setOpen(!this.open);
      return;
    }

    const preset = event.target.closest("[data-part='preset']");
    if (preset && this.el.contains(preset) && !this.disabled()) {
      event.preventDefault();
      const color = parseColor(preset.dataset.color);
      if (color) this.setColor(color);
    }
  }

  onInput(event) {
    const part = event.target.dataset.part;
    if (part === "text-input") {
      event.target.setCustomValidity("");
      return;
    }
    if (this.disabled()) return;

    if (part === "hue") this.color.h = Number(event.target.value);
    else if (part === "alpha") this.color.a = Number(event.target.value);
    else if (part === "saturation") this.color.s = Number(event.target.value) / 100;
    else if (part === "value") this.color.v = Number(event.target.value) / 100;
    else return;
    this.setColor(this.color);
  }

  onChange(event) {
    if (event.target.dataset.part === "format") {
      this.format = event.target.value;
      this.render();
      this.emitChange();
    }

    if (event.target.dataset.part === "text-input") {
      const color = parseColor(event.target.value);
      if (color) {
        event.target.setCustomValidity("");
        this.setColor(color);
      } else {
        event.target.setCustomValidity("请输入有效的颜色值");
        if (typeof event.target.reportValidity === "function") event.target.reportValidity();
      }
    }
  }

  setColor(color) {
    this.color = {
      h: ((color.h % 360) + 360) % 360,
      s: clamp(color.s),
      v: clamp(color.v),
      a: clamp(color.a ?? 1),
    };
    this.render();
    this.emitChange();
  }

  emitChange() {
    const event = this.el.dataset.onChange;
    if (event) {
      this.hook.pushEvent(event, {
        id: this.el.id,
        value: formatColor(this.color, this.format),
        format: this.format,
      });
    }
  }

  render() {
    const rgb = hsvToRgb(this.color);
    const css = cssColor(this.color);
    const formatted = formatColor(this.color, this.format);
    this.el.style.setProperty("--ar-color-value", css);
    const text = this.el.querySelector("[data-part='value-text']");
    if (text) text.textContent = formatted;
    const input = this.el.querySelector("[data-part='value-input']");
    if (input) input.value = formatted;
    const textInput = this.el.querySelector("[data-part='text-input']");
    if (textInput) textInput.value = formatted;
    const format = this.el.querySelector("[data-part='format']");
    if (format) format.value = this.format;

    const hue = hsvToRgb({ h: this.color.h, s: 1, v: 1 });
    this.palette.style.backgroundColor = `rgb(${hue.r}, ${hue.g}, ${hue.b})`;
    const thumb = this.el.querySelector("[data-part='palette-thumb']");
    thumb.style.left = `${this.color.s * 100}%`;
    thumb.style.top = `${(1 - this.color.v) * 100}%`;
    this.setRange("saturation", this.color.s * 100);
    this.setRange("value", this.color.v * 100);
    this.setRange("hue", this.color.h);
    this.setRange("alpha", this.color.a);

    for (const part of ["trigger-preview", "current-preview"]) {
      const preview = this.el.querySelector(`[data-part='${part}']`);
      if (preview) preview.style.backgroundColor = css;
    }
  }

  setRange(part, value) {
    const input = this.el.querySelector(`[data-part='${part}']`);
    if (input) input.value = String(value);
  }

  startDrag(event) {
    if (this.disabled() || event.button !== 0) return;
    event.preventDefault();
    this.dragging = true;
    this.palette.setPointerCapture?.(event.pointerId);
    this.el.querySelector("[data-part='saturation']")?.focus({ preventScroll: true });
    this.updatePalette(event);
  }

  moveDrag(event) {
    if (this.dragging) this.updatePalette(event);
  }

  stopDrag() {
    this.dragging = false;
  }

  updatePalette(event) {
    const rect = this.palette.getBoundingClientRect();
    if (!rect.width || !rect.height) return;
    this.color.s = clamp((event.clientX - rect.left) / rect.width);
    this.color.v = 1 - clamp((event.clientY - rect.top) / rect.height);
    this.setColor(this.color);
  }

  setOpen(open, emit = true) {
    if (this.open === open || this.disabled()) return;
    if (open) {
      this.panel.hidden = false;
      if (this.nativePopover && !this.panel.matches(":popover-open")) this.panel.showPopover();
    } else if (this.nativePopover && this.panel.matches(":popover-open")) {
      this.panel.hidePopover();
    }
    this.setOpenState(open, emit);
  }

  setOpenState(open, emit = true) {
    const changed = this.open !== open;
    this.open = open;
    this.el.dataset.state = open ? "open" : "closed";
    this.trigger?.setAttribute("aria-expanded", String(open));
    if (!this.nativePopover) this.panel.hidden = !open;
    if (open) this.positionPanel();
    if (changed && emit) {
      const event = this.el.dataset.onOpenChange;
      if (event) this.hook.pushEvent(event, { open });
    }
  }

  positionPanel() {
    if (!this.open) return;
    const rect = this.trigger.getBoundingClientRect();
    const width = this.panel.offsetWidth || 280;
    const height = this.panel.offsetHeight || 360;
    const left = Math.max(8, Math.min(rect.left, window.innerWidth - width - 8));
    const top = rect.bottom + 8 + height <= window.innerHeight
      ? rect.bottom + 8
      : Math.max(8, rect.top - height - 8);
    this.panel.style.left = `${left}px`;
    this.panel.style.top = `${top}px`;
  }

  destroy() {
    this.stopDrag();
    if (this.nativePopover && this.open) {
      this.open = false;
      if (this.panel.matches(":popover-open")) this.panel.hidePopover();
    }
    super.destroy();
  }
}

export default {
  mounted() {
    this.colorPicker = new ColorPicker(this.el, this);
    this.colorPicker.init();
  },

  updated() {
    this.colorPicker.update();
  },

  destroyed() {
    this.colorPicker.destroy();
    delete this.colorPicker;
  },
};
