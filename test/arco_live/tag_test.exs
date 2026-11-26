defmodule ArcoLive.TagTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Tag

  test "renders plain text, slots, and visual defaults" do
    html = render_component(&Tag.tag/1, label: "标签")

    assert html =~ ~s(class="ar-tag")
    assert html =~ ~s(data-color="default")
    assert html =~ ~s(data-variant="light")
    assert html =~ ~s(data-size="default")
    assert html =~ "标签"
    assert html =~ ~s(phx-hook="ArcoLiveTag")

    custom =
      render_component(&Tag.tag/1,
        icon: text_slot(:icon, "图标"),
        inner_block: text_slot(:inner_block, "富文本")
      )

    assert custom =~ "图标"
    assert custom =~ "富文本"
  end

  test "supports every public color, variant, and size" do
    for color <- Tag.tag_colors() do
      assert render_component(&Tag.tag/1, label: "标签", color: color) =~
               ~s(data-color="#{color}")
    end

    for variant <- Tag.tag_variants() do
      assert render_component(&Tag.tag/1, label: "标签", variant: variant) =~
               ~s(data-variant="#{variant}")
    end

    for size <- Tag.tag_sizes() do
      assert render_component(&Tag.tag/1, label: "标签", size: size) =~
               ~s(data-size="#{size}")
    end
  end

  test "supports custom CSS colors, borders, classes, and styles" do
    html =
      render_component(&Tag.tag/1,
        label: "自定义",
        color: "#7c3aed",
        bordered: true,
        class: "custom-tag",
        style: "margin:0",
        "data-test": "tag"
      )

    assert html =~ "--ar-tag-custom-color: #7c3aed"
    assert html =~ "margin:0"
    assert html =~ ~s(class="ar-tag custom-tag")
    assert html =~ ~s(data-bordered)
    assert html =~ ~s(data-custom-color)
    assert html =~ ~s(data-test="tag")
  end

  test "renders close controls, visibility, and disabled state" do
    html =
      render_component(&Tag.tag/1,
        label: "可关闭",
        closable: true,
        close_label: "删除标签",
        on_close: "close-tag",
        disabled: true
      )

    assert html =~ ~s(type="button")
    assert html =~ ~s(aria-label="删除标签")
    assert html =~ ~s(data-on-close="close-tag")
    assert html =~ ~s(data-disabled)
    assert html =~ ~s(disabled)

    hidden = render_component(&Tag.tag/1, label: "隐藏", visible: false)
    assert hidden =~ ~s(hidden)
  end

  test "renders custom close icons" do
    html =
      render_component(&Tag.tag/1,
        label: "关闭",
        closable: true,
        close_icon: text_slot(:close_icon, "移除")
      )

    assert html =~ "移除"
  end

  test "renders controlled and default checked states" do
    html =
      render_component(&Tag.tag/1,
        label: "可选中",
        checkable: true,
        checked: true,
        on_check: "check-tag"
      )

    assert html =~ ~s(role="button")
    assert html =~ ~s(aria-pressed="true")
    assert html =~ ~s(data-on-check="check-tag")

    default = render_component(&Tag.tag/1, label: "默认", checkable: true, default_checked: true)
    assert default =~ ~s(data-checked)

    unchecked =
      render_component(&Tag.tag/1,
        label: "未选中",
        checkable: true,
        checked: false,
        default_checked: true
      )

    refute unchecked =~ ~s(data-checked)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
