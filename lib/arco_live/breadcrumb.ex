defmodule ArcoLive.Breadcrumb do
  @moduledoc """
  Renders an Arco styled breadcrumb trail with native navigation links.

  Items are maps with `label` and optional `key`, `icon`, `href`, `navigate`, `patch`,
  and `children`. Children open a sibling menu using `ArcoLive.Menu`. When `max_count`
  collapses a long trail, the hidden ancestors remain available from the ellipsis menu.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Menu, only: [menu: 1]

  attr(:id, :string, required: true, doc: "Unique root ID used for menu and control IDs.")
  attr(:label, :string, default: "面包屑", doc: "Accessible name for the breadcrumb landmark.")

  attr(:items, :list,
    required: true,
    doc: "Breadcrumb maps with label, link, icon, and children."
  )

  attr(:max_count, :integer,
    default: nil,
    doc: "Maximum visible items. Keeps the first and last items and puts hidden links in a menu."
  )

  attr(:separator, :string,
    default: "/",
    doc: "Text separator rendered as decorative CSS content."
  )

  attr(:more_label, :string, default: "显示更多面包屑", doc: "Accessible name for the ellipsis menu.")

  attr(:siblings_label, :string,
    default: "{label} 的同级页面",
    doc: "Sibling menu button name supporting the `{label}` placeholder."
  )

  attr(:on_select, :string,
    default: nil,
    doc: "LiveView event forwarded from Menu after a sibling or collapsed item is selected."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `key` and `open` after a breadcrumb menu toggles."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the navigation element.")
  slot(:separator_icon, doc: "Custom decorative icon used instead of the text separator.")

  def breadcrumb(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    items = normalize_items(assigns.items, assigns.id) |> visible_items(assigns.max_count)

    style =
      ["--ar-breadcrumb-separator: #{inspect(assigns.separator)}", custom_style]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-breadcrumb", class])
      |> assign(:style, style)
      |> assign(:items, items)

    ~H"""
    <nav
      id={@id}
      class={@class}
      style={@style}
      aria-label={@label}
      data-on-select={@on_select}
      data-on-open-change={@on_open_change}
      phx-hook="ArcoLiveBreadcrumb"
      {@rest}
    >
      <ol class="ar-breadcrumb-list">
        <.breadcrumb_item
          :for={{item, index} <- Enum.with_index(@items)}
          item={item}
          index={index}
          root_id={@id}
          more_label={@more_label}
          siblings_label={@siblings_label}
          on_select={@on_select}
          separator_icon={@separator_icon}
        />
      </ol>
    </nav>
    """
  end

  defp breadcrumb_item(assigns) do
    ~H"""
    <li class="ar-breadcrumb-entry" data-key={@item.key}>
      <span
        :if={@index > 0 && @separator_icon != []}
        class="ar-breadcrumb-separator-icon"
        aria-hidden="true"
      >
        {render_slot(@separator_icon)}
      </span>
      <span :if={@item.type == :item && !@item.current && !@item.link?} class="ar-breadcrumb-item">
        <.item_content item={@item} />
      </span>
      <.link
        :if={@item.type == :item && (@item.current || @item.link?)}
        class="ar-breadcrumb-link"
        href={link_href(@item)}
        navigate={@item.navigate}
        patch={@item.patch}
        aria-current={@item.current && "page"}
        data-part="link"
      >
        <.item_content item={@item} />
      </.link>
      <button
        :if={@item.children != []}
        type="button"
        class="ar-breadcrumb-trigger"
        aria-label={trigger_label(@item, @more_label, @siblings_label)}
        aria-haspopup="menu"
        aria-expanded="false"
        aria-controls={@item.id <> "-menu"}
        data-part="trigger"
        data-key={@item.key}
      >
        <span :if={@item.type == :ellipsis} class="ar-breadcrumb-ellipsis"><.icon name="more" /></span>
        <.icon :if={@item.type == :item} name="down" />
      </button>
      <div
        :if={@item.children != []}
        id={@item.id <> "-menu"}
        class="ar-breadcrumb-dropdown"
        data-part="menu"
        hidden
      >
        <.menu
          id={@item.id <> "-menu-content"}
          label={trigger_label(@item, @more_label, @siblings_label)}
          items={@item.children}
          on_select={@on_select}
        />
      </div>
    </li>
    """
  end

  defp item_content(assigns) do
    ~H"""
    <.icon :if={@item.icon} name={@item.icon} />
    <span class="ar-breadcrumb-label">{@item.label}</span>
    """
  end

  defp normalize_items(items, root_id) do
    items
    |> Enum.with_index()
    |> Enum.map(fn {item, index} ->
      label = item_value(item, :label) || item_value(item, :breadcrumb_name) || "Page"
      link = item_value(item, :href) || item_value(item, :navigate) || item_value(item, :patch)
      key = item_value(item, :key) || link || label

      %{
        type: :item,
        key: to_string(key),
        label: to_string(label),
        icon: item_value(item, :icon),
        href: item_value(item, :href),
        navigate: item_value(item, :navigate),
        patch: item_value(item, :patch),
        link?: not is_nil(link),
        current: false,
        id: "#{root_id}-item-#{index}",
        children: menu_items(item_value(item, :children) || [])
      }
    end)
    |> mark_current()
  end

  defp visible_items(items, nil), do: items

  defp visible_items(items, max_count) when is_integer(max_count) and max_count > 0 do
    if length(items) <= max_count do
      items
    else
      hidden_count = length(items) - max_count
      hidden = Enum.slice(items, 1, hidden_count)

      ellipsis = %{
        type: :ellipsis,
        key: "__breadcrumb_ellipsis__",
        label: "More",
        icon: nil,
        href: nil,
        navigate: nil,
        patch: nil,
        link?: false,
        current: false,
        id: "#{List.first(items).id}-ellipsis",
        children: menu_items(hidden)
      }

      [List.first(items), ellipsis | Enum.drop(items, hidden_count + 1)] |> mark_current()
    end
  end

  defp visible_items(_items, max_count) do
    raise ArgumentError,
          "ArcoLive.Breadcrumb max_count must be a positive integer, got: #{inspect(max_count)}"
  end

  defp mark_current(items) do
    case List.last(items) do
      nil -> items
      _last -> List.update_at(items, -1, &Map.put(&1, :current, true))
    end
  end

  defp menu_items(items) do
    Enum.map(items, fn item ->
      label = item_value(item, :label) || item_value(item, :breadcrumb_name) || item.label
      key = item_value(item, :key) || item_value(item, :href) || label

      %{
        key: to_string(key),
        label: to_string(label),
        icon: item_value(item, :icon),
        href: item_value(item, :href),
        navigate: item_value(item, :navigate),
        patch: item_value(item, :patch)
      }
    end)
  end

  defp item_value(item, key) when is_map(item) do
    case Map.fetch(item, key) do
      {:ok, value} -> value
      :error -> Map.get(item, to_string(key))
    end
  end

  defp item_value(_item, _key), do: nil

  defp link_href(item) do
    item.href || if(item.current && is_nil(item.navigate) && is_nil(item.patch), do: "")
  end

  defp trigger_label(%{type: :ellipsis}, more_label, _siblings_label), do: more_label

  defp trigger_label(item, _more_label, siblings_label) do
    String.replace(siblings_label, "{label}", item.label)
  end
end
