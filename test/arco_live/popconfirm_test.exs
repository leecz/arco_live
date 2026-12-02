defmodule ArcoLive.PopconfirmTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Popconfirm

  test "renders a native popover dialog with default actions" do
    html =
      render_component(&Popconfirm.popconfirm/1,
        id: "delete",
        title: "Delete this item?",
        content: "This action cannot be undone.",
        on_ok: "delete",
        on_cancel: "cancel",
        on_open_change: "open",
        trigger: text_slot(:trigger, "Delete")
      )

    assert html =~ ~s(phx-hook="ArcoLivePopconfirm")
    assert html =~ ~s(<dialog)
    assert html =~ ~s(popover="auto")
    assert html =~ ~s(aria-labelledby="delete-title")
    assert html =~ "Delete this item?"
    assert html =~ "This action cannot be undone."
    assert html =~ ~s(data-part="cancel")
    assert html =~ ~s(data-part="ok")
    assert html =~ ~s(data-on-ok="delete")
    assert html =~ ~s(data-on-cancel="cancel")
  end

  test "supports every placement" do
    for placement <- Popconfirm.popconfirm_placements() do
      html =
        render_component(&Popconfirm.popconfirm/1,
          id: "confirm",
          placement: placement,
          trigger: text_slot(:trigger, "Open")
        )

      assert html =~ ~s(data-placement="#{placement}")
    end
  end

  test "renders confirmation variants, loading, and dismissal settings" do
    html =
      render_component(&Popconfirm.popconfirm/1,
        id: "danger",
        ok_variant: "primary",
        ok_status: "danger",
        ok_loading: true,
        close_on_ok: false,
        close_on_cancel: false,
        close_on_esc: false,
        trigger: text_slot(:trigger, "Delete")
      )

    assert html =~ ~s(data-status="danger")
    assert html =~ ~s(data-loading="true")
    assert html =~ ~s(data-close-on-ok="false")
    assert html =~ ~s(data-close-on-cancel="false")
    assert html =~ ~s(data-close-on-esc="false")
  end

  test "supports controlled visibility, rich slots, and custom footer" do
    html =
      render_component(&Popconfirm.popconfirm/1,
        id: "custom",
        open: true,
        title_slot: text_slot(:title_slot, "Rich title"),
        icon: text_slot(:icon, "Icon"),
        inner_block: text_slot(:inner_block, "Rich content"),
        footer: text_slot(:footer, "Custom actions"),
        trigger: text_slot(:trigger, "Open")
      )

    assert html =~ ~s(data-open="true")
    assert html =~ ~s(data-state="open")
    assert html =~ "Rich title"
    assert html =~ "Icon"
    assert html =~ "Rich content"
    assert html =~ "Custom actions"
    refute html =~ ~s(data-part="ok")
  end

  test "forwards disabled and global attributes" do
    html =
      render_component(&Popconfirm.popconfirm/1,
        id: "disabled",
        disabled: true,
        class: "custom-popconfirm",
        "data-test": "popconfirm",
        trigger: text_slot(:trigger, "Open")
      )

    assert html =~ ~s(data-disabled="true")
    assert html =~ ~s(class="ar-popconfirm custom-popconfirm")
    assert html =~ ~s(data-test="popconfirm")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
