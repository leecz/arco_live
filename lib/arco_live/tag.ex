defmodule ArcoLive.Tag do
  @moduledoc """
  Renders an Arco styled tag with color, size, close, and check interactions.

  `visible` and `checked` accept LiveView updates. Closing and checking provide
  immediate local feedback and emit optional LiveView events.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  @tag_variants ~w(light solid outline)
  @tag_sizes ~w(small default medium large)
  @tag_colors ~w(default primary success warning danger red orange green arcoblue)

  def tag_variants, do: @tag_variants
  def tag_sizes, do: @tag_sizes
  def tag_colors, do: @tag_colors

  attr(:id, :string, default: nil, doc: "Optional stable DOM ID.")

  attr(:label, :string,
    default: nil,
    doc: "Plain text content. Use the default slot for rich content."
  )

  attr(:color, :string,
    default: "default",
    doc: "Named palette color or a custom CSS color such as `#7c3aed`."
  )

  attr(:variant, :string,
    values: @tag_variants,
    default: "light",
    doc: "Controls light, solid, or outlined visual treatment."
  )

  attr(:size, :string,
    values: @tag_sizes,
    default: "default",
    doc: "Controls tag height and text size."
  )

  attr(:bordered, :boolean, default: false, doc: "Shows a border around the tag.")
  attr(:visible, :boolean, default: true, doc: "Controls whether the tag is visible.")
  attr(:closable, :boolean, default: false, doc: "Shows a close button.")
  attr(:close_label, :string, default: "关闭", doc: "Accessible name for the close button.")
  attr(:checkable, :boolean, default: false, doc: "Allows toggling the tag's checked state.")

  attr(:checked, :any,
    default: nil,
    doc: "Controlled checked state. Nil uses `default_checked` and local interaction."
  )

  attr(:default_checked, :boolean,
    default: false,
    doc: "Initial checked state when `checked` is nil."
  )

  attr(:disabled, :boolean,
    default: false,
    doc: "Disables checking and closing."
  )

  attr(:on_close, :string, default: nil, doc: "LiveView event emitted after the tag closes.")
  attr(:on_check, :string, default: nil, doc: "LiveView event with the new checked state.")
  attr(:rest, :global, doc: "Additional HTML attributes and LiveView bindings.")

  slot(:icon, doc: "Icon displayed before the tag content.")
  slot(:close_icon, doc: "Custom icon displayed in the close button.")
  slot(:inner_block, doc: "Rich tag content used when `label` is nil.")

  def tag(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    custom_color = assigns.color not in @tag_colors

    checked =
      if assigns.checkable do
        if is_nil(assigns.checked), do: assigns.default_checked, else: assigns.checked
      else
        true
      end

    style =
      [
        custom_color && "--ar-tag-custom-color: #{assigns.color}",
        custom_style
      ]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-tag", class])
      |> assign(:custom_color, custom_color)
      |> assign(:checked, checked)
      |> assign(:style, if(style == "", do: nil, else: style))

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      hidden={!@visible}
      role={@checkable && "button"}
      tabindex={@checkable && !@disabled && "0"}
      aria-pressed={@checkable && to_string(@checked)}
      aria-disabled={(@checkable || @closable) && to_string(@disabled)}
      data-color={@color}
      data-variant={@variant}
      data-size={@size}
      data-bordered={@bordered}
      data-visible={@visible}
      data-checked={@checked}
      data-checkable={@checkable}
      data-disabled={@disabled}
      data-custom-color={@custom_color}
      data-on-close={@on_close}
      data-on-check={@on_check}
      phx-hook="ArcoLiveTag"
      {@rest}
    >
      <span :if={@icon != []} class="ar-tag-icon">{render_slot(@icon)}</span>
      <span class="ar-tag-content">
        {if is_nil(@label), do: render_slot(@inner_block), else: @label}
      </span>
      <button
        :if={@closable}
        type="button"
        class="ar-tag-close"
        disabled={@disabled}
        aria-label={@close_label}
        data-part="close"
      >
        <.icon :if={@close_icon == []} name="close" />
        {if @close_icon != [], do: render_slot(@close_icon)}
      </button>
    </div>
    """
  end
end
