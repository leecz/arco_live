defmodule ArcoLive.Message do
  @moduledoc """
  Renders an Arco styled transient message in a manual popover.

  The hook manages local and controlled visibility, automatic dismissal, focus-safe
  timer pauses, and optional trigger content. It uses native popover behavior with
  a non-top-layer fallback when the Popover API is unavailable.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  @message_statuses ~w(info success warning error loading normal)
  @message_positions ~w(top bottom)

  def message_statuses, do: @message_statuses
  def message_positions, do: @message_positions

  attr(:id, :string, required: true, doc: "Unique message ID used for the popover and hook.")

  attr(:status, :string,
    values: @message_statuses,
    default: "info",
    doc: "Applies the status icon and color. `normal` has no default icon."
  )

  attr(:label, :string,
    default: nil,
    doc: "Plain content. Use the default slot for rich content."
  )

  attr(:position, :string,
    values: @message_positions,
    default: "top",
    doc: "Places the message at the top or bottom center of the viewport."
  )

  attr(:duration, :integer,
    default: 3000,
    doc: "Automatic dismissal delay in milliseconds. Zero keeps the message open."
  )

  attr(:show_icon, :boolean, default: true, doc: "Shows the status or custom icon.")
  attr(:closable, :boolean, default: true, doc: "Shows a keyboard-accessible close button.")
  attr(:close_label, :string, default: "关闭", doc: "Accessible name for the close button.")

  attr(:region_label, :string,
    default: "消息通知",
    doc: "Accessible name for the notification region."
  )

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled visibility. Nil uses `default_open` and local interaction."
  )

  attr(:default_open, :boolean, default: true, doc: "Initial visibility when `open` is nil.")

  attr(:on_close, :string,
    default: nil,
    doc: "LiveView event with `id` and the dismissal `reason`."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the message popover.")

  slot(:trigger, doc: "Content that opens the message, such as an `ar_button`.")
  slot(:icon, doc: "Custom icon replacing the default status icon.")
  slot(:close_icon, doc: "Custom icon displayed in the close button.")
  slot(:inner_block, doc: "Rich message content used when `label` is nil.")

  def message(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-message", class])
      |> assign(:open, open)
      |> assign(:status_icon, status_icon(assigns.status))

    ~H"""
    <div
      id={@id}
      class="ar-message-root"
      role="region"
      aria-label={@region_label}
      data-open={to_string(@open)}
      data-duration={@duration}
      data-on-close={@on_close}
      data-on-open-change={@on_open_change}
      phx-hook="ArcoLiveMessage"
    >
      <div :if={@trigger != []} class="ar-message-trigger" data-part="open">
        {render_slot(@trigger)}
      </div>
      <div
        id={"#{@id}-notice"}
        class={@class}
        popover="manual"
        hidden={!@open}
        data-position={@position}
        data-state={(@open && "open") || "closed"}
        {@rest}
      >
        <div
          class="ar-message-content"
          data-status={@status}
          role={if @status == "error", do: "alert", else: "status"}
          aria-atomic="true"
        >
          <span :if={@show_icon && (@status_icon || @icon != [])} class="ar-message-icon">
            <.icon :if={@icon == [] && @status_icon} name={@status_icon} spin={@status == "loading"} />
            {render_slot(@icon)}
          </span>
          <span class="ar-message-text">
            {if is_nil(@label), do: render_slot(@inner_block), else: @label}
          </span>
          <.button
            :if={@closable}
            variant="text"
            size="small"
            icon_only={true}
            class="ar-message-close"
            aria-label={@close_label}
            data-part="close"
            popovertarget={"#{@id}-notice"}
            popovertargetaction="hide"
          >
            <:icon>
              <.icon :if={@close_icon == []} name="close" />
              {render_slot(@close_icon)}
            </:icon>
          </.button>
        </div>
      </div>
    </div>
    """
  end

  defp status_icon("info"), do: "info_circle_fill"
  defp status_icon("success"), do: "check_circle_fill"
  defp status_icon("warning"), do: "exclamation_circle_fill"
  defp status_icon("error"), do: "close_circle_fill"
  defp status_icon("loading"), do: "loading"
  defp status_icon("normal"), do: nil
end
