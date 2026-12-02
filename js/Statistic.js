import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

function groupInteger(integer) {
  const sign = integer.startsWith("-") ? "-" : "";
  const digits = sign ? integer.slice(1) : integer;
  return sign + digits.replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

class Statistic extends Component {
  init() {
    this.frame = null;
    this.animation = null;
    this.current = Number(this.el.dataset.value || 0);
    this.serverValue = this.el.dataset.value || "";
    this.serverConfig = this.configKey();
    this.motion = window.matchMedia("(prefers-reduced-motion: reduce)");
    this.listen(this.motion, "change", () => {
      if (this.motion.matches) this.showFinal();
    });
    this.sync(true);
  }

  update() {
    this.sync(false);
  }

  configKey() {
    return [
      this.el.dataset.countUp,
      this.el.dataset.countFrom,
      this.el.dataset.countDuration,
      this.el.dataset.precision,
      this.el.dataset.groupSeparator,
    ].join("|");
  }

  sync(initial) {
    const value = this.el.dataset.value || "";
    const valueChanged = value !== this.serverValue;
    const configChanged = this.configKey() !== this.serverConfig;
    this.serverValue = value;
    this.serverConfig = this.configKey();

    if (!initial && !valueChanged && !configChanged) return;

    const target = Number(value);
    const shouldAnimate =
      dataEnabled(this.el.dataset.countUp) &&
      this.el.dataset.value !== undefined &&
      Number.isFinite(target) &&
      !this.motion.matches &&
      Number(this.el.dataset.countDuration) > 0 &&
      this.number();

    if (!shouldAnimate) {
      this.showFinal();
      return;
    }

    const from = initial ? Number(this.el.dataset.countFrom || 0) : this.current;
    this.animate(from, target);
  }

  number() {
    return this.el.querySelector("[data-part='number']");
  }

  animate(from, to) {
    this.cancelFrame();
    if (from === to) {
      this.showFinal();
      return;
    }

    this.current = from;
    this.animation = {
      from,
      to,
      duration: Number(this.el.dataset.countDuration),
      startedAt: null,
    };
    this.el.dataset.state = "counting";
    this.renderNumber(from);
    this.frame = requestAnimationFrame((timestamp) => this.step(timestamp));
  }

  step(timestamp) {
    if (!this.animation) return;
    const animation = this.animation;
    if (animation.startedAt === null) animation.startedAt = timestamp;
    const progress = Math.min(1, (timestamp - animation.startedAt) / animation.duration);
    const eased = 1 - Math.pow(1 - progress, 4);
    this.current = animation.from + (animation.to - animation.from) * eased;
    this.renderNumber(this.current);

    if (progress < 1) {
      this.frame = requestAnimationFrame((nextTimestamp) => this.step(nextTimestamp));
    } else {
      this.animation = null;
      this.frame = null;
      this.showFinal();
    }
  }

  renderNumber(value) {
    if (!this.number()) return;
    const precision = Number(this.el.dataset.precision || 0);
    const [integer, decimal = ""] = value.toFixed(precision).split(".");
    this.renderParts(
      dataEnabled(this.el.dataset.groupSeparator) ? groupInteger(integer) : integer,
      decimal,
    );
  }

  showFinal() {
    this.cancelFrame();
    const integer = this.el.dataset.integer || "";
    const decimal = this.el.dataset.decimal || "";
    this.current = Number(this.el.dataset.value || 0);
    this.renderParts(integer, decimal);
    this.el.dataset.state = "idle";
  }

  renderParts(integer, decimal) {
    const integerElement = this.el.querySelector("[data-part='integer']");
    const decimalElement = this.el.querySelector("[data-part='decimal']");
    if (integerElement) integerElement.textContent = integer;
    if (decimalElement) {
      decimalElement.textContent = decimal ? `.${decimal}` : "";
      decimalElement.hidden = !decimal;
    }
  }

  cancelFrame() {
    if (this.frame !== null) cancelAnimationFrame(this.frame);
    this.frame = null;
    this.animation = null;
  }

  destroy() {
    this.cancelFrame();
    super.destroy();
  }
}

export default {
  mounted() {
    this.statistic = new Statistic(this.el, this);
    this.statistic.init();
  },

  updated() {
    this.statistic.update();
  },

  destroyed() {
    this.statistic.destroy();
    delete this.statistic;
  },
};
