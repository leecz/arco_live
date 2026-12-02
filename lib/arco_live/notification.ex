defmodule ArcoLive.Notification do
  @moduledoc """
  Renders an Arco styled notification in a manual popover.

  Notifications support four viewport corners, titles, actions, status icons,
  automatic dismissal, and focus-safe timer pauses. Open notifications at the
  same position are stacked by the hook.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  @notification_statuses ~w(info success warning error normal)
  @notification_positions ~w(topLeft topRight bottomLeft bottomRight)

  def notification_statuses, do: @notification_statuses
  def notification_positions, do: @notification_positions

  attr(:id, :string, required: true, doc: "Unique notification ID used for the popover and hook.")
  attr(:title, :string, default: nil, doc: "Visible notification title.")

  attr(:label, :string,
    default: nil,
    doc: "Plain content. Use the default slot for rich content."
  )

  attr(:status, :string,
    values: @notification_statuses,
    default: "info",
    doc: "Applies the status icon and color. `normal` has no default icon."
  )

  attr(:position, :string,
    values: @notification_positions,
    default: "topRight",
    doc: "Places the notification at one of the four viewport corners."
  )

  attr(:duration, :integer,
    default: 3000,
    doc: "Automatic dismissal delay in milliseconds. Zero keeps the notification open."
  )

  attr(:show_icon, :boolean, default: true, doc: "Shows the status or custom icon.")
  attr(:closable, :boolean, default: true, doc: "Shows a keyboard-accessible close button.")
  attr(:close_label, :string, default: "关闭", doc: "Accessible name for the close button.")
  attr(:region_label, :string, default: "系统通知", doc: "Accessible notification region name.")
  attr(:open, :boolean, default: nil, doc: "Controlled visibility. Nil uses local interaction.")
  attr(:default_open, :boolean, default: true, doc: "Initial visibility when `open` is nil.")

  attr(:on_close, :string,
    default: nil,
    doc: "LiveView event with `id` and the dismissal `reason`."
  )

  attr(:on_open_change, :string, default: nil, doc: "LiveView event with `open` after changes.")
  attr(:rest, :global, doc: "Additional HTML attributes for the notification popover.")

  slot(:trigger, doc: "Content that opens the notification, such as an `ar_button`.")
  slot(:title_slot, doc: "Rich title content used instead of the title attribute.")
  slot(:icon, doc: "Custom icon replacing the default status icon.")
  slot(:close_icon, doc: "Custom icon displayed in the close button.")
  slot(:action, doc: "Actions displayed below the notification content.")
  slot(:inner_block, doc: "Rich notification content used when `label` is nil.")

  def notification(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-notification", class])
      |> assign(:open, open)
      |> assign(:status_icon, status_icon(assigns.status))
      |> assign(:has_title, not is_nil(assigns.title) || assigns.title_slot != [])

    ~H"""
    <div
      id={@id}
      class="ar-notification-root"
      role="region"
      aria-label={@region_label}
      data-open={to_string(@open)}
      data-duration={@duration}
      data-on-close={@on_close}
      data-on-open-change={@on_open_change}
      phx-hook="ArcoLiveNotification"
    >
      <div :if={@trigger != []} class="ar-notification-trigger" data-part="open">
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
          class="ar-notification-content"
          data-status={@status}
          role={if @status == "error", do: "alert", else: "status"}
          aria-atomic="true"
        >
          <span :if={@show_icon && (@status_icon || @icon != [])} class="ar-notification-icon">
            <.icon :if={@icon == [] && @status_icon} name={@status_icon} />
            {render_slot(@icon)}
          </span>
          <div class="ar-notification-body">
            <div :if={@has_title} class="ar-notification-title">
              {if @title_slot == [], do: @title, else: render_slot(@title_slot)}
            </div>
            <div class="ar-notification-text">
              {if is_nil(@label), do: render_slot(@inner_block), else: @label}
            </div>
            <div :if={@action != []} class="ar-notification-action">{render_slot(@action)}</div>
          </div>
          <.button
            :if={@closable}
            variant="text"
            size="small"
            icon_only={true}
            class="ar-notification-close"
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
  defp status_icon("normal"), do: nil
end
