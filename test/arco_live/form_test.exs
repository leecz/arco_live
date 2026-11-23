defmodule ArcoLive.FormTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Form
  alias Phoenix.HTML.FormField

  test "renders a Phoenix form with layout and LiveView events" do
    html =
      render_component(&Form.form/1,
        for: %{},
        layout: "horizontal",
        label_align: "left",
        label_width: "120px",
        required_symbol: false,
        class: "profile-form",
        "phx-change": "validate",
        "phx-submit": "save",
        inner_block: text_slot("Content")
      )

    assert html =~ ~r/<form[^>]*class="ar-form profile-form"/
    assert html =~ ~s(data-layout="horizontal")
    assert html =~ ~s(data-label-align="left")
    assert html =~ ~s(data-required-symbol="false")
    assert html =~ "--ar-form-label-width: 120px"
    assert html =~ ~s(phx-change="validate")
    assert html =~ ~s(phx-submit="save")
    assert html =~ "Content"
  end

  test "passes the Phoenix form to the inner block" do
    html =
      render_component(&Form.form/1,
        for: %{},
        as: :profile,
        inner_block: [
          %{
            __slot__: :inner_block,
            inner_block: fn _, form -> form.name end
          }
        ]
      )

    assert html =~ "profile"
  end

  test "renders an associated label, required marker, and hint" do
    field = form_field("user_name")

    html =
      render_component(&Form.form_item/1,
        field: field,
        label: "Name",
        required: true,
        hint: "Use your full name",
        inner_block: text_slot("Input")
      )

    assert html =~ ~r/<label[^>]*for="user_name"/
    assert html =~ "Name"
    assert html =~ "ar-form-item-required"
    assert html =~ "Use your full name"
    assert html =~ "Input"
    refute html =~ "role=\"alert\""
  end

  test "shows field errors and hides hints while invalid" do
    field = %{form_field("user_name") | errors: [{"is required", []}]}

    html =
      render_component(&Form.form_item/1,
        field: field,
        label: "Name",
        hint: "Use your full name",
        inner_block: text_slot("Input")
      )

    assert html =~ ~s(data-status="error")
    assert html =~ ~s(id="user_name-error")
    assert html =~ ~s(role="alert")
    assert html =~ "is required"
    refute html =~ "Use your full name"
  end

  test "supports custom error visibility and label-free actions" do
    html =
      render_component(&Form.form_item/1,
        for: "custom-input",
        label: "Custom",
        error: "Invalid",
        show_error_message: false,
        class: "custom-item",
        dir: "rtl",
        inner_block: text_slot("Input")
      )

    assert html =~ ~s(class="ar-form-item custom-item")
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(data-status="error")
    refute html =~ ~s(role="alert")

    actions = render_component(&Form.form_item/1, inner_block: text_slot("Save"))
    assert actions =~ ~s(data-no-label)
    assert actions =~ "Save"
  end

  test "exposes public enums" do
    assert Form.form_layouts() == ~w(vertical horizontal inline)
    assert Form.form_label_aligns() == ~w(left right)
  end

  defp form_field(id) do
    %FormField{
      id: id,
      name: "user[name]",
      value: "",
      errors: [],
      field: :name,
      form: nil
    }
  end

  defp text_slot(content) do
    [%{__slot__: :inner_block, inner_block: fn _, _ -> content end}]
  end
end
