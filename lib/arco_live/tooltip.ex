defmodule ArcoLive.Tooltip do
  @moduledoc """
  Renders an Arco styled, non-interactive tooltip.

  Hover and keyboard focus expose supplemental text through `role="tooltip"` and
  `aria-describedby`. The hook manages delays, Escape dismissal, hoverable content,
  viewport collision flipping, and controlled visibility without moving focus.
  """

  use Phoenix.Component

  @tooltip_placements ~w(top tl tr bottom bl br left lt lb right rt rb)
  @tooltip_triggers ~w(hover click focus)

  def tooltip_placements, do: @tooltip_placements
  def tooltip_triggers, do: @tooltip_triggers

  attr(:id, :string, required: true, doc: "Unique tooltip ID used for ARIA relationships.")

  attr(:content, :string,
    default: nil,
    doc: "Plain tooltip text. Use the default slot for rich content."
  )

  attr(:placement, :string,
    values: @tooltip_placements,
    default: "top",
    doc: "Preferred position relative to the trigger; flips when the viewport lacks space."
  )

  attr(:trigger, :string,
    values: @tooltip_triggers,
    default: "hover",
    doc: "Opens on hover and focus, click, or focus only."
  )

  attr(:mini, :boolean, default: false, doc: "Uses compact vertical padding.")
  attr(:color, :string, default: nil, doc: "Custom tooltip and arrow background CSS color.")
  attr(:disabled, :boolean, default: false, doc: "Prevents the tooltip from opening.")
  attr(:default_open, :boolean, default: false, doc: "Shows the tooltip on initial mount.")

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled visibility. Nil uses `default_open` and local interaction."
  )

  attr(:open_delay, :integer, default: 200, doc: "Delay before opening in milliseconds.")
  attr(:close_delay, :integer, default: 100, doc: "Delay before closing in milliseconds.")

  attr(:close_on_esc, :boolean,
    default: true,
    doc: "Dismisses the tooltip when Escape is pressed."
  )

  attr(:close_on_blur, :boolean, default: true, doc: "Closes when trigger focus leaves.")

  attr(:popup_hover_stay, :boolean,
    default: true,
    doc: "Keeps the tooltip open while the pointer is over its content."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the tooltip container.")

  slot(:trigger_content, required: true, doc: "The element that owns the tooltip description.")
  slot(:inner_block, doc: "Rich non-interactive tooltip content used instead of `content`.")

  def tooltip(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    style =
      [assigns.color && "--ar-tooltip-bg: #{assigns.color}", custom_style]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-tooltip", class])
      |> assign(:style, style)
      |> assign(:open, open)

    ~H"""
    <div
      id={@id}
      class={@class}
      data-placement={@placement}
      data-trigger={@trigger}
      data-open={to_string(@open)}
      data-open-delay={@open_delay}
      data-close-delay={@close_delay}
      data-disabled={to_string(@disabled)}
      data-close-on-esc={to_string(@close_on_esc)}
      data-close-on-blur={to_string(@close_on_blur)}
      data-popup-hover-stay={to_string(@popup_hover_stay)}
      data-on-open-change={@on_open_change}
      data-state={(@open && "open") || "closed"}
      phx-hook="ArcoLiveTooltip"
      {@rest}
    >
      <span class="ar-tooltip-trigger" data-part="trigger">{render_slot(@trigger_content)}</span>
      <div
        id={"#{@id}-content"}
        class="ar-tooltip-positioner"
        style={@style}
        role="tooltip"
        aria-hidden={to_string(!@open)}
        hidden={!@open}
        data-placement={@placement}
        data-mini={to_string(@mini)}
        data-part="positioner"
      >
        <span class="ar-tooltip-arrow" aria-hidden="true"></span>
        <div class="ar-tooltip-content">
          {if is_nil(@content), do: render_slot(@inner_block), else: @content}
        </div>
      </div>
    </div>
    """
  end
end
