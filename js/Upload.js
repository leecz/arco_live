import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Upload extends Component {
  init() {
    this.dragDepth = 0;

    this.listen(this.el, "click", (event) => {
      const trigger = event.target.closest("[data-part='upload-trigger']");
      if (!trigger || !this.el.contains(trigger) || this.disabled()) return;
      event.preventDefault();
      this.input()?.click();
    });

    this.listen(this.el, "dragenter", (event) => {
      if (!this.dropzone(event) || this.disabled()) return;
      event.preventDefault();
      this.dragDepth += 1;
      this.el.dataset.dragging = "true";
    });

    this.listen(this.el, "dragover", (event) => {
      if (!this.dropzone(event) || this.disabled()) return;
      event.preventDefault();
      if (event.dataTransfer) event.dataTransfer.dropEffect = "copy";
      this.el.dataset.dragging = "true";
    });

    this.listen(this.el, "dragleave", (event) => {
      if (!this.dropzone(event)) return;
      this.dragDepth = Math.max(0, this.dragDepth - 1);
      if (this.dragDepth === 0) this.el.dataset.dragging = "false";
    });

    this.listen(this.el, "drop", (event) => {
      if (!this.dropzone(event)) return;
      this.resetDragging();
    });

    this.listen(this.el, "dragend", () => this.resetDragging());
  }

  update() {
    if (this.disabled()) this.resetDragging();
  }

  input() {
    return this.el.querySelector("input[type='file']");
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled) || this.input()?.disabled;
  }

  dropzone(event) {
    const dropzone = event.target.closest("[data-part-dropzone]");
    return dropzone && this.el.contains(dropzone) ? dropzone : null;
  }

  resetDragging() {
    this.dragDepth = 0;
    this.el.dataset.dragging = "false";
  }

  destroy() {
    this.resetDragging();
    super.destroy();
  }
}

export default {
  mounted() {
    this.upload = new Upload(this.el, this);
    this.upload.init();
  },

  updated() {
    this.upload.update();
  },

  destroyed() {
    this.upload.destroy();
    delete this.upload;
  },
};
