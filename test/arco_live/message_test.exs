defmodule ArcoLive.MessageTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Message

  test "renders every status and uses a loading spinner" do
    for status <- Message.message_statuses() do
      html = render_component(&Message.message/1, id: "message", status: status, label: "Saved")

      assert html =~ ~s(data-status="#{status}")
      assert html =~ ~s(phx-hook="ArcoLiveMessage")
      assert html =~ "Saved"
      assert html =~ ~s(popover="manual")

      if status == "normal" do
        refute html =~ "ar-message-icon"
      else
        assert html =~ "ar-message-icon"
      end

      if status == "loading", do: assert(html =~ ~s(data-spin="true"))
    end
  end

  test "renders top and bottom positions with automatic dismissal settings" do
    for position <- Message.message_positions() do
      html =
        render_component(&Message.message/1,
          id: "notice",
          label: "Complete",
          position: position,
          duration: 5000,
          on_close: "dismiss",
          on_open_change: "visibility"
        )

      assert html =~ ~s(data-position="#{position}")
      assert html =~ ~s(data-duration="5000")
      assert html =~ ~s(data-on-close="dismiss")
      assert html =~ ~s(data-on-open-change="visibility")
      assert html =~ ~s(role="region")
      assert html =~ ~s(aria-atomic="true")
    end
  end

  test "renders a trigger, close button, and native popover fallback attributes" do
    html =
      render_component(&Message.message/1,
        id: "notice",
        label: "Saved",
        default_open: false,
        trigger: text_slot(:trigger, "Show message")
      )

    assert html =~ ~s(data-part="open")
    assert html =~ "Show message"
    assert html =~ ~s(data-part="close")
    assert html =~ ~s(popovertarget="notice-notice")
    assert html =~ ~s(popovertargetaction="hide")
    assert html =~ ~s(data-open="false")
  end

  test "supports custom icons, persistent messages, and global attributes" do
    html =
      render_component(&Message.message/1,
        id: "custom",
        duration: 0,
        icon: text_slot(:icon, "Custom icon"),
        close_icon: text_slot(:close_icon, "Dismiss"),
        class: "custom-message",
        "data-test": "message",
        inner_block: text_slot(:inner_block, "Rich content")
      )

    assert html =~ ~s(data-duration="0")
    assert html =~ "Custom icon"
    assert html =~ "Dismiss"
    assert html =~ "Rich content"
    assert html =~ ~s(class="ar-message custom-message")
    assert html =~ ~s(data-test="message")
  end

  test "can hide the icon and close button" do
    html =
      render_component(&Message.message/1,
        id: "plain",
        status: "normal",
        show_icon: false,
        closable: false,
        label: "Plain message"
      )

    refute html =~ "ar-message-icon"
    refute html =~ ~s(data-part="close")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
