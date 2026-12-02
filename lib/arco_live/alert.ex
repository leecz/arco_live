defmodule ArcoLive.Alert do
  @moduledoc """
  Renders an Arco styled inline alert with status, title, actions, and dismissal.

  Closing provides immediate local feedback and emits optional LiveView events.
  Default icons and the close control use `ArcoLive.Icon` and `ArcoLive.Button`.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  @alert_statuses ~w(info success warning error)

  def alert_statuses, do: @alert_statuses

  attr(:id, :string, required: true, doc: "Unique alert ID used by the interaction hook.")

  attr(:status, :string,
    values: @alert_statuses,
    default: "info",
    doc: "Applies the info, success, warning, or error color scheme and icon."
  )

  attr(:title, :string, default: nil, doc: "Optional title displayed above the alert content.")

  attr(:label, :string,
    default: nil,
    doc: "Plain content. Use the default slot for rich content."
  )

  attr(:show_icon, :boolean, default: true, doc: "Shows the status or custom icon.")
  attr(:closable, :boolean, default: false, doc: "Shows a close button.")
  attr(:close_label, :string, default: "关闭", doc: "Accessible name for the close button.")

  attr(:banner, :boolean,
    default: false,
    doc: "Removes the border radius for a full-width page banner."
  )

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled visibility. Nil uses `default_open` and local interaction."
  )

  attr(:default_open, :boolean, default: true, doc: "Initial visibility when `open` is nil.")
  attr(:on_close, :string, default: nil, doc: "LiveView event emitted after the alert closes.")

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the alert element.")

  slot(:title_slot, doc: "Rich title content used instead of the title attribute.")
  slot(:icon, doc: "Custom icon replacing the default status icon.")
  slot(:close_icon, doc: "Custom icon displayed in the close button.")
  slot(:action, doc: "Actions displayed after the alert content.")
  slot(:inner_block, doc: "Rich alert content used when `label` is nil.")

  def alert(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open
    with_title = not is_nil(assigns.title) || assigns.title_slot != []

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-alert", class])
      |> assign(:open, open)
      |> assign(:with_title, with_title)
      |> assign(:status_icon, status_icon(assigns.status))

    ~H"""
    <div
      id={@id}
      class={@class}
      role="alert"
      hidden={!@open}
      data-status={@status}
      data-with-title={to_string(@with_title)}
      data-banner={to_string(@banner)}
      data-open={to_string(@open)}
      data-state={(@open && "open") || "closed"}
      data-on-close={@on_close}
      data-on-open-change={@on_open_change}
      phx-hook="ArcoLiveAlert"
      {@rest}
    >
      <span :if={@show_icon} class="ar-alert-icon" aria-hidden="true">
        <.icon :if={@icon == [] && @status_icon} name={@status_icon} />
        {render_slot(@icon)}
      </span>
      <div class="ar-alert-content-wrapper">
        <div :if={@with_title} class="ar-alert-title">
          {if @title_slot == [], do: @title, else: render_slot(@title_slot)}
        </div>
        <div :if={not is_nil(@label) || @inner_block != []} class="ar-alert-content">
          {if is_nil(@label), do: render_slot(@inner_block), else: @label}
        </div>
      </div>
      <div :if={@action != []} class="ar-alert-action">{render_slot(@action)}</div>
      <.button
        :if={@closable}
        variant="text"
        size="small"
        icon_only={true}
        class="ar-alert-close"
        aria-label={@close_label}
        data-part="close"
      >
        <:icon>
          <.icon :if={@close_icon == []} name="close" />
          {render_slot(@close_icon)}
        </:icon>
      </.button>
    </div>
    """
  end

  defp status_icon("info"), do: "info_circle_fill"
  defp status_icon("success"), do: "check_circle_fill"
  defp status_icon("warning"), do: "exclamation_circle_fill"
  defp status_icon("error"), do: "close_circle_fill"
end
