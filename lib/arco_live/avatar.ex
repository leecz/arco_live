defmodule ArcoLive.Avatar do
  @moduledoc """
  Renders Arco styled image, text, and icon avatars plus stacked avatar groups.

  Image avatars reuse `ArcoLive.Image` without preview. Failed images fall back to
  the supplied text, icon, or custom content. Interactive triggers use native
  buttons and group overflow uses `ArcoLive.Tooltip`.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Image, only: [image: 1]
  import ArcoLive.Tooltip, only: [tooltip: 1]

  @avatar_shapes ~w(circle square)
  @avatar_trigger_types ~w(button mask)
  @avatar_keys [
    :id,
    :label,
    :src,
    :alt,
    :icon,
    :size,
    :shape,
    :auto_fix_font_size,
    :srcset,
    :sizes,
    :loading,
    :decoding,
    :fetchpriority,
    :trigger_icon,
    :trigger_type,
    :trigger_label,
    :disabled,
    :on_click,
    :on_error,
    :inner_block,
    :trigger,
    :class,
    :style
  ]

  def avatar_shapes, do: @avatar_shapes
  def avatar_trigger_types, do: @avatar_trigger_types

  attr(:id, :string, required: true, doc: "Unique avatar ID used by the image and hooks.")
  attr(:src, :string, default: nil, doc: "Optional avatar image source.")

  attr(:label, :string,
    default: nil,
    doc: "Plain text shown without an image or after an image error."
  )

  attr(:alt, :string,
    default: nil,
    doc: "Accessible avatar name. Defaults to label; an empty string marks it decorative."
  )

  attr(:icon, :string,
    default: nil,
    doc: "Built-in fallback icon when label and custom content are absent. Defaults to user."
  )

  attr(:size, :any,
    default: nil,
    doc: "Avatar width and height in pixels or as a CSS size. Defaults to 40px."
  )

  attr(:shape, :string,
    values: @avatar_shapes,
    default: "circle",
    doc: "Uses a circular or rounded-square outline."
  )

  attr(:auto_fix_font_size, :boolean,
    default: true,
    doc: "Scales overflowing fallback text to fit inside the avatar."
  )

  attr(:srcset, :string, default: nil, doc: "Native responsive avatar image candidates.")
  attr(:sizes, :string, default: nil, doc: "Native responsive source sizes used with srcset.")
  attr(:loading, :string, values: ~w(eager lazy), default: "eager", doc: "Native image loading.")

  attr(:decoding, :string,
    values: ~w(sync async auto),
    default: "async",
    doc: "Native decode hint."
  )

  attr(:fetchpriority, :string,
    values: ~w(high low auto),
    default: "auto",
    doc: "Native image fetch priority."
  )

  attr(:trigger_icon, :string,
    default: nil,
    doc: "Built-in icon for the interactive avatar trigger."
  )

  attr(:trigger_type, :string,
    values: @avatar_trigger_types,
    default: "button",
    doc: "Displays the trigger as a corner button or full avatar mask."
  )

  attr(:trigger_label, :string, default: "编辑头像", doc: "Accessible trigger button name.")
  attr(:disabled, :boolean, default: false, doc: "Disables the interactive trigger.")

  attr(:on_click, :string,
    default: nil,
    doc: "LiveView event emitted with the avatar ID after trigger activation."
  )

  attr(:on_error, :string,
    default: nil,
    doc: "LiveView event emitted with src when the avatar image fails."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the avatar container.")
  slot(:inner_block, doc: "Custom rich fallback content instead of label or icon.")
  slot(:trigger, doc: "Custom visual content inside the interactive trigger.")

  def avatar(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    accessible_label = if is_nil(assigns.alt), do: assigns.label, else: assigns.alt

    trigger? =
      not is_nil(assigns.trigger_icon) || assigns.trigger != [] || not is_nil(assigns.on_click)

    style =
      [
        css_variable("--ar-avatar-size", assigns.size),
        font_size(assigns.size),
        custom_style
      ]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-avatar", trigger? && "ar-avatar-with-trigger", class])
      |> assign(:style, if(style == "", do: nil, else: style))
      |> assign(:accessible_label, accessible_label)
      |> assign(:trigger?, trigger?)

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      role={!@trigger? && @accessible_label not in [nil, ""] && "img"}
      aria-label={!@trigger? && @accessible_label}
      data-shape={@shape}
      data-size={@size}
      data-auto-fix-font-size={to_string(@auto_fix_font_size)}
      data-trigger-type={@trigger_type}
      data-on-click={@on_click}
      data-on-error={@on_error}
      phx-hook="ArcoLiveAvatar"
      {@rest}
    >
      <%= if @src do %>
        <.image
          id={"#{@id}-image"}
          class="ar-avatar-image"
          src={@src}
          alt=""
          width={@size}
          height={@size}
          srcset={@srcset}
          sizes={@sizes}
          loading={@loading}
          decoding={@decoding}
          fetchpriority={@fetchpriority}
          preview={false}
        >
          <:error>{fallback_content(assigns)}</:error>
        </.image>
      <% else %>
        {fallback_content(assigns)}
      <% end %>
      <button
        :if={@trigger?}
        type="button"
        class={"ar-avatar-trigger ar-avatar-trigger-#{@trigger_type}"}
        aria-label={@trigger_label}
        disabled={@disabled}
        data-part="trigger"
      >
        <.icon :if={@trigger == []} name={@trigger_icon || "edit"} />
        {render_slot(@trigger)}
      </button>
    </div>
    """
  end

  attr(:id, :string, required: true, doc: "Unique group ID used for avatar and tooltip IDs.")
  attr(:label, :string, default: "头像组", doc: "Accessible name for the avatar group.")

  attr(:items, :list,
    default: [],
    doc: "Avatar maps or label strings rendered before avatar slots."
  )

  attr(:size, :any, default: nil, doc: "Default avatar size inherited by group items.")
  attr(:shape, :string, values: @avatar_shapes, default: "circle", doc: "Default item shape.")

  attr(:auto_fix_font_size, :boolean,
    default: true,
    doc: "Default automatic text scaling inherited by group items."
  )

  attr(:max_count, :integer,
    default: nil,
    doc: "Maximum visible avatars before a +N overflow trigger is shown."
  )

  attr(:z_index_ascend, :boolean,
    default: false,
    doc: "Stacks later avatars above earlier ones instead of the default reverse order."
  )

  attr(:more_label, :string, default: "查看更多头像", doc: "Accessible overflow trigger name.")
  attr(:more_class, :string, default: nil, doc: "Additional class for the overflow avatar.")

  attr(:more_style, :string,
    default: nil,
    doc: "Additional inline style for the overflow avatar."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the group container.")

  slot :avatar do
    attr(:label, :string, doc: "Text fallback for this avatar.")
    attr(:src, :string, doc: "Image source for this avatar.")
    attr(:alt, :string, doc: "Accessible name for this avatar.")
    attr(:icon, :string, doc: "Built-in fallback icon for this avatar.")
    attr(:size, :any, doc: "Optional item-specific size overriding the group.")
    attr(:shape, :string, values: @avatar_shapes, doc: "Optional item-specific shape.")

    attr(:auto_fix_font_size, :boolean,
      doc: "Optional item-specific text scaling overriding the group."
    )
  end

  def avatar_group(assigns) do
    if not is_nil(assigns.max_count) and assigns.max_count < 0 do
      raise ArgumentError, "ArcoLive.Avatar max_count must be a non-negative integer"
    end

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)

    items =
      (assigns.items ++ assigns.avatar)
      |> Enum.with_index()
      |> Enum.map(fn {item, index} -> normalize_item(item, assigns, index) end)

    visible_count = if is_nil(assigns.max_count), do: length(items), else: assigns.max_count
    visible = Enum.take(items, visible_count)
    overflow = Enum.drop(items, visible_count)
    total = length(visible) + if(overflow == [], do: 0, else: 1)

    style =
      [
        overlap(assigns.size),
        css_variable("--ar-avatar-size", assigns.size),
        font_size(assigns.size),
        custom_style
      ]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-avatar-group", class])
      |> assign(:style, if(style == "", do: nil, else: style))
      |> assign(:visible, visible)
      |> assign(:overflow, overflow)
      |> assign(:overflow_count, length(overflow))
      |> assign(:total, total)
      |> assign(
        :more_style,
        [avatar_style(assigns.size), assigns.more_style]
        |> Enum.reject(&(&1 in [nil, ""]))
        |> Enum.join(";")
      )

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      role="group"
      aria-label={@label}
      data-z-index-ascend={to_string(@z_index_ascend)}
      {@rest}
    >
      <div
        :for={{item, index} <- Enum.with_index(@visible)}
        class="ar-avatar-group-item"
        style={"z-index: #{stack_index(index, @total, @z_index_ascend)}"}
      >
        <.avatar {item} />
      </div>
      <div
        :if={@overflow != []}
        class="ar-avatar-group-item ar-avatar-group-more-item"
        style={"z-index: #{stack_index(@total - 1, @total, @z_index_ascend)}"}
      >
        <.tooltip id={"#{@id}-more-tooltip"} trigger="click" placement="top">
          <:trigger_content>
            <button
              id={"#{@id}-more"}
              type="button"
              class={["ar-avatar ar-avatar-group-more", @more_class]}
              style={@more_style}
              data-shape={@shape}
              aria-label={"#{@more_label}，#{@overflow_count}"}
            >
              <span class="ar-avatar-group-more-text">+{@overflow_count}</span>
            </button>
          </:trigger_content>
          <div class="ar-avatar-group-popover">
            <.avatar :for={item <- @overflow} {item} />
          </div>
        </.tooltip>
      </div>
    </div>
    """
  end

  defp fallback_content(assigns) do
    ~H"""
    <span class="ar-avatar-text" data-part="text" aria-hidden="true">
      <%= cond do %>
        <% @inner_block != [] -> %>
          {render_slot(@inner_block)}
        <% @label -> %>
          {@label}
        <% true -> %>
          <.icon name={@icon || "user"} />
      <% end %>
    </span>
    """
  end

  defp normalize_item(item, group, index) when is_map(item) do
    item = Map.take(item, @avatar_keys)

    %{
      id: Map.get(item, :id) || "#{group.id}-avatar-#{index}",
      shape: Map.get(item, :shape) || group.shape,
      size: Map.get(item, :size) || group.size,
      auto_fix_font_size: Map.get(item, :auto_fix_font_size, group.auto_fix_font_size)
    }
    |> Map.merge(item)
  end

  defp normalize_item(label, group, index) when is_binary(label) or is_number(label) do
    normalize_item(%{label: to_string(label)}, group, index)
  end

  defp stack_index(index, _total, true), do: index + 1
  defp stack_index(index, total, false), do: total - index

  defp avatar_style(size) do
    [css_variable("--ar-avatar-size", size), font_size(size)]
    |> Enum.reject(&(&1 in [nil, ""]))
    |> Enum.join(";")
  end

  defp overlap(nil), do: nil
  defp overlap(size) when is_number(size), do: "--ar-avatar-group-overlap: #{size / 4}px"
  defp overlap(size), do: "--ar-avatar-group-overlap: calc(#{size} / 4)"

  defp font_size(nil), do: nil

  defp font_size(size) when is_number(size),
    do: "--ar-avatar-font-size: #{size / 2}px"

  defp font_size(size), do: "--ar-avatar-font-size: calc(#{size} / 2)"

  defp css_variable(_name, nil), do: nil
  defp css_variable(name, value) when is_number(value), do: "#{name}: #{value}px"
  defp css_variable(name, value), do: "#{name}: #{value}"
end
