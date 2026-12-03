import { Component } from "./component.js";

class Avatar extends Component {
  init() {
    this.listen(this.el, "click", (event) => {
      const trigger = event.target.closest("[data-part='trigger']");
      if (!trigger || !this.el.contains(trigger) || trigger.disabled) return;
      const eventName = this.el.dataset.onClick;
      if (eventName) this.hook.pushEvent(eventName, { id: this.el.id });
    });
    this.listen(this.el, "error", (event) => {
      if (!event.target.matches(".ar-avatar-image [data-part='source']")) return;
      this.el.dataset.state = "error";
      const eventName = this.el.dataset.onError;
      if (eventName) this.hook.pushEvent(eventName, { src: event.target.currentSrc || event.target.src });
    }, { capture: true });
    this.listen(this.el, "load", (event) => {
      if (event.target.matches(".ar-avatar-image [data-part='source']")) this.el.dataset.state = "loaded";
    }, { capture: true });

    if (globalThis.ResizeObserver) {
      this.resizeObserver = new ResizeObserver(() => this.fitText());
      this.resizeObserver.observe(this.el);
    } else {
      this.listen(window, "resize", () => this.fitText());
    }

    this.syncState();
    this.fitText();
  }

  update() {
    this.syncState();
    this.fitText();
  }

  syncState() {
    const image = this.el.querySelector(".ar-avatar-image");
    this.el.dataset.state = image?.dataset.state || "fallback";
  }

  fitText() {
    const enabled = this.el.dataset.autoFixFontSize !== "false";
    const available = Math.max(0, (this.el.clientWidth || Number(this.el.dataset.size) || 40) - 8);

    for (const text of this.el.querySelectorAll("[data-part='text']")) {
      if (!enabled) {
        text.style.removeProperty("transform");
        continue;
      }
      const width = text.scrollWidth || text.offsetWidth;
      const scale = width > 0 ? Math.min(1, available / width) : 1;
      text.style.transform = `translate(-50%, -50%) scale(${scale})`;
    }
  }

  destroy() {
    this.resizeObserver?.disconnect();
    super.destroy();
  }
}

export default {
  mounted() {
    this.avatar = new Avatar(this.el, this);
    this.avatar.init();
  },

  updated() {
    this.avatar.update();
  },

  destroyed() {
    this.avatar.destroy();
    delete this.avatar;
  },
};
