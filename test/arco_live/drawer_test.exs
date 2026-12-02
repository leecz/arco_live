defmodule ArcoLive.DrawerTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Drawer

  test "renders a native drawer with title, close control, and content" do
    html =
      render_component(&Drawer.drawer/1,
        id: "filters",
        title: "Filters",
        default_open: true,
        on_open_change: "open",
        inner_block: text_slot(:inner_block, "Filter form")
      )

    assert html =~ ~r/<dialog[^>]*open/
    assert html =~ ~s(data-kind="drawer")
    assert html =~ ~s(data-placement="right")
    assert html =~ ~s(phx-hook="ArcoLiveDialog")
    assert html =~ "Filters"
    assert html =~ "Filter form"
    assert html =~ ~s(data-part="close")
    refute html =~ ~s(data-part="ok")
    refute html =~ ~s(data-part="cancel")
  end

  test "renders an external trigger for controlled open and close" do
    html =
      render_component(&Drawer.drawer/1,
        id: "triggered",
        title: "Triggered",
        trigger: button_slot(:trigger, "Open drawer"),
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ ~s(data-part="open")
    assert html =~ ~s(data-dialog="triggered")
    assert html =~ "Open drawer"
  end

  test "supports every placement and custom dimensions" do
    for placement <- Drawer.drawer_placements() do
      html =
        render_component(&Drawer.drawer/1,
          id: "drawer",
          placement: placement,
          width: 320,
          height: 400,
          inner_block: text_slot(:inner_block, "Content")
        )

      assert html =~ ~s(data-placement="#{placement}")
      assert html =~ "--ar-drawer-width: 320px"
      assert html =~ "--ar-drawer-height: 400px"
    end
  end

  test "renders default actions when enabled and forwards loading behavior" do
    html =
      render_component(&Drawer.drawer/1,
        id: "actions",
        show_footer: true,
        ok_text: "Apply",
        cancel_text: "Reset",
        ok_loading: true,
        close_on_ok: false,
        on_ok: "apply",
        on_cancel: "cancel",
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ "Apply"
    assert html =~ "Reset"
    assert html =~ ~s(data-loading="true")
    assert html =~ ~s(data-close-on-ok="false")
    assert html =~ ~s(data-on-ok="apply")
    assert html =~ ~s(data-on-cancel="cancel")
  end

  test "supports custom title and footer slots" do
    html =
      render_component(&Drawer.drawer/1,
        id: "custom",
        title_slot: text_slot(:title_slot, "Custom title"),
        title_icon: text_slot(:title_icon, "Icon"),
        close_icon: text_slot(:close_icon, "Dismiss"),
        footer: text_slot(:footer, "Custom footer"),
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ "Custom title"
    assert html =~ "Icon"
    assert html =~ "Dismiss"
    assert html =~ "Custom footer"
  end

  test "forwards mask settings, class, style, and global attributes" do
    html =
      render_component(&Drawer.drawer/1,
        id: "custom",
        show_mask: false,
        close_on_esc: false,
        close_on_mask_click: false,
        class: "custom-drawer",
        style: "z-index:1100",
        "data-test": "drawer",
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ ~s(data-show-mask="false")
    assert html =~ ~s(data-close-on-esc="false")
    assert html =~ ~s(data-close-on-mask-click="false")
    assert html =~ ~s(class="ar-drawer custom-drawer")
    assert html =~ "z-index:1100"
    assert html =~ ~s(data-test="drawer")
  end

  defp button_slot(name, content) do
    [
      %{
        __slot__: name,
        inner_block: fn _, arg ->
          Phoenix.HTML.raw(
            ~s(<button data-part="#{arg["data-part"]}" data-dialog="#{arg["data-dialog"]}">#{content}</button>)
          )
        end
      }
    ]
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
