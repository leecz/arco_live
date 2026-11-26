defmodule ArcoLive.SelectTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Select
  alias Phoenix.HTML.FormField

  test "renders a placeholder, hidden form control, and accessible trigger" do
    html =
      render_component(&Select.select/1,
        id: "country",
        name: "country",
        label: "Country",
        options: ["us", "ca"]
      )

    assert html =~ ~s(id="country")
    assert html =~ ~s(phx-hook="ArcoLiveSelect")
    assert html =~ ~s(data-part="hidden-select")
    assert html =~ ~s(name="country")
    assert html =~ ~s(id="country-trigger")
    assert html =~ ~r/<div[^>]*data-part="positioner"[^>]*hidden/
    assert html =~ "请选择"
    assert html =~ "us"
    assert html =~ "ca"
  end

  test "shows the selected label and submits its value initially" do
    html =
      render_component(&Select.select/1,
        id: "country",
        name: "country",
        value: "ca",
        options: ["us", "ca"]
      )

    assert html =~ ~s(data-value="ca")
    assert html =~ ~s(value="ca" selected)
    assert html =~ ~r/data-part="label"[^>]*>\s*ca\s*</
  end

  test "renders multiple values as tags and selected native options" do
    html =
      render_component(&Select.select/1,
        id: "countries",
        name: "countries",
        mode: "multiple",
        value: ["us", "ca"],
        options: [
          %{label: "United States", value: "us"},
          %{label: "Canada", value: "ca"},
          %{label: "United Kingdom", value: "uk"}
        ]
      )

    assert html =~ ~s(data-mode="multiple")
    assert html =~ ~s(name="countries[]" multiple)
    assert html =~ ~s(data-value="us,ca")
    assert Enum.count(Regex.scan(~r/class="ar-select-tag"/, html)) == 2
    assert Enum.count(Regex.scan(~r/selected/, html)) == 2
    assert html =~ "United States"
    assert html =~ "Canada"
  end

  test "derives assigns and errors from a Phoenix form field" do
    field = %FormField{
      id: "user_country",
      name: "user[country]",
      value: "ca",
      errors: [{"is invalid", []}],
      field: :country,
      form: nil
    }

    html = render_component(&Select.select/1, field: field, options: ["us", "ca"])

    assert html =~ ~s(id="user_country")
    assert html =~ ~s(name="user[country]")
    assert html =~ ~s(data-value="ca")
    assert html =~ "is invalid"
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="user_country-error")
  end

  test "supports sizes, statuses, hints, and hidden error messages" do
    for size <- Select.select_sizes() do
      assert render_component(&Select.select/1, id: "size", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- Select.select_statuses() do
      assert render_component(&Select.select/1, id: "status", status: status) =~
               ~s(data-status="#{status}")
    end

    html =
      render_component(&Select.select/1,
        id: "status",
        hint: "Choose carefully",
        error: "Required",
        show_error_message: false
      )

    refute html =~ ~s(role="alert")
    assert html =~ "Choose carefully"
    assert html =~ ~s(data-status="error")
  end

  test "renders map options with disabled state and icons" do
    html =
      render_component(&Select.select/1,
        id: "language",
        options: [
          %{label: "JSON", value: "json", icon: "code"},
          %{label: "Text", value: "text", disabled: true}
        ]
      )

    assert html =~ "JSON"
    assert html =~ "Text"
    assert Enum.count(Regex.scan(~r/<svg class="ar-icon/, html)) == 4
    assert html =~ ~s(data-disabled)
    assert html =~ "ar-select-option-check"
  end

  test "renders item slots and a trigger prefix" do
    html =
      render_component(&Select.select/1,
        id: "language",
        item: [
          %{
            __slot__: :item,
            value: "json",
            label: "JSON",
            icon: "code",
            inner_block: fn _, _ -> "JSON" end
          }
        ],
        prefix: text_slot(:prefix, "Language")
      )

    assert html =~ ~s(data-value="json")
    assert html =~ "Language"
    assert html =~ ~s(class="ar-select-prefix")
  end

  test "renders clear controls only for editable selected values" do
    empty = render_component(&Select.select/1, id: "country", allow_clear: true)
    assert empty =~ ~r/<button[^>]*hidden[^>]*data-part="clear"/

    selected =
      render_component(&Select.select/1,
        id: "country",
        value: "ca",
        options: ["ca"],
        allow_clear: true
      )

    refute selected =~ ~r/<button[^>]*hidden[^>]*data-part="clear"/
    assert selected =~ ~s(aria-label="清除选择")

    disabled =
      render_component(&Select.select/1,
        id: "country",
        value: "ca",
        options: ["ca"],
        allow_clear: true,
        disabled: true
      )

    refute disabled =~ "data-part=\"clear\""
  end

  test "renders required state and opens on demand" do
    html =
      render_component(&Select.select/1,
        id: "country",
        label: "Country",
        required: true,
        default_open: true
      )

    assert html =~ "required"
    assert html =~ "ar-select-required"
    assert html =~ ~s(data-default-open)
    refute html =~ ~r/data-part="content" hidden/
  end

  test "renders an empty option message" do
    html = render_component(&Select.select/1, id: "empty", empty_text: "Nothing available")
    assert html =~ "Nothing available"
  end

  test "forwards change events and root presentation attributes" do
    html =
      render_component(&Select.select/1,
        id: "country",
        class: "country-select",
        style: "margin:0",
        dir: "rtl",
        on_value_change: "country-changed"
      )

    assert html =~ ~s(class="ar-select country-select")
    assert html =~ "margin:0"
    assert html =~ ~s(dir="rtl")
    assert html =~ "请选择"
    assert html =~ "暂无选项"
    assert html =~ ~s(data-on-value-change="country-changed")
  end

  test "exposes public enums" do
    assert Select.select_sizes() == ~w(mini small default large)
    assert Select.select_statuses() == ~w(error warning)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
