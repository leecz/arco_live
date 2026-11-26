// @vitest-environment happy-dom
import { afterEach, describe, expect, it, vi } from "vitest";
import PaginationHook from "../../js/Pagination.js";

let hook;

function mount({ current = 2, pageSize = 10, total = 100, disabled = false, simple = false, reset = true } = {}) {
  document.body.innerHTML = `<nav id="results" data-current="${current}" data-page-size="${pageSize}" data-total="${total}" data-disabled="${disabled}" data-reset-current="${reset}" data-on-change="change" data-on-page-size-change="resize">
    <button type="button" data-part="previous">Previous</button>
    ${simple ? `<input data-part="jumper" data-simple="true" value="${current}"><span data-part="page-count"></span>` : `
      <button type="button" data-part="page" data-page="1">1</button>
      <button type="button" data-part="page" data-page="2">2</button>
      <button type="button" data-part="page" data-page="3">3</button>
      <button type="button" data-part="jump" data-direction="next" data-jump="5" data-page="7">More</button>
      <button type="button" data-part="page" data-page="10">10</button>
    `}
    <button type="button" data-part="next">Next</button>
    <div data-part="page-size-container"><select data-part="hidden-select"><option value="10">10</option><option value="20">20</option><option value="50">50</option></select><button type="button" data-part="trigger"></button></div>
    ${simple ? "" : '<input data-part="jumper" data-simple="false">'}
  </nav>`;
  const el = document.getElementById("results");
  hook = { ...PaginationHook, el, pushEvent: vi.fn() };
  hook.mounted();
  return hook;
}

const part = (name) => hook.el.querySelector(`[data-part="${name}"]`);
const page = (number) => hook.el.querySelector(`[data-part="page"][data-page="${number}"]`);
const jumper = () => part("jumper");
const pageSize = () => part("hidden-select");
const enter = (input, isComposing = false) => input.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true, cancelable: true, isComposing }));
const focusout = (input) => input.dispatchEvent(new Event("focusout", { bubbles: true }));

afterEach(() => {
  if (hook?.pagination) hook.destroyed();
  hook = undefined;
  document.body.innerHTML = "";
});

describe("ArcoLivePagination", () => {
  it("marks the current page and updates previous/next state", () => {
    mount();
    expect(page("2").getAttribute("aria-current")).toBe("page");
    expect(page("2").hasAttribute("data-active")).toBe(true);
    expect(part("previous").disabled).toBe(false);
    expect(part("next").disabled).toBe(false);
  });

  it("selects pages, steps, and multi-page jumps with events", () => {
    mount();
    page("3").click();
    expect(page("3").getAttribute("aria-current")).toBe("page");
    expect(page("2").hasAttribute("data-active")).toBe(false);
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 3, page_size: 10 });

    part("previous").click();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 2, page_size: 10 });
    part("next").click();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 3, page_size: 10 });
    part("jump").click();
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 8, page_size: 10 });
  });

  it("does not emit for the current page or beyond either boundary", () => {
    mount({ current: 1 });
    expect(part("previous").disabled).toBe(true);
    page("1").click();
    part("previous").dispatchEvent(new MouseEvent("click", { bubbles: true }));
    expect(hook.pushEvent).not.toHaveBeenCalled();

    hook.el.dataset.current = "10";
    hook.updated();
    expect(part("next").disabled).toBe(true);
    part("next").dispatchEvent(new MouseEvent("click", { bubbles: true }));
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });

  it("jumps on Enter and blur, clamps values, and clears the standard input", () => {
    mount();
    jumper().value = "12";
    enter(jumper());
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 10, page_size: 10 });
    expect(jumper().value).toBe("");

    jumper().value = "4";
    focusout(jumper());
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 4, page_size: 10 });
    expect(jumper().value).toBe("");

    jumper().value = "invalid";
    focusout(jumper());
    expect(hook.pushEvent).toHaveBeenCalledTimes(2);
    expect(jumper().value).toBe("");
  });

  it("does not commit Enter during IME composition", () => {
    mount();
    jumper().value = "5";
    enter(jumper(), true);
    expect(hook.pushEvent).not.toHaveBeenCalled();
    expect(jumper().value).toBe("5");
  });

  it("keeps the simple jumper synchronized and clamps to a changing total", () => {
    mount({ simple: true, total: 95 });
    jumper().value = "20";
    enter(jumper());
    expect(hook.pushEvent).toHaveBeenLastCalledWith("change", { current: 10, page_size: 10 });
    expect(jumper().value).toBe("10");
    expect(part("page-count").textContent).toBe("10");

    jumper().blur();
    hook.el.dataset.total = "45";
    hook.updated();
    expect(jumper().value).toBe("5");
    expect(part("page-count").textContent).toBe("5");
  });

  it("changes page size, resets current, and emits both events", () => {
    mount({ current: 6 });
    pageSize().value = "20";
    pageSize().dispatchEvent(new Event("change", { bubbles: true }));

    expect(hook.pushEvent).toHaveBeenNthCalledWith(1, "resize", { page_size: 20, current: 1 });
    expect(hook.pushEvent).toHaveBeenNthCalledWith(2, "change", { current: 1, page_size: 20 });
    expect(pageSize().value).toBe("20");
  });

  it("clamps instead of resetting current when configured", () => {
    mount({ current: 6, total: 55, reset: false });
    pageSize().value = "20";
    pageSize().dispatchEvent(new Event("change", { bubbles: true }));

    expect(hook.pushEvent).toHaveBeenNthCalledWith(1, "resize", { page_size: 20, current: 3 });
    expect(hook.pushEvent).toHaveBeenNthCalledWith(2, "change", { current: 3, page_size: 20 });
  });

  it("preserves local state on unchanged echoes and accepts explicit server updates", () => {
    mount();
    page("3").click();
    hook.updated();
    expect(page("3").getAttribute("aria-current")).toBe("page");

    hook.el.dataset.current = "4";
    hook.el.dataset.pageSize = "20";
    hook.updated();
    expect(hook.pagination.current).toBe(4);
    expect(hook.pagination.pageSize).toBe(20);
    expect(pageSize().value).toBe("20");
  });

  it("disables all controls and ignores interaction", () => {
    mount({ disabled: true });
    expect(part("previous").disabled).toBe(true);
    expect(part("next").disabled).toBe(true);
    expect(pageSize().disabled).toBe(true);
    expect(jumper().disabled).toBe(true);
    page("3").dispatchEvent(new MouseEvent("click", { bubbles: true }));
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });

  it("cleans up listeners on destroy", () => {
    mount();
    hook.destroyed();
    page("3").click();
    expect(page("2").getAttribute("aria-current")).toBe("page");
    expect(hook.pushEvent).not.toHaveBeenCalled();
  });
});
