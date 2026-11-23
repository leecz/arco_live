defmodule ArcoLive.SwitchTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Switch
  alias Phoenix.HTML.FormField

  test "renders a native switch with an associated label" do
    html =
      render_component(&Switch.switch/1,
        id: "notifications",
        name: "notifications",
        label: "Enable notifications"
      )

    assert html =~ ~s(id="notifications-root")
    assert html =~ ~r/<label[^>]*for="notifications"/
    assert html =~ ~s(type="checkbox")
    assert html =~ "switch"
    assert html =~ ~s(role="switch")
    assert html =~ "Enable notifications"
    assert html =~ ~s(phx-hook="ArcoLiveSwitch")
    assert html =~ ~s(type="hidden" name="notifications" value="false")
  end

  test "renders checked, disabled, and required states" do
    html =
      render_component(&Switch.switch/1,
        name: "notifications",
        label: "Notifications",
        checked: true,
        disabled: true,
        required: true
      )

    assert html =~ "checked"
    assert html =~ ~r/<input[^>]*disabled/
    assert html =~ "required"
    assert html =~ "ar-switch-required"
    refute html =~ "ar-switch-spinner"
  end

  test "supports every size and variant" do
    for size <- Switch.switch_sizes() do
      assert render_component(&Switch.switch/1, size: size) =~ ~s(data-size="#{size}")
    end

    for variant <- Switch.switch_variants() do
      assert render_component(&Switch.switch/1, variant: variant) =~
               ~s(data-variant="#{variant}")
    end
  end

  test "renders checked and unchecked text and icons" do
    html =
      render_component(&Switch.switch/1,
        checked_text: "ON",
        unchecked_text: "OFF",
        checked_icon: text_slot(:checked_icon, "✓"),
        unchecked_icon: text_slot(:unchecked_icon, "×")
      )

    assert html =~ "ON"
    assert html =~ "OFF"
    assert html =~ "✓"
    assert html =~ "×"
  end

  test "shows a loading spinner and prevents activation" do
    html = render_component(&Switch.switch/1, loading: true)
    assert html =~ "ar-switch-spinner"
    assert html =~ "disabled"
    assert html =~ ~s(data-loading)
  end

  test "derives assigns from a Phoenix form field" do
    field = %FormField{
      id: "user_notifications",
      name: "user[notifications]",
      value: "true",
      errors: [],
      field: :notifications,
      form: nil
    }

    html = render_component(&Switch.switch/1, field: field, label: "Notifications")

    assert html =~ ~s(id="user_notifications")
    assert html =~ ~s(name="user[notifications]")
    assert html =~ "checked"
  end

  test "links description and forwards root presentation attributes" do
    html =
      render_component(&Switch.switch/1,
        id: "dark-mode",
        name: "dark_mode",
        description: "Use a darker color scheme",
        class: "theme-switch",
        style: "margin:0",
        dir: "rtl",
        "phx-change": "toggle"
      )

    assert html =~ ~s(aria-describedby="dark-mode-description")
    assert html =~ "Use a darker color scheme"
    assert html =~ ~s(class="ar-switch theme-switch")
    assert html =~ "margin:0"
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(phx-change="toggle")
  end

  test "exposes public enums" do
    assert Switch.switch_sizes() == ~w(small default)
    assert Switch.switch_variants() == ~w(circle round line)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
