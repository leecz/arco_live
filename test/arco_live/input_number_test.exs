defmodule ArcoLive.InputNumberTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.InputNumber
  alias Phoenix.HTML.FormField

  test "renders a native number input with range, step, and accessible controls" do
    html =
      render_component(&InputNumber.input_number/1,
        id: "quantity",
        name: "quantity",
        label: "Quantity",
        value: 2,
        min: 0,
        max: 10,
        step: 1,
        on_change: "changed",
        on_input: "inputting"
      )

    assert html =~ ~s(type="number")
    assert html =~ ~s(id="quantity-number-root")
    assert html =~ ~s(id="quantity-root")
    assert html =~ ~s(name="quantity")
    assert html =~ ~s(min="0")
    assert html =~ ~s(max="10")
    assert html =~ ~s(step="1")
    assert html =~ ~s(inputmode="decimal")
    assert html =~ ~s(phx-hook="ArcoLiveInputNumber")
    assert html =~ ~s(data-part="increase")
    assert html =~ ~s(data-part="decrease")
    assert html =~ ~s(aria-label="增加数值")
    assert html =~ ~s(aria-label="减少数值")
    assert html =~ ~s(data-on-change="changed")
    assert html =~ ~s(data-on-input="inputting")
  end

  test "requires a name and derives assigns from a Phoenix form field" do
    assert_raise ArgumentError, ~r/requires a name/, fn ->
      render_component(&InputNumber.input_number/1, %{})
    end

    field = %FormField{
      id: "order_quantity",
      name: "order[quantity]",
      value: 3,
      errors: [{"is invalid", []}],
      field: :quantity,
      form: nil
    }

    html = render_component(&InputNumber.input_number/1, field: field, label: "Quantity")
    assert html =~ ~s(id="order_quantity")
    assert html =~ ~s(name="order[quantity]")
    assert html =~ ~s(value="3")
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
  end

  test "applies precision and step precision, clamps values, and preserves empty input" do
    assert InputNumber.format_value(1.235, 2) == "1.24"
    assert InputNumber.format_value(1.2, 1, nil, nil, 0.01) == "1.20"
    assert InputNumber.format_value(12, nil, 0, 10) == "10"
    assert InputNumber.format_value(nil, 2) == ""

    html =
      render_component(&InputNumber.input_number/1,
        name: "price",
        value: 1.2,
        precision: 1,
        step: 0.01
      )

    assert html =~ ~s(value="1.20")
    assert html =~ ~s(data-precision="2")
  end

  test "renders button mode with minus and plus controls" do
    html =
      render_component(&InputNumber.input_number/1,
        name: "amount",
        value: 5,
        mode: "button"
      )

    assert html =~ ~s(data-mode="button")
    assert html =~ "ar-input-number-side"
    assert html =~ ~s(class="ar-button ar-input-number-step ar-input-number-step-decrease")
    assert html =~ ~s(class="ar-button ar-input-number-step ar-input-number-step-increase")
  end

  test "disables controls at boundaries and supports disabled, readonly, and hidden controls" do
    max = render_component(&InputNumber.input_number/1, name: "amount", value: 10, max: 10)
    assert max =~ ~r/data-part="increase"[^>]*disabled|disabled[^>]*data-part="increase"/

    readonly =
      render_component(&InputNumber.input_number/1,
        name: "amount",
        readonly: true,
        mode: "button"
      )

    assert readonly =~ "readonly"
    assert readonly =~ "disabled"

    hidden = render_component(&InputNumber.input_number/1, name: "amount", hide_controls: true)
    refute hidden =~ ~s(data-part="increase")
    refute hidden =~ ~s(data-part="decrease")
  end

  test "supports every public mode, size, and status" do
    for mode <- InputNumber.input_number_modes() do
      assert render_component(&InputNumber.input_number/1, name: "field", mode: mode) =~
               ~s(data-mode="#{mode}")
    end

    for size <- InputNumber.input_number_sizes() do
      assert render_component(&InputNumber.input_number/1, name: "field", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- InputNumber.input_number_statuses() do
      assert render_component(&InputNumber.input_number/1, name: "field", status: status) =~
               ~s(data-status="#{status}")
    end
  end

  test "forwards labels, errors, loading, prefix, suffix, and root attributes" do
    html =
      render_component(&InputNumber.input_number/1,
        name: "percent",
        label: "Percent",
        hint: "Between 0 and 100",
        loading: true,
        strict_mode: true,
        prefix: text_slot(:prefix, "%"),
        suffix: text_slot(:suffix, "percent"),
        class: "custom-number",
        "data-test": "number"
      )

    assert html =~ "Percent"
    assert html =~ "Between 0 and 100"
    assert html =~ "ar-input-spinner"
    assert html =~ ~s(data-strict-mode="true")
    assert html =~ "percent"
    assert html =~ ~s(class="ar-input-number custom-number")
    assert html =~ ~s(data-test="number")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
