defmodule ArcoLive.Dropdown do
  @moduledoc """
  Renders an Arco styled dropdown using `ArcoLive.Button` and `ArcoLive.Menu`.

  The trigger supports click and hover interactions. The menu retains native command,
  link, grouping, and submenu behavior, while the hook coordinates visibility and focus.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Menu, only: [menu: 1]

  @dropdown_triggers ~w(click hover)
  @dropdown_placements ~w(bl bottom br tl top tr)
  @dropdown_themes ~w(light dark)

  def dropdown_triggers, do: @dropdown_triggers
  def dropdown_placements, do: @dropdown_placements
  def dropdown_themes, do: @dropdown_themes

  attr(:id, :string, required: true, doc: "Unique root ID used for trigger and menu IDs.")

  attr(:label, :string,
    default: "更多操作",
    doc: "Plain trigger text and accessible name. Required for icon-only triggers."
  )

  attr(:items, :list,
    required: true,
    doc: "Menu item, group, separator, and nested submenu maps."
  )

  attr(:trigger, :string,
    values: @dropdown_triggers,
    default: "hover",
    doc: "Opens the menu on click or pointer hover."
  )

  attr(:placement, :string,
    values: @dropdown_placements,
    default: "bl",
    doc:
      "Positions the popup using Arco's bottom-left, bottom, bottom-right, top-left, top, or top-right."
  )

  attr(:variant, :string,
    values: ["default", "primary", "secondary", "outline", "dashed", "text"],
    default: "secondary",
    doc: "Controls the Button visual variant."
  )

  attr(:size, :string,
    values: ~w(mini small default large),
    default: "default",
    doc: "Controls the Button size."
  )

  attr(:theme, :string,
    values: @dropdown_themes,
    default: "light",
    doc: "Applies Arco light or dark menu colors."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the trigger and popup interaction.")

  attr(:icon_only, :boolean,
    default: false,
    doc: "Shows only the trigger icon and hides the label."
  )

  attr(:show_arrow, :boolean,
    default: true,
    doc: "Shows the down arrow on a non-icon-only trigger."
  )

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled open state. Nil uses `default_open` and local interaction."
  )

  attr(:default_open, :boolean,
    default: false,
    doc: "Opens the menu on initial mount when uncontrolled."
  )

  attr(:close_on_select, :boolean,
    default: true,
    doc: "Closes the popup after a leaf item is selected."
  )

  attr(:on_select, :string,
    default: nil,
    doc: "LiveView event forwarded from the selected Menu item."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the dropdown container.")

  slot(:trigger_content, doc: "Custom content displayed inside the Button trigger.")
  slot(:trigger_icon, doc: "Custom icon displayed in the trigger instead of the down arrow.")
  slot(:footer, doc: "Custom content displayed below the Menu inside the popup.")

  def dropdown(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-dropdown", class])
      |> assign(:style, custom_style)
      |> assign(:open, open)
      |> assign(:menu_label, assigns.label)

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      data-trigger={@trigger}
      data-placement={@placement}
      data-disabled={@disabled}
      data-open={to_string(@open)}
      data-close-on-select={to_string(@close_on_select)}
      data-on-open-change={@on_open_change}
      data-state={(@open && "open") || "closed"}
      phx-hook="ArcoLiveDropdown"
      {@rest}
    >
      <.button
        id={"#{@id}-trigger"}
        class="ar-dropdown-trigger"
        variant={@variant}
        size={@size}
        disabled={@disabled}
        icon_only={@icon_only}
        aria-label={@icon_only && @label}
        aria-haspopup="menu"
        aria-expanded={to_string(@open)}
        aria-controls={"#{@id}-menu"}
        data-part="trigger"
      >
        <:icon :if={@trigger_icon != []}>{render_slot(@trigger_icon)}</:icon>
        <:icon :if={@icon_only && @trigger_icon == []}><.icon name="more" /></:icon>
        <span :if={!@icon_only} class="ar-dropdown-trigger-label">
          {if @trigger_content == [], do: @label, else: render_slot(@trigger_content)}
        </span>
        <span
          :if={@show_arrow && !@icon_only && @trigger_icon == []}
          class="ar-dropdown-arrow"
          aria-hidden="true"
        >
          <.icon name="down" />
        </span>
      </.button>
      <div
        id={"#{@id}-menu"}
        class="ar-dropdown-positioner"
        data-part="positioner"
        data-placement={@placement}
        hidden={!@open}
      >
        <.menu
          id={"#{@id}-menu-content"}
          label={@menu_label}
          items={@items}
          theme={@theme}
          on_select={@on_select}
        />
        <div :if={@footer != []} class="ar-dropdown-footer">{render_slot(@footer)}</div>
      </div>
    </div>
    """
  end
end
