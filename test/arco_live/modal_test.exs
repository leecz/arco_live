defmodule ArcoLive.ModalTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Modal

  test "renders a native modal dialog with title and default actions" do
    html =
      render_component(&Modal.modal/1,
        id: "edit-profile",
        title: "Edit profile",
        open: true,
        on_ok: "save",
        on_cancel: "cancel",
        on_open_change: "open",
        inner_block: text_slot(:inner_block, "Profile form")
      )

    assert html =~ ~r/<dialog[^>]*open/
    assert html =~ ~s(aria-labelledby="edit-profile-title")
    assert html =~ ~s(aria-describedby="edit-profile-body")
    assert html =~ ~s(data-kind="modal")
    assert html =~ ~s(phx-hook="ArcoLiveDialog")
    assert html =~ "Edit profile"
    assert html =~ "Profile form"
    assert html =~ "确定"
    assert html =~ "取消"
    assert html =~ ~s(data-on-ok="save")
    assert html =~ ~s(data-on-cancel="cancel")
    assert html =~ ~s(data-on-open-change="open")
  end

  test "renders an external trigger for controlled open and close" do
    html =
      render_component(&Modal.modal/1,
        id: "triggered",
        title: "Triggered",
        trigger: button_slot(:trigger, "Open modal"),
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ ~s(data-part="open")
    assert html =~ ~s(data-dialog="triggered")
    assert html =~ "Open modal"
  end

  test "supports simple, fullscreen, non-centered, and non-modal configurations" do
    html =
      render_component(&Modal.modal/1,
        id: "simple",
        title: "Simple",
        simple: true,
        fullscreen: true,
        align_center: false,
        show_mask: false,
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ ~s(data-simple="true")
    assert html =~ ~s(data-fullscreen="true")
    assert html =~ ~s(data-align-center="false")
    assert html =~ ~s(data-show-mask="false")
    assert html =~ ~s(--ar-modal-width: 100vw)
    refute html =~ ~s(data-part="close")
  end

  test "supports custom title, icon, close icon, and footer slots" do
    html =
      render_component(&Modal.modal/1,
        id: "custom",
        title_slot: text_slot(:title_slot, "Custom title"),
        title_icon: text_slot(:title_icon, "Title icon"),
        close_icon: text_slot(:close_icon, "Dismiss"),
        inner_block: text_slot(:inner_block, "Content"),
        footer: text_slot(:footer, "Custom footer")
      )

    assert html =~ "Custom title"
    assert html =~ "Title icon"
    assert html =~ "Dismiss"
    assert html =~ "Custom footer"
    refute html =~ ~s(data-part="ok")
    refute html =~ ~s(data-part="cancel")
  end

  test "supports action visibility, loading, and close behavior" do
    html =
      render_component(&Modal.modal/1,
        id: "actions",
        show_ok: false,
        show_cancel: false,
        show_footer: false,
        ok_loading: true,
        close_on_ok: false,
        close_on_esc: false,
        close_on_mask_click: false,
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ ~s(data-close-on-ok="false")
    assert html =~ ~s(data-close-on-esc="false")
    assert html =~ ~s(data-close-on-mask-click="false")
    refute html =~ ~s(data-part="ok")
    refute html =~ ~s(data-part="cancel")
  end

  test "forwards width, class, style, and global attributes" do
    html =
      render_component(&Modal.modal/1,
        id: "custom",
        width: 640,
        class: "custom-modal",
        style: "z-index:1200",
        "data-test": "modal",
        inner_block: text_slot(:inner_block, "Content")
      )

    assert html =~ ~s(class="ar-modal custom-modal")
    assert html =~ "--ar-modal-width: 640px"
    assert html =~ "z-index:1200"
    assert html =~ ~s(data-test="modal")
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
