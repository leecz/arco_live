import { Component } from "./component.js";

function dataEnabled(value) {
  return value === "" || value === "true";
}

class Tag extends Component {
  init() {
    this.visible = this.el.dataset.visible !== "false";
    this.checked = dataEnabled(this.el.dataset.checked);
    this.serverVisible = this.el.dataset.visible;
    this.serverChecked = this.el.dataset.checked;

    this.listen(this.el, "click", (event) => {
      const close = event.target.closest("[data-part='close']");
      if (close && this.el.contains(close)) {
        event.preventDefault();
        event.stopPropagation();
        this.close();
        return;
      }

      if (dataEnabled(this.el.dataset.checkable)) this.toggle();
    });

    this.listen(this.el, "keydown", (event) => {
      if (!dataEnabled(this.el.dataset.checkable) || this.disabled()) return;
      if (event.key === "Enter") {
        event.preventDefault();
        this.toggle();
      } else if (event.key === " ") {
        event.preventDefault();
      }
    });

    this.listen(this.el, "keyup", (event) => {
      if (event.key === " " && dataEnabled(this.el.dataset.checkable) && !this.disabled()) {
        event.preventDefault();
        this.toggle();
      }
    });

    this.render();
  }

  update() {
    const visible = this.el.dataset.visible;
    const checked = this.el.dataset.checked;

    if (visible !== this.serverVisible) {
      this.visible = visible !== "false";
      this.serverVisible = visible;
    }
    if (checked !== this.serverChecked) {
      this.checked = dataEnabled(checked);
      this.serverChecked = checked;
    }

    this.render();
  }

  disabled() {
    return dataEnabled(this.el.dataset.disabled);
  }

  close() {
    if (this.disabled()) return;
    this.visible = false;
    this.render();

    const event = this.el.dataset.onClose;
    if (event) this.hook.pushEvent(event, {});
  }

  toggle() {
    if (this.disabled()) return;
    this.checked = !this.checked;
    this.render();

    const event = this.el.dataset.onCheck;
    if (event) this.hook.pushEvent(event, { checked: this.checked });
  }

  render() {
    this.el.hidden = !this.visible;
    this.el.dataset.visible = String(this.visible);
    this.el.dataset.checked = String(this.checked);
    if (dataEnabled(this.el.dataset.checkable)) {
      this.el.setAttribute("aria-pressed", String(this.checked));
      this.el.setAttribute("aria-disabled", String(this.disabled()));
    }
  }
}

export default {
  mounted() {
    this.tag = new Tag(this.el, this);
    this.tag.init();
  },
  updated() {
    this.tag.update();
  },
  destroyed() {
    this.tag.destroy();
    delete this.tag;
  },
};
