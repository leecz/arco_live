defmodule ArcoLive.NotificationTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Notification

  test "renders title, content, status icon, and manual popover" do
    html =
      render_component(&Notification.notification/1,
        id: "saved",
        status: "success",
        title: "Saved",
        label: "Your changes are available.",
        duration: 5000,
        on_close: "close",
        on_open_change: "open"
      )

    assert html =~ ~s(popover="manual")
    assert html =~ ~s(phx-hook="ArcoLiveNotification")
    assert html =~ ~s(role="region")
    assert html =~ ~s(data-status="success")
    assert html =~ ~s(data-duration="5000")
    assert html =~ "Saved"
    assert html =~ "Your changes are available."
    assert html =~ "ar-notification-icon"
    assert html =~ ~s(data-on-close="close")
  end

  test "supports every status and position" do
    for status <- Notification.notification_statuses() do
      html =
        render_component(&Notification.notification/1,
          id: "notice",
          status: status,
          label: "Notice"
        )

      assert html =~ ~s(data-status="#{status}")
      if status == "normal", do: refute(html =~ "ar-notification-icon")
    end

    for position <- Notification.notification_positions() do
      assert render_component(&Notification.notification/1,
               id: "notice",
               position: position,
               label: "Notice"
             ) =~
               ~s(data-position="#{position}")
    end
  end

  test "renders trigger, actions, custom icons, and rich title" do
    html =
      render_component(&Notification.notification/1,
        id: "custom",
        trigger: text_slot(:trigger, "Show notification"),
        title_slot: text_slot(:title_slot, "Rich title"),
        icon: text_slot(:icon, "Custom icon"),
        close_icon: text_slot(:close_icon, "Dismiss"),
        action: text_slot(:action, "View details"),
        inner_block: text_slot(:inner_block, "Rich content")
      )

    assert html =~ ~s(data-part="open")
    assert html =~ "Rich title"
    assert html =~ "Custom icon"
    assert html =~ "Dismiss"
    assert html =~ "View details"
    assert html =~ "Rich content"
    assert html =~ ~s(popovertarget="custom-notice")
  end

  test "supports controlled visibility and disabling chrome" do
    html =
      render_component(&Notification.notification/1,
        id: "plain",
        open: false,
        show_icon: false,
        closable: false,
        label: "Plain"
      )

    assert html =~ ~s(data-open="false")
    assert html =~ ~s(data-state="closed")
    refute html =~ "ar-notification-icon"
    refute html =~ ~s(data-part="close")
  end

  test "merges classes and global attributes" do
    html =
      render_component(&Notification.notification/1,
        id: "custom",
        label: "Notice",
        class: "custom-notification",
        "data-test": "notification"
      )

    assert html =~ ~s(class="ar-notification custom-notification")
    assert html =~ ~s(data-test="notification")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
