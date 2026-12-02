import { Component } from "./component.js";

const SCALES = [0.25, 0.5, 0.75, 1, 1.25, 1.5, 2, 3, 4, 5];

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Image extends Component {
  init() {
    this.source = this.el.querySelector("[data-part='source']");
    this.trigger = this.el.querySelector("[data-part='open']");
    this.dialog = this.el.querySelector("dialog");
    this.previewImage = this.el.querySelector("[data-part='preview-image']");
    this.state = "loading";
    this.sourceSrc = this.el.dataset.src;
    this.open = this.dialog ? dataEnabled(this.dialog.dataset.open) : false;
    this.serverOpen = this.dialog?.dataset.open || "false";
    this.scale = 1;
    this.rotation = 0;

    if (this.source) {
      this.listen(this.source, "load", () => this.setState("loaded"));
      this.listen(this.source, "error", () => this.setState("error"));
      this.syncSource();
    }

    this.listen(this.el, "click", (event) => this.onClick(event));
    this.listen(this.el, "keydown", (event) => {
      if (event.target.closest("[data-part='open']") && event.key === " ") {
        event.preventDefault();
      }
    });

    if (this.dialog) {
      this.listen(this.dialog, "cancel", (event) => {
        if (!dataEnabled(this.dialog.dataset.closeOnEsc)) event.preventDefault();
      });
      this.listen(this.dialog, "close", () => this.finishClose());
      this.listen(this.dialog, "wheel", (event) => {
        if (!this.open || !event.target.closest("[data-part='preview-image']")) return;
        event.preventDefault();
        this.zoom(event.deltaY < 0 ? 1 : -1);
      }, { passive: false });
      if (this.open) this.present();
    }
  }

  update() {
    if (this.el.dataset.src !== this.sourceSrc) {
      this.sourceSrc = this.el.dataset.src;
      this.setState("loading");
      this.syncSource();
    }

    if (this.dialog) {
      const open = this.dialog.dataset.open || "false";
      if (open !== this.serverOpen) {
        this.serverOpen = open;
        if (dataEnabled(open)) this.show();
        else this.hide();
      }
    }
  }

  syncSource() {
    if (this.source.complete) {
      this.setState(this.source.naturalWidth > 0 ? "loaded" : "error");
    }
  }

  setState(state) {
    this.state = state;
    this.el.dataset.state = state;
    if (this.trigger) this.trigger.disabled = state !== "loaded";
  }

  onClick(event) {
    if (event.target.closest("[data-part='open']")) {
      event.preventDefault();
      if (this.state === "loaded") this.show();
      return;
    }

    if (event.target.closest("[data-part='close']")) {
      event.preventDefault();
      this.hide();
      return;
    }

    const tool = event.target.closest("[data-part='zoom-in'], [data-part='zoom-out'], [data-part='rotate-left'], [data-part='rotate-right'], [data-part='reset']");
    if (tool && this.dialog?.contains(tool)) {
      event.preventDefault();
      if (tool.dataset.part === "zoom-in") this.zoom(1);
      if (tool.dataset.part === "zoom-out") this.zoom(-1);
      if (tool.dataset.part === "rotate-left") this.rotate(-1);
      if (tool.dataset.part === "rotate-right") this.rotate(1);
      if (tool.dataset.part === "reset") this.resetTransform();
      return;
    }

    if (
      event.target.matches("[data-part='preview-stage']") &&
      dataEnabled(this.dialog?.dataset.closeOnMaskClick)
    ) {
      this.hide();
    }
  }

  show() {
    if (!this.dialog || this.open) return;
    this.open = true;
    this.resetTransform();
    this.present();
    this.emitOpen(true);
  }

  present() {
    if (typeof this.dialog.showModal === "function") {
      if (!this.dialog.open) this.dialog.showModal();
    } else {
      this.dialog.setAttribute("open", "");
      this.dialog.querySelector("[data-part='close']")?.focus({ preventScroll: true });
    }
  }

  hide() {
    if (!this.dialog || !this.open) return;
    if (typeof this.dialog.close === "function") {
      this.dialog.close();
    } else {
      this.dialog.removeAttribute("open");
      this.finishClose();
    }
  }

  finishClose() {
    const changed = this.open;
    this.open = false;
    if (changed) this.emitOpen(false);
  }

  emitOpen(open) {
    const event = this.dialog?.dataset.onPreviewChange;
    if (event) this.hook.pushEvent(event, { open });
  }

  zoom(direction) {
    const current = SCALES.indexOf(this.scale);
    let index;
    if (current >= 0) {
      index = current + direction;
    } else if (direction > 0) {
      index = SCALES.findIndex((scale) => scale > this.scale);
    } else {
      index = SCALES.findLastIndex((scale) => scale < this.scale);
    }
    if (index < 0 || index >= SCALES.length) return;
    this.scale = SCALES[index];
    this.renderTransform();
  }

  rotate(direction) {
    this.rotation = (this.rotation + direction * 90 + 360) % 360;
    this.renderTransform();
  }

  resetTransform() {
    this.scale = 1;
    this.rotation = 0;
    this.renderTransform();
  }

  renderTransform() {
    if (this.previewImage) {
      this.previewImage.style.transform = `scale(${this.scale}) rotate(${this.rotation}deg)`;
    }
    const output = this.dialog?.querySelector("[data-part='scale']");
    if (output) output.value = `${Math.round(this.scale * 100)}%`;
    const zoomIn = this.dialog?.querySelector("[data-part='zoom-in']");
    const zoomOut = this.dialog?.querySelector("[data-part='zoom-out']");
    if (zoomIn) zoomIn.disabled = this.scale >= SCALES[SCALES.length - 1];
    if (zoomOut) zoomOut.disabled = this.scale <= SCALES[0];
  }

  destroy() {
    if (this.dialog?.open) {
      this.open = false;
      if (typeof this.dialog.close === "function") this.dialog.close();
    }
    super.destroy();
  }
}

export default {
  mounted() {
    this.image = new Image(this.el, this);
    this.image.init();
  },

  updated() {
    this.image.update();
  },

  destroyed() {
    this.image.destroy();
    delete this.image;
  },
};
