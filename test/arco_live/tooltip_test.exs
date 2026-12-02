defmodule ArcoLive.TooltipTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Tooltip

  test "renders an accessible tooltip relationship and hover defaults" do
    html =
      render_component(&Tooltip.tooltip/1,
        id: "save-help",
        content: "Save your changes",
        inner_block: text_slot(:inner_block, ""),
        trigger_content: button_slot("Save")
      )

    assert html =~ ~s(phx-hook="ArcoLiveTooltip")
    assert html =~ ~s(data-part="trigger")
    assert html =~ ~s(id="save-help-content")
    assert html =~ ~s(role="tooltip")
    assert html =~ ~s(aria-hidden="true")
    assert html =~ "Save your changes"
    assert html =~ ~s(data-placement="top")
    assert html =~ ~s(data-trigger="hover")
    assert html =~ ~s(data-open-delay="200")
    assert html =~ ~s(data-close-delay="100")
    assert html =~ ~s(data-close-on-esc="true")
  end

  test "supports every placement and trigger mode" do
    for placement <- Tooltip.tooltip_placements() do
      html =
        render_component(&Tooltip.tooltip/1,
          id: "tooltip",
          content: "Help",
          placement: placement,
          trigger_content: button_slot("Trigger")
        )

      assert html =~ ~s(data-placement="#{placement}")
    end

    for trigger <- Tooltip.tooltip_triggers() do
      assert render_component(&Tooltip.tooltip/1,
               id: "tooltip",
               content: "Help",
               trigger: trigger,
               trigger_content: button_slot("Trigger")
             ) =~ ~s(data-trigger="#{trigger}")
    end
  end

  test "supports controlled visibility, mini, custom color, and delays" do
    html =
      render_component(&Tooltip.tooltip/1,
        id: "custom",
        content: "Custom",
        open: true,
        mini: true,
        color: "#722ED1",
        open_delay: 0,
        close_delay: 300,
        on_open_change: "visibility",
        trigger_content: button_slot("Trigger")
      )

    assert html =~ ~s(data-open="true")
    refute html =~ ~r/data-part="positioner"[^>]*hidden/
    assert html =~ ~s(data-mini="true")
    assert html =~ "--ar-tooltip-bg: #722ED1"
    assert html =~ ~s(data-open-delay="0")
    assert html =~ ~s(data-close-delay="300")
    assert html =~ ~s(data-on-open-change="visibility")
  end

  test "renders rich content and merges root attributes" do
    html =
      render_component(&Tooltip.tooltip/1,
        id: "rich",
        inner_block: text_slot(:inner_block, "Rich tooltip content"),
        trigger_content: button_slot("Trigger"),
        class: "custom-tooltip",
        "data-test": "tooltip"
      )

    assert html =~ "Rich tooltip content"
    assert html =~ ~s(class="ar-tooltip custom-tooltip")
    assert html =~ ~s(data-test="tooltip")
  end

  test "forwards dismissal and hover settings" do
    html =
      render_component(&Tooltip.tooltip/1,
        id: "settings",
        content: "Help",
        close_on_esc: false,
        close_on_blur: false,
        popup_hover_stay: false,
        disabled: true,
        trigger_content: button_slot("Trigger")
      )

    assert html =~ ~s(data-close-on-esc="false")
    assert html =~ ~s(data-close-on-blur="false")
    assert html =~ ~s(data-popup-hover-stay="false")
    assert html =~ ~s(data-disabled="true")
  end

  defp button_slot(content) do
    [
      %{
        __slot__: :trigger_content,
        inner_block: fn _, _ -> Phoenix.HTML.raw("<button>#{content}</button>") end
      }
    ]
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
