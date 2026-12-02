defmodule ArcoLive.ColorPickerTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.ColorPicker
  alias Phoenix.HTML.FormField

  test "renders an accessible trigger, native popover, and hidden form value" do
    html =
      render_component(&ColorPicker.color_picker/1,
        id: "brand",
        name: "brand_color",
        label: "Brand color",
        value: "#165DFF",
        on_change: "color-change",
        on_open_change: "open-change"
      )

    assert html =~ ~s(phx-hook="ArcoLiveColorPicker")
    assert html =~ ~s(id="brand-trigger")
    assert html =~ ~s(popovertarget="brand-panel")
    assert html =~ ~s(aria-controls="brand-panel")
    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~s(popover="auto")
    assert html =~ ~s(role="group")
    assert html =~ ~s(name="brand_color")
    assert html =~ ~s(value="#165DFF")
    assert html =~ ~s(data-on-change="color-change")
    assert html =~ ~s(data-on-open-change="open-change")
    assert html =~ ~s(aria-labelledby="brand-label")
  end

  test "renders native range controls for palette, hue, and alpha" do
    html =
      render_component(&ColorPicker.color_picker/1,
        id: "color",
        show_alpha: true
      )

    for part <- ~w(saturation value hue alpha) do
      assert html =~ ~s(data-part="#{part}")
    end

    assert html =~ ~s(min="0")
    assert html =~ ~s(max="360")
    assert html =~ ~s(max="100")
    assert html =~ ~s(step="0.01")
    assert html =~ ~s(data-part="palette")
    assert html =~ ~s(data-part="text-input")
  end

  test "renders every format and size" do
    for format <- ColorPicker.color_picker_formats() do
      html = render_component(&ColorPicker.color_picker/1, id: "format", format: format)
      assert html =~ ~s(data-format="#{format}")
      assert html =~ ~s(value="#{format}" selected)
    end

    for size <- ColorPicker.color_picker_sizes() do
      assert render_component(&ColorPicker.color_picker/1, id: "size", size: size) =~
               ~s(data-size="#{size}")
    end
  end

  test "renders presets with accessible labels and custom trigger and footer slots" do
    html =
      render_component(&ColorPicker.color_picker/1,
        id: "presets",
        presets: ["#165DFF", "rgba(0, 180, 42, 0.5)"],
        trigger: text_slot(:trigger, "Choose brand color"),
        footer: text_slot(:footer, "Custom footer")
      )

    assert html =~ ~s(aria-label="选择颜色 #165DFF")
    assert html =~ "data-color=\"rgba(0, 180, 42, 0.5)\""
    assert html =~ "Choose brand color"
    assert html =~ "Custom footer"
  end

  test "derives form field assigns" do
    field =
      struct!(FormField,
        id: "theme_color",
        name: "theme[color]",
        value: "#00B42A",
        errors: [],
        field: :color,
        form: nil
      )

    html = render_component(&ColorPicker.color_picker/1, id: "theme", field: field)
    assert html =~ ~s(name="theme[color]")
    assert html =~ ~s(data-value="#00B42A")
  end

  test "supports disabled, controlled open, and hidden trigger text" do
    html =
      render_component(&ColorPicker.color_picker/1,
        id: "disabled",
        disabled: true,
        open: true,
        show_text: false
      )

    assert html =~ ~s(data-disabled="true")
    assert html =~ ~s(data-open="true")
    assert html =~ ~s(data-state="open")
    assert html =~ ~s(aria-expanded="true")
    refute html =~ ~s(data-part="value-text")
  end

  test "can hide alpha and merges custom classes and attributes" do
    html =
      render_component(&ColorPicker.color_picker/1,
        id: "custom",
        show_alpha: false,
        class: "custom-picker",
        "data-test": "picker"
      )

    refute html =~ ~s(data-part="alpha")
    assert html =~ ~s(class="ar-color-picker custom-picker")
    assert html =~ ~s(data-test="picker")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
