defmodule ArcoLive.AlertTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Alert

  test "renders every status with its default icon" do
    for status <- Alert.alert_statuses() do
      html =
        render_component(&Alert.alert/1, id: "alert", status: status, label: "Status message")

      assert html =~ ~s(role="alert")
      assert html =~ ~s(data-status="#{status}")
      assert html =~ ~s(phx-hook="ArcoLiveAlert")
      assert html =~ "Status message"
      assert html =~ "ar-alert-icon"
    end
  end

  test "renders a title, rich content, action, and close button" do
    html =
      render_component(&Alert.alert/1,
        id: "details",
        title: "Update available",
        closable: true,
        on_close: "dismiss",
        action: text_slot(:action, "View update"),
        inner_block: text_slot(:inner_block, "Restart to install the latest version.")
      )

    assert html =~ ~s(data-with-title="true")
    assert html =~ "Update available"
    assert html =~ "Restart to install the latest version."
    assert html =~ "View update"
    assert html =~ ~s(data-part="close")
    assert html =~ ~s(class="ar-button ar-alert-close")
    assert html =~ ~s(data-on-close="dismiss")
  end

  test "supports banner, custom icons, hidden state, and global attributes" do
    html =
      render_component(&Alert.alert/1,
        id: "banner",
        status: "warning",
        banner: true,
        default_open: false,
        show_icon: true,
        icon: text_slot(:icon, "Custom icon"),
        close_icon: text_slot(:close_icon, "Dismiss"),
        closable: true,
        class: "custom-alert",
        "data-test": "alert",
        label: "Warning"
      )

    assert html =~ ~s(data-banner="true")
    assert html =~ "hidden"
    assert html =~ ~s(data-open="false")
    assert html =~ "Custom icon"
    assert html =~ "Dismiss"
    assert html =~ ~s(class="ar-alert custom-alert")
    assert html =~ ~s(data-test="alert")
  end

  test "can hide the icon and use a rich title slot" do
    html =
      render_component(&Alert.alert/1,
        id: "plain",
        show_icon: false,
        title_slot: text_slot(:title_slot, "Rich title"),
        label: "Content"
      )

    refute html =~ "ar-alert-icon"
    assert html =~ "Rich title"
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
