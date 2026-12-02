defmodule ArcoLive.Button do
  @moduledoc """
  Renders an Arco styled button or link button.

  Use `variant` for visual emphasis and keep the native `type` attribute for
  form behavior. Loading buttons prevent activation through the `ArcoLiveButton`
  hook while remaining focusable.
  """

  use Phoenix.Component

  @button_variants ~w(primary secondary outline dashed text)
  @button_statuses ~w(success warning danger)
  @button_sizes ~w(mini small medium large)
  @button_shapes ~w(square circle round)

  def button_variants, do: @button_variants
  def button_statuses, do: @button_statuses
  def button_sizes, do: @button_sizes
  def button_shapes, do: @button_shapes

  attr(:variant, :string,
    values: ["default" | @button_variants],
    default: "default",
    doc: "Controls the visual emphasis. `default` is equivalent to `secondary`."
  )

  attr(:status, :string,
    values: ["default" | @button_statuses],
    default: "default",
    doc: "Applies a success, warning, or danger color scheme."
  )

  attr(:size, :string,
    values: @button_sizes,
    default: "medium",
    doc: "Controls the button height, padding, and text size."
  )

  attr(:shape, :string,
    values: @button_shapes,
    default: "square",
    doc: "Controls whether the button is square, circular, or fully rounded."
  )

  attr(:label, :string,
    default: nil,
    doc: "Renders plain text without requiring a default slot."
  )

  attr(:href, :any, default: nil, doc: "Uses traditional browser navigation to the destination.")
  attr(:navigate, :string, default: nil, doc: "Navigates to another LiveView.")
  attr(:patch, :string, default: nil, doc: "Patches the current LiveView.")

  attr(:target, :string,
    default: nil,
    doc: "Sets the native link target when the button is a link."
  )

  attr(:disabled, :boolean,
    default: false,
    doc: "Disables the native button or removes navigation from a link."
  )

  attr(:loading, :boolean,
    default: false,
    doc: "Shows a spinner, replaces the icon, and prevents activation."
  )

  attr(:loading_fixed_width, :boolean,
    default: false,
    doc: "Keeps the button width stable when loading begins."
  )

  attr(:icon_only, :boolean,
    default: false,
    doc: "Renders only the icon with equal width and height. Provide an `aria-label`."
  )

  attr(:long, :boolean,
    default: false,
    doc: "Makes the button fill the available inline width."
  )

  attr(:auto_insert_space, :boolean,
    default: true,
    doc: "Adds spacing between two Chinese characters using the `ArcoLiveButton` hook."
  )

  attr(:type, :string,
    values: ~w(button submit reset),
    default: "button",
    doc: "Sets the native button type."
  )

  attr(:rest, :global,
    include:
      ~w(phx-click phx-value-id phx-value-ref phx-value-upload form name value popovertarget popovertargetaction),
    doc: "Additional HTML attributes and LiveView bindings."
  )

  slot(:icon, doc: "Icon displayed before the label. Loading replaces it with a spinner.")
  slot(:inner_block, doc: "Rich content used when `label` is not provided.")

  def button(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    inner_block = if is_nil(assigns.label), do: render_inner_block(assigns)
    inner_block_blank = blank_inner_block?(assigns, inner_block)

    icon_only =
      assigns.icon_only ||
        (is_nil(assigns.label) && inner_block_blank && assigns.icon != [])

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-button", class])
      |> assign(:link, not is_nil(assigns.href || assigns.navigate || assigns.patch))
      |> assign(
        :variant,
        if(assigns.variant == "default", do: "secondary", else: assigns.variant)
      )
      |> assign(:inner_block, inner_block)
      |> assign(:inner_block_blank, inner_block_blank)
      |> assign(:icon_only, icon_only)
      |> assign(:aria_busy, to_string(assigns.loading))
      |> assign(:aria_disabled, state_attr(assigns.disabled || assigns.loading))
      |> assign(:data_loading, state_attr(assigns.loading))
      |> assign(:data_disabled, state_attr(assigns.disabled))
      |> assign(:data_long, state_attr(assigns.long))
      |> assign(:data_icon_only, state_attr(icon_only))
      |> assign(:data_loading_fixed_width, state_attr(assigns.loading_fixed_width))
      |> assign(:data_auto_insert_space, if(assigns.auto_insert_space, do: nil, else: "false"))

    ~H"""
    <a
      :if={@link && @disabled}
      class={@class}
      target={@target}
      data-variant={@variant}
      data-status={@status}
      data-size={@size}
      data-shape={@shape}
      data-loading={@data_loading}
      data-disabled={@data_disabled}
      data-long={@data_long}
      data-icon-only={@data_icon_only}
      data-loading-fixed-width={@data_loading_fixed_width}
      data-auto-insert-space={@data_auto_insert_space}
      aria-busy={@aria_busy}
      aria-disabled={@aria_disabled}
      phx-hook="ArcoLiveButton"
      {@rest}
    >
      <.button_content
        loading={@loading}
        icon={@icon}
        icon_only={@icon_only}
        label={@label}
        inner_block={@inner_block}
        inner_block_blank={@inner_block_blank}
      />
    </a>
    <.link
      :if={@link && !@disabled}
      class={@class}
      href={@href}
      navigate={@navigate}
      patch={@patch}
      target={@target}
      data-variant={@variant}
      data-status={@status}
      data-size={@size}
      data-shape={@shape}
      data-loading={@data_loading}
      data-disabled={@data_disabled}
      data-long={@data_long}
      data-icon-only={@data_icon_only}
      data-loading-fixed-width={@data_loading_fixed_width}
      data-auto-insert-space={@data_auto_insert_space}
      aria-busy={@aria_busy}
      aria-disabled={@aria_disabled}
      phx-hook="ArcoLiveButton"
      {@rest}
    >
      <.button_content
        loading={@loading}
        icon={@icon}
        icon_only={@icon_only}
        label={@label}
        inner_block={@inner_block}
        inner_block_blank={@inner_block_blank}
      />
    </.link>
    <button
      :if={!@link}
      class={@class}
      type={@type}
      disabled={@disabled}
      data-variant={@variant}
      data-status={@status}
      data-size={@size}
      data-shape={@shape}
      data-loading={@data_loading}
      data-disabled={@data_disabled}
      data-long={@data_long}
      data-icon-only={@data_icon_only}
      data-loading-fixed-width={@data_loading_fixed_width}
      data-auto-insert-space={@data_auto_insert_space}
      aria-busy={@aria_busy}
      aria-disabled={@aria_disabled}
      phx-hook="ArcoLiveButton"
      {@rest}
    >
      <.button_content
        loading={@loading}
        icon={@icon}
        icon_only={@icon_only}
        label={@label}
        inner_block={@inner_block}
        inner_block_blank={@inner_block_blank}
      />
    </button>
    """
  end

  defp blank_inner_block?(%{label: label}, _rendered) when not is_nil(label), do: false
  defp blank_inner_block?(%{inner_block: []}, _rendered), do: true
  defp blank_inner_block?(%{icon_only: true}, _rendered), do: false
  defp blank_inner_block?(%{icon: []}, _rendered), do: false

  defp blank_inner_block?(_assigns, rendered) do
    rendered
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> String.trim()
    |> Kernel.==("")
  end

  defp state_attr(true), do: "true"
  defp state_attr(false), do: nil

  defp render_inner_block(assigns) do
    ~H"{render_slot(@inner_block)}"
  end

  defp button_content(assigns) do
    ~H"""
    <span :if={@loading} class="ar-button-spinner" aria-hidden="true"></span>
    <span :if={!@loading && @icon != []} class="ar-button-icon">
      {render_slot(@icon)}
    </span>
    <span :if={!@icon_only && (!@inner_block_blank || not is_nil(@label))} class="ar-button-label">
      {if is_nil(@label), do: @inner_block, else: @label}
    </span>
    """
  end
end
