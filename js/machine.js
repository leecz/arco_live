export function createMachineHook(Component) {
  return {
    mounted() {
      this.component = new Component(this.el, this);
      this.component.init();
    },

    updated() {
      this.component.update();
    },

    destroyed() {
      this.component.destroy();
      delete this.component;
    },
  };
}
