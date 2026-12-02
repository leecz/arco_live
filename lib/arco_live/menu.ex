defmodule ArcoLive.Menu do
  @moduledoc """
  Renders Arco styled command and navigation menus with nested submenus.

  Items are nested maps with `key` and `label`, plus optional `icon`, `disabled`,
  `children`, `href`, `navigate`, or `patch`. Use `type: "group"` for titled groups
  and `type: "separator"` for separators. The hook owns focus and immediate feedback;
  LiveView owns the items and can control selection, expansion, and collapsed state.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  @menu_modes ~w(vertical horizontal)
  @menu_themes ~w(light dark)

  def menu_modes, do: @menu_modes
  def menu_themes, do: @menu_themes

  attr(:id, :string, required: true, doc: "Unique root ID used for menu, item, and submenu IDs.")
  attr(:label, :string, default: "菜单", doc: "Accessible name for the menu navigation landmark.")
  attr(:items, :list, required: true, doc: "Nested menu item, group, and separator maps.")

  attr(:selected_keys, :list,
    default: nil,
    doc: "Controlled selected item keys. Nil uses `default_selected_keys` and local selection."
  )

  attr(:default_selected_keys, :list, default: [], doc: "Initially selected item keys.")

  attr(:open_keys, :list,
    default: nil,
    doc: "Controlled open submenu keys. Nil uses `default_open_keys` and local expansion."
  )

  attr(:default_open_keys, :list, default: [], doc: "Initially open submenu keys.")

  attr(:auto_open, :boolean,
    default: false,
    doc: "Opens every submenu initially when uncontrolled."
  )

  attr(:accordion, :boolean,
    default: false,
    doc: "Closes sibling inline submenus when another submenu opens."
  )

  attr(:selectable, :boolean,
    default: true,
    doc:
      "Updates visual selection when an item is activated. Selection events still emit if false."
  )

  attr(:mode, :string,
    values: @menu_modes,
    default: "vertical",
    doc: "Lays out the menu vertically with inline submenus or horizontally with popup submenus."
  )

  attr(:theme, :string,
    values: @menu_themes,
    default: "light",
    doc: "Applies Arco light or dark menu colors independently of the page theme."
  )

  attr(:collapse, :boolean,
    default: nil,
    doc: "Collapsed state for vertical menus. Nil starts expanded and allows local toggling."
  )

  attr(:show_collapse_button, :boolean,
    default: false,
    doc: "Shows a collapse toggle below a vertical menu."
  )

  attr(:level_indent, :integer,
    default: 24,
    doc: "Additional inline indentation in pixels for each nested inline level."
  )

  attr(:auto_scroll_into_view, :boolean,
    default: false,
    doc: "Scrolls the selected item into view after mounting and explicit selection updates."
  )

  attr(:on_select, :string,
    default: nil,
    doc: "LiveView event with `key`, `key_path`, and `selected_keys` after item activation."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `key`, `key_path`, `open`, and `open_keys` after submenu toggles."
  )

  attr(:on_collapse_change, :string,
    default: nil,
    doc: "LiveView event with `collapsed` after the collapse toggle is activated."
  )

  attr(:collapse_label, :string, default: "收起菜单", doc: "Accessible name for the collapse action.")
  attr(:expand_label, :string, default: "展开菜单", doc: "Accessible name for the expand action.")
  attr(:rest, :global, doc: "Additional HTML attributes for the navigation element.")

  def menu(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    items = normalize_items(assigns.items, assigns.id)
    selected = key_set(assigns.selected_keys || assigns.default_selected_keys)
    open = key_set(assigns.open_keys || assigns.default_open_keys)

    open =
      if assigns.auto_open && is_nil(assigns.open_keys),
        do: all_submenu_keys(items, open),
        else: open

    collapsed = assigns.collapse == true
    focus_key = initial_focus_key(items, selected)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-menu", class])
      |> assign(:style, custom_style)
      |> assign(:items, items)
      |> assign(:selected, selected)
      |> assign(:open, open)
      |> assign(:collapsed, collapsed)
      |> assign(:focus_key, focus_key)

    ~H"""
    <nav
      id={@id}
      class={@class}
      style={@style}
      aria-label={@label}
      data-mode={@mode}
      data-theme={@theme}
      data-collapsed={to_string(@collapsed)}
      data-selectable={to_string(@selectable)}
      data-accordion={to_string(@accordion)}
      data-selected-keys={encode_keys(@selected)}
      data-open-keys={encode_keys(@open)}
      data-auto-scroll={to_string(@auto_scroll_into_view)}
      data-on-select={@on_select}
      data-on-open-change={@on_open_change}
      data-on-collapse-change={@on_collapse_change}
      phx-hook="ArcoLiveMenu"
      {@rest}
    >
      <ul
        id={@id <> "-menu"}
        class="ar-menu-list"
        role="menu"
        aria-label={@label}
        aria-orientation={@mode == "horizontal" && "horizontal"}
      >
        <.menu_items
          items={@items}
          root_id={@id}
          level={0}
          selected={@selected}
          open={@open}
          focus_key={@focus_key}
          mode={@mode}
          collapsed={@collapsed}
          level_indent={@level_indent}
        />
      </ul>
      <button
        :if={@show_collapse_button && @mode == "vertical"}
        type="button"
        class="ar-menu-collapse-button"
        aria-label={if @collapsed, do: @expand_label, else: @collapse_label}
        aria-expanded={to_string(!@collapsed)}
        data-part="collapse"
      >
        <.icon name={if @collapsed, do: "menu_unfold", else: "menu_fold"} />
      </button>
    </nav>
    """
  end

  defp menu_items(assigns) do
    ~H"""
    <li
      :for={item <- @items}
      id={item.id}
      class={["ar-menu-entry", item.type == :group && "ar-menu-group"]}
      data-item-key={item.key}
      data-type={item.type}
      data-popup={
        item.type == :item && item.children != [] && to_string(@mode == "horizontal" || @collapsed)
      }
    >
      <hr :if={item.type == :separator} class="ar-menu-separator" />
      <div :if={item.type == :group} id={item.id <> "-title"} class="ar-menu-group-title">
        {item.label}
      </div>
      <.link
        :if={item.type == :item && item.link? && !item.disabled}
        id={item.id <> "-control"}
        class="ar-menu-item"
        role="menuitem"
        aria-label={item.label}
        aria-current={MapSet.member?(@selected, item.key) && "page"}
        tabindex={(item.key == @focus_key && "0") || "-1"}
        href={item.href}
        navigate={item.navigate}
        patch={item.patch}
        data-part="item"
        data-key={item.key}
        data-label={item.label}
        data-key-path={encode_keys(item.path)}
        data-parent-path={encode_keys(item.parent_path)}
        data-has-children={item.children != []}
        style={item_style(@level, @level_indent, @collapsed)}
      >
        <.menu_item_content item={item} level={@level} mode={@mode} collapsed={@collapsed} />
      </.link>
      <button
        :if={item.type == :item && (!item.link? || item.disabled)}
        id={item.id <> "-control"}
        type="button"
        class="ar-menu-item"
        role="menuitem"
        disabled={item.disabled}
        aria-label={item.label}
        aria-current={MapSet.member?(@selected, item.key) && "true"}
        aria-haspopup={item.children != [] && "menu"}
        aria-expanded={item.children != [] && to_string(MapSet.member?(@open, item.key))}
        aria-controls={item.children != [] && item.id <> "-submenu"}
        tabindex={(item.key == @focus_key && "0") || "-1"}
        data-part="item"
        data-key={item.key}
        data-label={item.label}
        data-key-path={encode_keys(item.path)}
        data-parent-path={encode_keys(item.parent_path)}
        data-has-children={item.children != []}
        style={item_style(@level, @level_indent, @collapsed)}
      >
        <.menu_item_content item={item} level={@level} mode={@mode} collapsed={@collapsed} />
      </button>
      <ul
        :if={item.type == :item && item.children != []}
        id={item.id <> "-submenu"}
        class={["ar-menu-list", "ar-menu-sublist", "ar-menu-inline"]}
        role="menu"
        aria-labelledby={item.id <> "-control"}
        hidden={!MapSet.member?(@open, item.key)}
      >
        <.menu_items
          items={item.children}
          root_id={@root_id}
          level={@level + 1}
          selected={@selected}
          open={@open}
          focus_key={@focus_key}
          mode={@mode}
          collapsed={@collapsed}
          level_indent={@level_indent}
        />
      </ul>
      <ul
        :if={item.type == :group}
        class="ar-menu-list ar-menu-sublist"
        role="group"
        aria-labelledby={item.id <> "-title"}
      >
        <.menu_items
          items={item.children}
          root_id={@root_id}
          level={@level}
          selected={@selected}
          open={@open}
          focus_key={@focus_key}
          mode={@mode}
          collapsed={@collapsed}
          level_indent={@level_indent}
        />
      </ul>
    </li>
    """
  end

  defp menu_item_content(assigns) do
    ~H"""
    <.icon :if={@item.icon} name={@item.icon} />
    <span class="ar-menu-item-label">{@item.label}</span>
    <span :if={@item.children != []} class="ar-menu-item-suffix" aria-hidden="true">
      <.icon name={if @level == 0 && @mode == "horizontal", do: "down", else: "right"} />
    </span>
    """
  end

  @doc false
  def normalize_items(items, root_id) do
    normalized = normalize_level(items, root_id, [], [], [])
    keys = normalized |> flatten_items() |> Enum.map(& &1.key)

    if Enum.uniq(keys) != keys do
      raise ArgumentError, "ArcoLive.Menu item keys must be unique"
    end

    normalized
  end

  @doc false
  def encode_keys(keys) do
    keys |> Enum.map(&URI.encode_www_form(to_string(&1))) |> Enum.join(",")
  end

  defp normalize_level(items, root_id, index_path, key_path, parent_path) do
    items
    |> Enum.with_index()
    |> Enum.map(fn {item, index} ->
      key = item |> item_value(:key) |> to_string()
      type = normalize_type(item_value(item, :type))
      children = item_value(item, :children) || []
      path = key_path ++ [key]
      current_index_path = index_path ++ [index]

      %{
        key: key,
        label: item_value(item, :label) || key,
        icon: item_value(item, :icon),
        disabled: item_value(item, :disabled) == true,
        type: type,
        id: "#{root_id}-item-#{Enum.map_join(current_index_path, "-", & &1)}",
        path: path,
        parent_path: parent_path,
        href: item_value(item, :href),
        navigate: item_value(item, :navigate),
        patch: item_value(item, :patch),
        link?:
          Enum.any?(
            [item_value(item, :href), item_value(item, :navigate), item_value(item, :patch)],
            & &1
          ),
        children: normalize_level(children, root_id, current_index_path, path, path)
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

  defp normalize_type(type) when type in [:group, "group"], do: :group
  defp normalize_type(type) when type in [:separator, "separator"], do: :separator
  defp normalize_type(_type), do: :item

  defp key_set(nil), do: MapSet.new()
  defp key_set(keys), do: keys |> Enum.map(&to_string/1) |> MapSet.new()

  defp all_submenu_keys(items, open) do
    items
    |> flatten_items()
    |> Enum.reduce(open, fn item, acc ->
      if item.type == :item && item.children != [], do: MapSet.put(acc, item.key), else: acc
    end)
  end

  defp flatten_items(items) do
    Enum.flat_map(items, fn item -> [item | flatten_items(item.children)] end)
  end

  defp initial_focus_key(items, selected) do
    enabled = items |> flatten_items() |> Enum.filter(&(&1.type == :item && !&1.disabled))
    selected = Enum.find(enabled, &MapSet.member?(selected, &1.key))
    (selected || List.first(enabled, %{}))[:key]
  end

  defp item_style(level, level_indent, collapsed) do
    if level > 0 && !collapsed do
      "--ar-menu-indent: #{level * max(level_indent, 0)}px"
    end
  end
end
