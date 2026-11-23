export class Component {
  constructor(el, hook = {}) {
    if (!el) throw new Error("ArcoLive component root element is required");

    this.el = el;
    this.hook = hook;
    this.abortController = new AbortController();
  }

  init() {}

  update() {}

  destroy() {
    this.abortController.abort();
  }

  listen(target, type, listener, options = {}) {
    target.addEventListener(type, listener, {
      ...options,
      signal: this.abortController.signal,
    });
  }
}
