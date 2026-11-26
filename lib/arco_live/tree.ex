defmodule ArcoLive.Tree do
  @moduledoc """
  Renders a nested tree with expansion, selection, checking, loading, and drag events.

  Nodes are maps with `key`, `label`, optional `children`, `disabled`, and `icon`.
  LiveView owns the node data and all state can be updated through assigns. Drag
  operations emit events without reordering the DOM locally.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  @tree_sizes ~w(mini small default large)
  @checked_strategies ~w(all parent child)

  def tree_sizes, do: @tree_sizes
  def checked_strategies, do: @checked_strategies

  attr(:id, :string, required: true, doc: "Unique root ID used for node and group IDs.")

  attr(:nodes, :list,
    required: true,
    doc: "Nested maps with key/label and optional children/disabled/icon."
  )

  attr(:field_names, :map,
    default: %{},
    doc: "Maps key/title/children/disabled and other node fields to custom data keys."
  )

  attr(:expanded_keys, :list,
    default: [],
    doc: "Keys of expanded nodes, controlled by LiveView updates."
  )

  attr(:selected_keys, :list,
    default: [],
    doc: "Keys of selected nodes, controlled by LiveView updates."
  )

  attr(:checked_keys, :list,
    default: [],
    doc: "Keys of checked nodes. Parent and child checks cascade unless `check_strictly` is true."
  )

  attr(:half_checked_keys, :list,
    default: [],
    doc: "Keys of nodes shown in the indeterminate state."
  )

  attr(:selectable, :boolean, default: true, doc: "Enables node selection.")
  attr(:multiple, :boolean, default: false, doc: "Allows multiple selected nodes.")
  attr(:checkable, :boolean, default: false, doc: "Shows checkboxes for nodes.")

  attr(:check_strictly, :boolean,
    default: false,
    doc: "Checks nodes independently without parent/child cascading."
  )

  attr(:checked_strategy, :string,
    values: @checked_strategies,
    default: "all",
    doc:
      "Returns all checked keys, only topmost checked parents, or only checked leaves in events."
  )

  attr(:block_node, :boolean,
    default: true,
    doc: "Makes node labels fill the available inline width."
  )

  attr(:show_line, :boolean,
    default: false,
    doc: "Shows indentation guides and plus/minus expansion icons."
  )

  attr(:auto_expand_parent, :boolean,
    default: true,
    doc: "Automatically expands ancestors of nodes in `expanded_keys`."
  )

  attr(:action_on_click, :any,
    default: "select",
    doc: "Node click action or list of actions: select, check, and expand."
  )

  attr(:loading_keys, :list,
    default: [],
    doc: "Keys of nodes currently loading children."
  )

  attr(:draggable, :boolean,
    default: false,
    doc: "Shows drag handles. Drop events leave data reordering to LiveView."
  )

  attr(:size, :string,
    values: @tree_sizes,
    default: "default",
    doc: "Controls node height, icon size, and text size."
  )

  attr(:on_expand, :string,
    default: nil,
    doc: "LiveView event with key, expanded, and expanded_keys."
  )

  attr(:on_select, :string,
    default: nil,
    doc: "LiveView event with key, selected, and selected_keys."
  )

  attr(:on_check, :string,
    default: nil,
    doc: "LiveView event with key, checked, checked_keys, and half_checked_keys."
  )

  attr(:on_load_more, :string,
    default: nil,
    doc: "LiveView event requesting children for a node with `is_leaf: false`."
  )

  attr(:on_drag_start, :string, default: nil, doc: "LiveView event with the dragged node key.")
  attr(:on_drag_end, :string, default: nil, doc: "LiveView event with the dragged node key.")

  attr(:on_drop, :string,
    default: nil,
    doc: "LiveView event with drag_key, drop_key, and before/after/inside position."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the tree.")

  slot(:node,
    doc: "Custom node content. Receives the normalized node, including key, label, and level."
  )

  def tree(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    nodes = normalize_nodes(assigns.nodes, assigns.id, assigns.field_names)
    expanded = key_set(assigns.expanded_keys)
    expanded = if assigns.auto_expand_parent, do: expand_parents(nodes, expanded), else: expanded
    checked = key_set(assigns.checked_keys)
    half_checked = key_set(assigns.half_checked_keys)

    {checked, half_checked} =
      normalize_check_state(nodes, checked, half_checked, assigns.check_strictly)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-tree", assigns.show_line && "ar-tree-show-line", class])
      |> assign(:nodes, nodes)
      |> assign(:expanded, expanded)
      |> assign(:selected, key_set(assigns.selected_keys))
      |> assign(:checked, checked)
      |> assign(:half_checked, half_checked)
      |> assign(:loading, key_set(assigns.loading_keys))
      |> assign(:actions, actions(assigns.action_on_click))

    ~H"""
    <ul
      id={@id}
      class={@class}
      role="tree"
      aria-multiselectable={@multiple && "true"}
      aria-busy={MapSet.size(@loading) > 0 && "true"}
      data-size={@size}
      data-multiple={@multiple}
      data-selectable={@selectable}
      data-check-strictly={@check_strictly}
      data-checked-strategy={@checked_strategy}
      data-action-on-click={encode_keys(@actions)}
      data-expanded-keys={encode_keys(@expanded)}
      data-selected-keys={encode_keys(@selected)}
      data-checked-keys={encode_keys(@checked)}
      data-half-checked-keys={encode_keys(@half_checked)}
      data-loading-keys={encode_keys(@loading)}
      data-draggable={@draggable}
      data-on-expand={@on_expand}
      data-on-select={@on_select}
      data-on-check={@on_check}
      data-on-load-more={@on_load_more}
      data-on-drag-start={@on_drag_start}
      data-on-drag-end={@on_drag_end}
      data-on-drop={@on_drop}
      phx-hook="ArcoLiveTree"
      {@rest}
    >
      <.tree_nodes
        nodes={@nodes}
        expanded={@expanded}
        selected={@selected}
        checked={@checked}
        half_checked={@half_checked}
        loading={@loading}
        selectable={@selectable}
        checkable={@checkable}
        block_node={@block_node}
        show_line={@show_line}
        draggable={@draggable}
        node_slot={@node}
      />
    </ul>
    """
  end

  defp tree_nodes(assigns) do
    ~H"""
    <li :for={node <- @nodes} data-node-key={node.key}>
      <div
        class="ar-tree-node"
        data-expanded={MapSet.member?(@expanded, node.key)}
        data-loading={MapSet.member?(@loading, node.key)}
        data-load-more={node.load_more}
      >
        <button
          :if={node.has_children}
          type="button"
          class="ar-tree-switcher"
          aria-label={if MapSet.member?(@expanded, node.key), do: "收起", else: "展开"}
          aria-expanded={to_string(MapSet.member?(@expanded, node.key))}
          aria-controls={"#{node.id}-group"}
          data-part="expand"
          data-key={node.key}
        >
          <.icon
            :if={@show_line}
            name={if MapSet.member?(@expanded, node.key), do: "minus", else: "plus"}
          />
          <.icon :if={!@show_line} name="right" />
        </button>
        <span :if={!node.has_children} class="ar-tree-switcher-placeholder" aria-hidden="true"></span>
        <input
          :if={@checkable && node.checkable}
          type="checkbox"
          class="ar-tree-checkbox"
          checked={MapSet.member?(@checked, node.key)}
          disabled={node.disabled || node.disable_checkbox}
          aria-label={"选择 #{node.label}"}
          aria-checked={
            cond do
              MapSet.member?(@half_checked, node.key) -> "mixed"
              true -> to_string(MapSet.member?(@checked, node.key))
            end
          }
          data-indeterminate={MapSet.member?(@half_checked, node.key)}
          data-part="check"
          data-key={node.key}
        />
        <button
          type="button"
          class="ar-tree-node-select"
          role="treeitem"
          disabled={node.disabled}
          aria-expanded={node.has_children && to_string(MapSet.member?(@expanded, node.key))}
          aria-controls={node.has_children && "#{node.id}-group"}
          aria-selected={@selectable && to_string(MapSet.member?(@selected, node.key))}
          data-part="node-select"
          data-key={node.key}
          data-disabled={node.disabled}
          data-selectable={node.selectable}
          data-block={@block_node}
        >
          <.icon :if={node.icon} name={node.icon} />
          <span class="ar-tree-node-content">
            {if @node_slot == [], do: node.label, else: render_slot(@node_slot, node)}
          </span>
        </button>
        <button
          :if={@draggable && node.draggable}
          type="button"
          class="ar-tree-drag-handle"
          draggable="true"
          disabled={node.disabled}
          aria-label={"拖动 #{node.label}"}
          aria-keyshortcuts="Alt+ArrowUp Alt+ArrowDown"
          data-part="drag"
          data-key={node.key}
        >
          <.icon name="drag_dot_vertical" />
        </button>
      </div>
      <ul
        :if={node.has_children}
        id={"#{node.id}-group"}
        class="ar-tree-group"
        role="group"
        hidden={!MapSet.member?(@expanded, node.key)}
      >
        <.tree_nodes
          nodes={node.children}
          expanded={@expanded}
          selected={@selected}
          checked={@checked}
          half_checked={@half_checked}
          loading={@loading}
          selectable={@selectable}
          checkable={@checkable}
          block_node={@block_node}
          show_line={@show_line}
          draggable={@draggable}
          node_slot={@node_slot}
        />
      </ul>
    </li>
    """
  end

  @doc false
  def normalize_check_state_for(nodes, checked, half_checked, check_strictly) do
    normalize_check_state(nodes, key_set(checked), key_set(half_checked), check_strictly)
  end

  @doc false
  def normalize_nodes(nodes, root_id, field_names \\ %{}) when is_list(nodes) do
    normalized = normalize_level(nodes, root_id, [], 1, field_names, nil)
    keys = normalized |> flatten_nodes() |> Enum.map(& &1.key)

    if Enum.uniq(keys) != keys do
      raise ArgumentError, "ArcoLive.Tree node keys must be unique"
    end

    normalized
  end

  @doc false
  def flatten_nodes(nodes) do
    Enum.flat_map(nodes, fn node -> [node | flatten_nodes(node.children)] end)
  end

  @doc false
  def encode_keys(keys) do
    keys |> Enum.map(&URI.encode_www_form(to_string(&1))) |> Enum.join(",")
  end

  defp normalize_level(nodes, root_id, path, level, field_names, parent_key) do
    nodes
    |> Enum.with_index()
    |> Enum.map(fn {node, index} ->
      key = node_value(node, :key, field_names) || node_value(node, :value, field_names)

      if is_nil(key) do
        raise ArgumentError, "ArcoLive.Tree nodes require a key or value"
      end

      node_path = path ++ [index]
      children = node_value(node, :children, field_names) || []
      is_leaf = node_value(node, :is_leaf, field_names)
      load_more = node_value(node, :load_more, field_names) || is_leaf == false

      %{
        key: to_string(key),
        label:
          node_value(node, :label, field_names) || node_value(node, :title, field_names) ||
            to_string(key),
        disabled: node_value(node, :disabled, field_names) || false,
        selectable: node_value(node, :selectable, field_names) != false,
        checkable: node_value(node, :checkable, field_names) != false,
        disable_checkbox: node_value(node, :disable_checkbox, field_names) || false,
        draggable: node_value(node, :draggable, field_names) != false,
        icon: node_value(node, :icon, field_names),
        id: "#{root_id}-node-#{Enum.map_join(node_path, "-", & &1)}",
        level: level,
        parent_key: parent_key,
        load_more: load_more,
        has_children: children != [] || load_more,
        children:
          normalize_level(children, root_id, node_path, level + 1, field_names, to_string(key))
      }
    end)
  end

  defp node_value(node, key, field_names) when is_map(node) do
    field = Map.get(field_names, key) || Map.get(field_names, to_string(key)) || key

    case Map.fetch(node, field) do
      {:ok, value} -> value
      :error -> Map.get(node, to_string(field))
    end
  end

  defp node_value(_node, _key, _field_names), do: nil

  defp key_set(keys), do: keys |> Enum.map(&to_string/1) |> MapSet.new()

  defp actions(action) when is_list(action), do: Enum.map(action, &to_string/1)
  defp actions(action), do: [to_string(action)]

  defp expand_parents(nodes, expanded) do
    nodes
    |> flatten_nodes()
    |> Enum.reverse()
    |> Enum.reduce(expanded, fn node, acc ->
      if MapSet.member?(acc, node.key) && node.parent_key,
        do: MapSet.put(acc, node.parent_key),
        else: acc
    end)
  end

  defp normalize_check_state(_nodes, checked, half_checked, true), do: {checked, half_checked}

  defp normalize_check_state(nodes, checked, half_checked, false) do
    checked = cascade_checked(nodes, checked, false)
    derive_half_checked(nodes, checked, half_checked)
  end

  defp cascade_checked(nodes, checked, inherited) do
    Enum.reduce(nodes, checked, fn node, acc ->
      node_checked = inherited || MapSet.member?(acc, node.key)
      acc = if node_checked, do: MapSet.put(acc, node.key), else: acc
      cascade_checked(node.children, acc, node_checked)
    end)
  end

  defp derive_half_checked(nodes, checked, half_checked) do
    Enum.reduce(nodes, {checked, half_checked}, fn node, {checked_acc, half_acc} ->
      {checked_acc, half_acc} =
        derive_half_checked(node.children, checked_acc, half_acc)

      checkable_children = Enum.filter(node.children, & &1.checkable)
      child_checked = Enum.count(checkable_children, &MapSet.member?(checked_acc, &1.key))
      child_half = Enum.count(checkable_children, &MapSet.member?(half_acc, &1.key))

      case {checkable_children, child_checked, child_half} do
        {[], _, _} ->
          {checked_acc, half_acc}

        {children, checked_count, _} when checked_count == length(children) ->
          {MapSet.put(checked_acc, node.key), MapSet.delete(half_acc, node.key)}

        {_, checked_count, half_count} when checked_count > 0 or half_count > 0 ->
          {MapSet.delete(checked_acc, node.key), MapSet.put(half_acc, node.key)}

        _ ->
          {checked_acc, half_acc}
      end
    end)
  end
end
