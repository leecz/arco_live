defmodule ArcoLive.TreeSelect do
  @moduledoc """
  Renders a searchable single or multiple select dropdown backed by nested tree nodes.

  Native select values preserve form submission. LiveView owns the data and can
  control values, expansion, search text, loading, and popup visibility.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  alias ArcoLive.{Select, Tree}
  alias Phoenix.HTML.FormField

  @sizes Select.select_sizes()
  @statuses Select.select_statuses()
  @checked_strategies Tree.checked_strategies()

  def tree_select_sizes, do: @sizes
  def tree_select_statuses, do: @statuses
  def tree_select_checked_strategies, do: @checked_strategies

  attr(:id, :string, required: true, doc: "Unique root ID used for accessibility and the hook.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive tree-select assigns."
  )

  attr(:name, :string, doc: "Native hidden select name. Optional for standalone use.")

  attr(:value, :any,
    default: nil,
    doc: "Selected key, key list, or maps with value/label when `label_in_value` is enabled."
  )

  attr(:nodes, :list,
    default: [],
    doc: "Nested maps with key/label and optional children/disabled/icon."
  )

  attr(:field_names, :map,
    default: %{},
    doc: "Maps key/title/children/disabled and other node fields to custom data keys."
  )

  attr(:expanded_keys, :list, default: [], doc: "Keys of expanded nodes, controlled by LiveView.")

  attr(:mode, :string,
    values: ~w(single multiple),
    default: "single",
    doc: "Selects one node or toggles multiple nodes with tag labels."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the trigger button.")
  attr(:placeholder, :string, default: "请选择", doc: "Text shown when no node is selected.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the trigger.")
  attr(:error, :string, doc: "Error message displayed below the tree select.")
  attr(:errors, :list, doc: "Error messages, typically derived from a Phoenix form field.")

  attr(:show_error_message, :boolean,
    default: true,
    doc: "Shows the first error message below the tree select."
  )

  attr(:size, :string,
    values: @sizes,
    default: "default",
    doc: "Controls trigger height, padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @statuses],
    default: "default",
    doc: "Applies error or warning styling. Error messages also select error status."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the trigger and tree interaction.")
  attr(:loading, :boolean, default: false, doc: "Shows a loading spinner in the trigger.")

  attr(:required, :boolean,
    default: false,
    doc: "Marks the trigger and hidden select as required."
  )

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:allow_clear, :boolean, default: false, doc: "Shows a button that clears selected nodes.")

  attr(:clear_label, :string,
    default: "清除选择",
    doc: "Accessible label for the clear button."
  )

  attr(:empty_text, :string, default: "暂无选项", doc: "Text shown when no nodes match.")
  attr(:default_open, :boolean, default: false, doc: "Opens the dropdown on initial mount.")

  attr(:open, :any,
    default: nil,
    doc: "Controls popup visibility with true or false; nil leaves interaction local."
  )

  attr(:show_search, :any,
    default: false,
    doc: "Shows a search input. A map may set retain_input_value_while_select."
  )

  attr(:input_value, :string,
    default: nil,
    doc: "Controlled search text. Nil uses the local search state."
  )

  attr(:search_placeholder, :string,
    default: "搜索",
    doc: "Search input placeholder and accessible name."
  )

  attr(:tree_checkable, :boolean,
    default: false,
    doc: "Shows checkboxes and enables parent/child checking."
  )

  attr(:tree_check_strictly, :boolean,
    default: false,
    doc: "Checks nodes independently without parent/child cascading."
  )

  attr(:tree_checked_strategy, :string,
    values: @checked_strategies,
    default: "all",
    doc: "Returns all checked keys, topmost checked parents, or checked leaves."
  )

  attr(:half_checked_keys, :list,
    default: [],
    doc: "Keys of indeterminate nodes when checkboxes are enabled."
  )

  attr(:loading_keys, :list, default: [], doc: "Keys of nodes currently loading children.")

  attr(:label_in_value, :boolean,
    default: false,
    doc: "Includes value and label maps in change event values."
  )

  attr(:max_tag_count, :integer,
    default: nil,
    doc: "Maximum visible tags in multiple mode. Remaining values show as +N."
  )

  attr(:removable_tags, :boolean,
    default: true,
    doc: "Shows a remove button on multiple-value tags."
  )

  attr(:show_line, :boolean,
    default: false,
    doc: "Shows indentation guides in the dropdown tree."
  )

  attr(:block_node, :boolean,
    default: true,
    doc: "Makes tree nodes fill the available inline width."
  )

  attr(:on_value_change, :string,
    default: nil,
    doc: "LiveView event with selected values, labels, and half_checked_keys."
  )

  attr(:on_expand, :string,
    default: nil,
    doc: "LiveView event with key, expanded, and expanded_keys."
  )

  attr(:on_visible_change, :string,
    default: nil,
    doc: "LiveView event with the popup's open state."
  )

  attr(:on_search, :string, default: nil, doc: "LiveView event with search text.")

  attr(:on_input_value_change, :string,
    default: nil,
    doc: "LiveView event with search text and reason."
  )

  attr(:on_clear, :string,
    default: nil,
    doc: "LiveView event with the popup's open state after clearing."
  )

  attr(:on_load_more, :string,
    default: nil,
    doc: "LiveView event requesting children for a remote node."
  )

  attr(:on_select, :string, default: nil, doc: "LiveView event with the selected key and label.")

  attr(:on_deselect, :string,
    default: nil,
    doc: "LiveView event with the deselected key and label."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the tree-select container.")
  slot(:prefix, doc: "Icon or text rendered inside the trigger before its value.")

  slot(:node,
    doc: "Custom node and selected-value content. Receives the normalized node."
  )

  slot(:footer, doc: "Custom content rendered below the dropdown tree.")

  def tree_select(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id, field.id))
    |> assign_new(:name, fn -> field.name end)
    |> assign(:value, Map.get(assigns, :value) || field.value)
    |> assign_new(:errors, fn -> Enum.map(field.errors, fn {message, _opts} -> message end) end)
    |> tree_select()
  end

  def tree_select(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:error, fn -> nil end)
      |> assign_new(:errors, fn -> [] end)

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    nodes = Tree.normalize_nodes(assigns.nodes, assigns.id, assigns.field_names)
    flat_nodes = Tree.flatten_nodes(nodes)
    {values, input_labels} = normalize_values(assigns.value, assigns.mode)

    {values, half_checked} =
      if assigns.tree_checkable do
        Tree.normalize_check_state_for(
          nodes,
          values,
          assigns.half_checked_keys,
          assigns.tree_check_strictly
        )
      else
        {values, key_set(assigns.half_checked_keys)}
      end

    form_values =
      if assigns.tree_checkable,
        do: strategy_values(values, nodes, assigns.tree_checked_strategy),
        else: values

    selected_options =
      selected_options(flat_nodes, form_values, input_labels, assigns.label_in_value)

    selected = if assigns.mode == "single", do: List.first(selected_options), else: nil
    visible_options = visible_options(selected_options, assigns.max_tag_count)
    hidden_tag_count = length(selected_options) - length(visible_options)
    message = assigns.error || List.first(assigns.errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    show_search = assigns.show_search == true || is_map(assigns.show_search)

    retain_search =
      is_map(assigns.show_search) &&
        (Map.get(assigns.show_search, :retain_input_value_while_select) ||
           Map.get(assigns.show_search, "retain_input_value_while_select")) == true

    describedby =
      [
        assigns.hint && !show_message && "#{assigns.id}-hint",
        show_message && "#{assigns.id}-error"
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-select", "ar-tree-select", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:nodes, nodes)
      |> assign(:flat_nodes, flat_nodes)
      |> assign(:values, values)
      |> assign(:form_values, form_values)
      |> assign(:expanded, Tree.encode_keys(assigns.expanded_keys))
      |> assign(:encoded_value, Tree.encode_keys(form_values))
      |> assign(:encoded_checked, Tree.encode_keys(values))
      |> assign(:half_checked, half_checked)
      |> assign(:loading_nodes, key_set(assigns.loading_keys))
      |> assign(:selected, selected)
      |> assign(:selected_options, selected_options)
      |> assign(:visible_options, visible_options)
      |> assign(:hidden_tag_count, hidden_tag_count)
      |> assign(:show_search, show_search)
      |> assign(:retain_search, retain_search)
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:clear_hidden, form_values == [] || assigns.disabled)
      |> assign(:has_value, selected_options != [])

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      dir={@direction}
      data-size={@size}
      data-status={@status}
      data-mode={@mode}
      data-disabled={@disabled}
      data-value={@encoded_value}
      data-checked-keys={@encoded_checked}
      data-half-checked-keys={Tree.encode_keys(@half_checked)}
      data-loading-keys={Tree.encode_keys(@loading_nodes)}
      data-expanded-keys={@expanded}
      data-open={if(is_nil(@open), do: nil, else: to_string(@open))}
      data-input-value={@input_value}
      data-show-search={@show_search}
      data-retain-search={@retain_search}
      data-tree-checkable={@tree_checkable}
      data-tree-check-strictly={@tree_check_strictly}
      data-tree-checked-strategy={@tree_checked_strategy}
      data-label-in-value={@label_in_value}
      data-max-tag-count={@max_tag_count}
      data-removable-tags={@removable_tags}
      data-on-value-change={@on_value_change}
      data-on-expand={@on_expand}
      data-on-visible-change={@on_visible_change}
      data-on-search={@on_search}
      data-on-input-value-change={@on_input_value_change}
      data-on-clear={@on_clear}
      data-on-load-more={@on_load_more}
      data-on-select={@on_select}
      data-on-deselect={@on_deselect}
      data-default-open={@default_open}
      phx-hook="ArcoLiveTreeSelect"
      {@rest}
    >
      <label
        :if={@label}
        id={"#{@id}-label"}
        for={"#{@id}-trigger"}
        class="ar-select-label"
      >
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-select-required" aria-hidden="true">*</span>
      </label>
      <div :if={@hint && !@show_message} id={"#{@id}-hint"} class="ar-select-hint">{@hint}</div>
      <select
        :if={@name}
        name={select_name(@name, @mode)}
        multiple={@mode == "multiple"}
        required={@required}
        tabindex="-1"
        aria-hidden="true"
        data-part="hidden-select"
      >
        <option :if={@mode == "single"} value=""></option>
        <option :for={node <- @flat_nodes} value={node.key} selected={node.key in @form_values}>
          {node.label}
        </option>
      </select>
      <div class="ar-select-control">
        <span :if={@prefix != []} class="ar-select-prefix">{render_slot(@prefix)}</span>
        <div
          id={"#{@id}-trigger"}
          class="ar-select-trigger"
          role="combobox"
          tabindex={if(@disabled, do: "-1", else: "0")}
          aria-disabled={to_string(@disabled)}
          aria-labelledby={@label && "#{@id}-label"}
          aria-required={@required}
          aria-invalid={@status == "error" && "true"}
          aria-describedby={@describedby}
          aria-haspopup="tree"
          aria-expanded={to_string(@default_open)}
          aria-controls={"#{@id}-tree"}
          data-part="trigger"
        >
          <span
            class="ar-select-value"
            data-placeholder={@placeholder}
            data-placeholder-active={!@has_value}
            data-part="label-wrapper"
          >
            <span :if={@mode == "single"} data-part="label">
              {if @node == [],
                do: @selected[:label] || @placeholder,
                else: render_slot(@node, @selected)}
            </span>
            <span :if={@mode == "multiple"} data-part="label" hidden={@has_value}>{@placeholder}</span>
            <span :if={@mode == "multiple"} class="ar-select-tags" data-part="tags">
              <span
                :for={node <- @visible_options}
                class="ar-select-tag"
                data-part="tag"
                data-value={node.key}
              >
                <span data-tag-content>
                  {if @node == [], do: node.label, else: render_slot(@node, node)}
                </span>
                <button
                  :if={@removable_tags}
                  type="button"
                  class="ar-select-tag-remove"
                  aria-label={"删除 #{node.label}"}
                  data-part="tag-remove"
                  data-value={node.key}
                >
                  <.icon name="close" />
                </button>
              </span>
              <span :if={@hidden_tag_count > 0} class="ar-select-tag" data-part="overflow">
                +{@hidden_tag_count}
              </span>
            </span>
          </span>
          <span :if={@loading} class="ar-select-spinner" aria-hidden="true"></span>
          <span class="ar-select-arrow" data-part="indicator"><.icon name="down" /></span>
        </div>
        <button
          :if={@allow_clear && !@disabled}
          type="button"
          class="ar-select-clear"
          aria-label={@clear_label}
          hidden={@clear_hidden}
          data-part="clear"
        >
          <.icon name="close_circle_fill" />
        </button>
      </div>
      <div class="ar-select-positioner" data-part="positioner" hidden={!@default_open}>
        <div :if={@show_search} class="ar-tree-select-search">
          <input
            type="search"
            value={@input_value}
            placeholder={@search_placeholder}
            aria-label={@search_placeholder}
            autocomplete="off"
            data-part="search-input"
          />
        </div>
        <ul
          id={"#{@id}-tree"}
          class={["ar-select-content", "ar-tree-select-content", @show_line && "ar-tree-show-line"]}
          role="tree"
          aria-multiselectable={@mode == "multiple" && "true"}
          data-part="content"
          hidden={!@default_open}
        >
          <li :if={@nodes == []} class="ar-select-empty">{@empty_text}</li>
          <li :if={@nodes != []} class="ar-select-empty" data-part="filter-empty" hidden>
            {@empty_text}
          </li>
          <.tree_select_nodes
            :if={@nodes != []}
            nodes={@nodes}
            values={@values}
            expanded={@expanded}
            half_checked={@half_checked}
            loading_nodes={@loading_nodes}
            checkable={@tree_checkable}
            block_node={@block_node}
            node_slot={@node}
          />
        </ul>
        <div :if={@footer != []} class="ar-tree-select-footer">{render_slot(@footer)}</div>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-select-message ar-select-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  defp tree_select_nodes(assigns) do
    ~H"""
    <li :for={node <- @nodes} data-node-key={node.key}>
      <div
        class="ar-tree-select-node"
        data-loading={MapSet.member?(@loading_nodes, node.key)}
        data-load-more={node.load_more}
      >
        <button
          :if={node.has_children}
          type="button"
          class="ar-tree-switcher ar-tree-select-switcher"
          aria-label={if expanded?(@expanded, node.key), do: "收起", else: "展开"}
          aria-expanded={to_string(expanded?(@expanded, node.key))}
          aria-controls={"#{node.id}-group"}
          data-part="expand"
          data-key={node.key}
        >
          <.icon name="right" />
        </button>
        <span :if={!node.has_children} class="ar-tree-switcher-placeholder" aria-hidden="true"></span>
        <input
          :if={@checkable && node.checkable}
          type="checkbox"
          class="ar-tree-checkbox"
          checked={MapSet.member?(@values, node.key)}
          disabled={node.disabled || node.disable_checkbox}
          aria-label={"选择 #{node.label}"}
          aria-checked={
            if MapSet.member?(@half_checked, node.key),
              do: "mixed",
              else: to_string(MapSet.member?(@values, node.key))
          }
          data-indeterminate={MapSet.member?(@half_checked, node.key)}
          data-part="check"
          data-key={node.key}
        />
        <div
          id={node.id}
          class="ar-select-option ar-tree-select-option"
          role="treeitem"
          tabindex="-1"
          aria-selected={to_string(node.key in @values)}
          aria-disabled={to_string(node.disabled)}
          aria-expanded={node.has_children && to_string(expanded?(@expanded, node.key))}
          aria-controls={node.has_children && "#{node.id}-group"}
          data-part="item"
          data-value={node.key}
          data-label={node.label}
          data-disabled={node.disabled}
          data-has-children={node.has_children}
          data-block={@block_node}
          data-state={if node.key in @values, do: "checked", else: "unchecked"}
        >
          <.icon :if={node.icon} name={node.icon} />
          <span data-node-content>
            {if @node_slot == [], do: node.label, else: render_slot(@node_slot, node)}
          </span>
          <.icon class="ar-select-option-check" name="check" />
        </div>
      </div>
      <ul
        :if={node.has_children}
        id={"#{node.id}-group"}
        class="ar-tree-select-group"
        role="group"
        hidden={!expanded?(@expanded, node.key)}
      >
        <.tree_select_nodes
          nodes={node.children}
          values={@values}
          expanded={@expanded}
          half_checked={@half_checked}
          loading_nodes={@loading_nodes}
          checkable={@checkable}
          block_node={@block_node}
          node_slot={@node_slot}
        />
      </ul>
    </li>
    """
  end

  defp expanded?(encoded, key), do: key in decode_keys(encoded)
  defp decode_keys(""), do: []
  defp decode_keys(value), do: value |> String.split(",") |> Enum.map(&URI.decode_www_form/1)

  defp normalize_values(nil, _mode), do: {[], %{}}

  defp normalize_values(value, _mode) do
    value
    |> List.wrap()
    |> Enum.map(fn
      entry when is_map(entry) ->
        key =
          Map.get(entry, :value) || Map.get(entry, "value") || Map.get(entry, :key) ||
            Map.get(entry, "key")

        label = Map.get(entry, :label) || Map.get(entry, "label") || to_string(key)
        {to_string(key), label}

      entry ->
        {to_string(entry), to_string(entry)}
    end)
    |> then(fn entries -> {Enum.map(entries, &elem(&1, 0)), Map.new(entries)} end)
  end

  defp selected_options(nodes, values, input_labels, true) do
    nodes_by_key = Map.new(nodes, &{&1.key, &1})

    Enum.map(values, fn key ->
      Map.get(nodes_by_key, key) || %{key: key, label: Map.get(input_labels, key, key)}
    end)
  end

  defp selected_options(nodes, values, _input_labels, false),
    do: Enum.filter(nodes, &(&1.key in values))

  defp visible_options(options, nil), do: options
  defp visible_options(options, count) when count >= 0, do: Enum.take(options, count)

  defp strategy_values(values, _nodes, "all"), do: values

  defp strategy_values(values, nodes, "child") do
    flat = Tree.flatten_nodes(nodes)
    Enum.filter(values, fn key -> Enum.any?(flat, &(&1.key == key && !&1.has_children)) end)
  end

  defp strategy_values(values, nodes, "parent") do
    flat = Tree.flatten_nodes(nodes)

    Enum.filter(values, fn key ->
      case Enum.find(flat, &(&1.key == key)) do
        nil -> true
        node -> !ancestor_checked?(node, nodes, values)
      end
    end)
  end

  defp ancestor_checked?(node, nodes, values) do
    Enum.any?(nodes, fn candidate ->
      candidate.key in values &&
        Enum.any?(Tree.flatten_nodes(candidate.children), &(&1.key == node.key))
    end)
  end

  defp select_name(name, "single"), do: name

  defp select_name(name, "multiple") do
    if String.ends_with?(name, "[]"), do: name, else: name <> "[]"
  end

  defp key_set(keys), do: keys |> Enum.map(&to_string/1) |> MapSet.new()
end
