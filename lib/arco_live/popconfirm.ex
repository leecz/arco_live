defmodule ArcoLive.Popconfirm do
  @moduledoc """
  Renders an Arco styled confirmation popover using native `<dialog popover>`.

  The hook manages controlled visibility, viewport-aware positioning, light
  dismissal, Escape, focus restoration, and confirmation/cancellation events.
  Default actions use `ArcoLive.Button`.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]

  @popconfirm_placements ~w(top tl tr bottom bl br left lt lb right rt rb)

  def popconfirm_placements, do: @popconfirm_placements

  attr(:id, :string, required: true, doc: "Unique popconfirm ID used for the trigger and dialog.")
  attr(:title, :string, default: "确认操作", doc: "Confirmation title.")

  attr(:content, :string,
    default: nil,
    doc: "Plain explanatory content. Use the default slot for rich content."
  )

  attr(:placement, :string,
    values: @popconfirm_placements,
    default: "top",
    doc: "Preferred position relative to the trigger; flips at viewport edges."
  )

  attr(:disabled, :boolean, default: false, doc: "Prevents the popconfirm from opening.")
  attr(:default_open, :boolean, default: false, doc: "Opens the popconfirm on initial mount.")
  attr(:open, :boolean, default: nil, doc: "Controlled visibility. Nil uses local interaction.")
  attr(:auto_focus, :boolean, default: true, doc: "Focuses the cancel button when opened.")

  attr(:close_on_esc, :boolean,
    default: true,
    doc: "Closes the popconfirm when Escape is pressed."
  )

  attr(:close_on_mask_click, :boolean, default: true, doc: "Closes on outside interaction.")
  attr(:ok_text, :string, default: "确定", doc: "Text for the confirmation button.")
  attr(:cancel_text, :string, default: "取消", doc: "Text for the cancellation button.")

  attr(:ok_variant, :string,
    default: "primary",
    doc: "Button variant for the confirmation action."
  )

  attr(:ok_status, :string,
    default: "default",
    doc: "Semantic status for the confirmation button."
  )

  attr(:ok_loading, :boolean, default: false, doc: "Shows the confirmation button loading state.")
  attr(:close_on_ok, :boolean, default: true, doc: "Closes after the confirmation action.")
  attr(:close_on_cancel, :boolean, default: true, doc: "Closes after the cancellation action.")
  attr(:on_ok, :string, default: nil, doc: "LiveView event emitted after confirmation.")
  attr(:on_cancel, :string, default: nil, doc: "LiveView event with the dismissal `reason`.")
  attr(:on_open_change, :string, default: nil, doc: "LiveView event with `open` after changes.")
  attr(:rest, :global, doc: "Additional HTML attributes for the popconfirm container.")

  slot(:trigger, required: true, doc: "Trigger content that opens the confirmation dialog.")
  slot(:title_slot, doc: "Rich title content used instead of the title attribute.")
  slot(:icon, doc: "Custom title icon replacing the default warning icon.")
  slot(:inner_block, doc: "Rich explanatory content used instead of the content attribute.")
  slot(:footer, doc: "Custom footer replacing the default confirmation actions.")

  def popconfirm(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open
    has_content = not is_nil(assigns.content) || assigns.inner_block != []

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-popconfirm", class])
      |> assign(:open, open)
      |> assign(:has_content, has_content)

    ~H"""
    <div
      id={@id}
      class={@class}
      data-placement={@placement}
      data-open={to_string(@open)}
      data-disabled={to_string(@disabled)}
      data-auto-focus={to_string(@auto_focus)}
      data-close-on-esc={to_string(@close_on_esc)}
      data-close-on-mask-click={to_string(@close_on_mask_click)}
      data-close-on-ok={to_string(@close_on_ok)}
      data-close-on-cancel={to_string(@close_on_cancel)}
      data-on-ok={@on_ok}
      data-on-cancel={@on_cancel}
      data-on-open-change={@on_open_change}
      data-state={(@open && "open") || "closed"}
      phx-hook="ArcoLivePopconfirm"
      {@rest}
    >
      <span
        class="ar-popconfirm-trigger"
        data-part="trigger"
        aria-expanded={to_string(@open)}
        aria-controls={"#{@id}-panel"}
      >
        {render_slot(@trigger)}
      </span>
      <dialog
        id={"#{@id}-panel"}
        class="ar-popconfirm-panel"
        popover="auto"
        aria-labelledby={"#{@id}-title"}
        data-placement={@placement}
        data-part="panel"
      >
        <span class="ar-popconfirm-arrow" aria-hidden="true"></span>
        <div class="ar-popconfirm-wrapper">
          <div class="ar-popconfirm-title" data-has-content={@has_content}>
            <span class="ar-popconfirm-title-icon">
              <.icon :if={@icon == []} name="exclamation_circle_fill" />
              {render_slot(@icon)}
            </span>
            <div id={"#{@id}-title"} class="ar-popconfirm-title-text">
              {if @title_slot == [], do: @title, else: render_slot(@title_slot)}
            </div>
          </div>
          <div :if={@has_content} class="ar-popconfirm-inner-content">
            {if is_nil(@content), do: render_slot(@inner_block), else: @content}
          </div>
          <div :if={@footer != []} class="ar-popconfirm-btn">{render_slot(@footer)}</div>
          <div :if={@footer == []} class="ar-popconfirm-btn">
            <.button size="mini" variant="secondary" label={@cancel_text} data-part="cancel" />
            <.button
              size="mini"
              variant={@ok_variant}
              status={@ok_status}
              label={@ok_text}
              loading={@ok_loading}
              data-part="ok"
            />
          </div>
        </div>
      </dialog>
    </div>
    """
  end
end
