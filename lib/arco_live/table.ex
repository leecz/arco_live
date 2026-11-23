defmodule ArcoLive.Table do
  @moduledoc """
  Renders semantic data tables with Arco styling and LiveView-owned state.

  Rows are lists of maps or LiveView streams. Define columns with repeated `col`
  slots and use each slot argument to render the current row. Sorting and
  selection emit LiveView events; expansion can be client-side or server-owned.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]
  alias Phoenix.LiveView.JS

  @table_sizes ~w(default middle small mini)
  @table_alignments ~w(left center right)
  @table_fixed_positions ~w(left right)
  @table_sort_orders ~w(ascend descend)
  @table_selection_types ~w(checkbox radio)

  def table_sizes, do: @table_sizes
  def table_alignments, do: @table_alignments
  def table_fixed_positions, do: @table_fixed_positions
  def table_sort_orders, do: @table_sort_orders
  def table_selection_types, do: @table_selection_types

  attr(:id, :string, required: true, doc: "A unique identifier for the table.")
  attr(:rows, :any, required: true, doc: "A list of row maps or a LiveView stream.")
  attr(:caption, :string, default: nil, doc: "A visible caption and accessible table name.")

  attr(:row_key, :fun,
    default: nil,
    doc: "Returns a stable key for a row. Streams default to their stream DOM ID."
  )

  attr(:row_class, :fun,
    default: nil,
    doc: "Returns an additional CSS class for a row. Receives the row and its index."
  )

  attr(:row_click, :fun,
    default: nil,
    doc: "Returns HTML attributes or a JS command for a non-expandable row."
  )

  attr(:row_navigate, :fun,
    default: nil,
    doc: "Returns a LiveView navigation path and makes the row a native link."
  )

  attr(:size, :string,
    values: @table_sizes,
    default: "default",
    doc: "Controls cell padding and text size."
  )

  attr(:border, :any,
    default: true,
    doc: "Enables the wrapper border, or configures wrapper/header_cell/body_cell/cell borders."
  )

  attr(:border_cell, :boolean,
    default: false,
    doc: "Adds borders between every header and body cell."
  )

  attr(:hover, :boolean, default: true, doc: "Highlights body rows on pointer hover.")
  attr(:stripe, :boolean, default: false, doc: "Alternates body row background colors.")
  attr(:show_header, :boolean, default: true, doc: "Shows the table header row.")

  attr(:table_layout_fixed, :boolean,
    default: false,
    doc: "Uses fixed table layout so columns respect their configured widths."
  )

  attr(:scroll, :any,
    default: nil,
    doc:
      "Sets scroll axes with `[x: 1200, y: 400]` or an equivalent map. Values are pixels or CSS sizes."
  )

  attr(:scroll_label, :string,
    default: "Scrollable table",
    doc: "Accessible name for the keyboard-focusable scroll region."
  )

  attr(:loading, :boolean, default: false, doc: "Covers the table with a loading indicator.")
  attr(:loading_text, :string, default: "Loading", doc: "Visible text in the loading indicator.")
  attr(:empty_text, :string, default: "No data", doc: "Text shown when a row list is empty.")

  attr(:selection, :string,
    values: [nil | @table_selection_types],
    default: nil,
    doc: "Adds a checkbox or radio selection column."
  )

  attr(:selected_rows, :list,
    default: [],
    doc: "Row keys currently selected. Selection is controlled by the LiveView."
  )

  attr(:select_event, :string,
    default: nil,
    doc: "LiveView event emitted with `key` and `selected` when a selection control is activated."
  )

  attr(:row_selectable, :fun,
    default: nil,
    doc: "Returns whether a row's selection control is enabled."
  )

  attr(:selection_label, :string,
    default: "Select row",
    doc: "Accessible label prefix for each row selection control."
  )

  attr(:row_expandable, :fun,
    default: nil,
    doc:
      "Returns whether a row can expand. By default every row can expand when the slot is present."
  )

  attr(:expanded_rows, :list,
    default: [],
    doc: "Row keys currently expanded. Also sets the initial state for client-side expansion."
  )

  attr(:row_toggle, :fun,
    default: nil,
    doc: "Returns a JS command for server-owned expansion, typically pushing a LiveView event."
  )

  attr(:expand_label, :string,
    default: "Toggle row details",
    doc: "Accessible label for the row disclosure button."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the table container.")

  slot :col, required: true do
    attr(:label, :string, required: true, doc: "The visible column heading.")
    attr(:key, :string, doc: "Sort event key. Defaults to the column label.")

    attr(:align, :string,
      values: @table_alignments,
      doc: "Aligns header and body cell content. Defaults to left."
    )

    attr(:width, :any, doc: "Column width in pixels or as a CSS size.")

    attr(:fixed, :string,
      values: @table_fixed_positions,
      doc: "Sticks the column to an inline edge. Fixed columns require a numeric pixel width."
    )

    attr(:ellipsis, :boolean, doc: "Truncates overflowing cell text with an ellipsis.")

    attr(:sort, :string,
      doc: "LiveView event emitted by the header sort button with `key` and `direction`."
    )

    attr(:sort_order, :string,
      values: @table_sort_orders,
      doc: "Current controlled sort direction: ascend or descend."
    )

    attr(:class, :string, doc: "Additional class for this column's cells.")
    attr(:header_style, :string, doc: "Additional style for this column's header.")
    attr(:body_style, :string, doc: "Additional style for this column's body cells.")
  end

  slot(:expanded_content, doc: "Content revealed below an expandable row. Receives the row.")
  slot(:empty, doc: "Custom content shown instead of `empty_text` when a row list is empty.")
  slot(:summary, doc: "Summary content rendered in the table footer. Receives the rows.")
  slot(:footer, doc: "Content rendered below the table.")

  def table(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    stream? = match?(%Phoenix.LiveView.LiveStream{}, assigns.rows)
    columns = prepare_columns(assigns.col)
    borders = normalize_borders(assigns.border, assigns.border_cell)
    {scroll_x, scroll_y} = scroll_sizes(assigns.scroll)
    operation_columns = bool_count(assigns.selection) + bool_count(assigns.expanded_content != [])

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-table", class])
      |> assign(:columns, columns)
      |> assign(:column_count, length(columns) + operation_columns)
      |> assign(:stream?, stream?)
      |> assign(:empty?, is_list(assigns.rows) && assigns.rows == [])
      |> assign(:expandable?, assigns.expanded_content != [])
      |> assign(:borders, borders)
      |> assign(:scroll_x, scroll_x)
      |> assign(:scroll_y, scroll_y)
      |> assign(:scrollable?, not is_nil(assigns.scroll))
      |> assign(:fixed_layout?, assigns.table_layout_fixed || not is_nil(scroll_x))
      |> assign(:style, [
        "--ar-table-scroll-x:",
        scroll_x || "100%",
        ";--ar-table-scroll-y:",
        scroll_y || "none",
        ";",
        custom_style || ""
      ])

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      data-size={@size}
      data-hover={@hover}
      data-stripe={@stripe}
      data-layout={@fixed_layout? && "fixed"}
      data-scroll-x={not is_nil(@scroll_x)}
      data-scroll-y={not is_nil(@scroll_y)}
      data-border-wrapper={@borders.wrapper}
      data-border-cell={@borders.cell}
      data-border-header-cell={@borders.header_cell}
      data-border-body-cell={@borders.body_cell}
      aria-busy={to_string(@loading)}
      {@rest}
    >
      <div
        class="ar-table-scroll"
        role={@scrollable? && "region"}
        aria-label={@scrollable? && (@caption || @scroll_label)}
        tabindex={@scrollable? && "0"}
      >
        <table>
          <caption :if={@caption}>{@caption}</caption>
          <colgroup>
            <col :if={@selection} class="ar-table-selection-col" />
            <col :if={@expandable?} class="ar-table-expand-col" />
            <col :for={col <- @columns} style={width_style(col[:width])} />
          </colgroup>
          <thead :if={@show_header}>
            <tr class="ar-table-tr">
              <th :if={@selection} scope="col" class="ar-table-th ar-table-operation">
                <span class="ar-table-visually-hidden">Selection</span>
              </th>
              <th :if={@expandable?} scope="col" class="ar-table-th ar-table-operation">
                <span class="ar-table-visually-hidden">Details</span>
              </th>
              <th
                :for={col <- @columns}
                scope="col"
                class={["ar-table-th", col[:class]]}
                style={fixed_style(col, col[:header_style])}
                data-align={col[:align]}
                data-fixed={col[:fixed]}
                data-ellipsis={col[:ellipsis]}
                data-sortable={col[:sort] && "true"}
                data-sorted={col[:sort_order] && "true"}
                aria-sort={aria_sort(col[:sort_order])}
              >
                <button
                  :if={col[:sort]}
                  type="button"
                  class="ar-table-sort"
                  phx-click={col[:sort]}
                  phx-value-key={col[:key] || col[:label]}
                  phx-value-direction={next_sort_order(col[:sort_order])}
                >
                  <span class="ar-table-header-label">{col[:label]}</span>
                  <.sort_indicator />
                </button>
                <div :if={!col[:sort]} class="ar-table-header-content">
                  <span class="ar-table-header-label">{col[:label]}</span>
                  <.sort_indicator :if={col[:sort_order]} />
                </div>
              </th>
            </tr>
          </thead>
          <tbody id={"#{@id}-body"} phx-update={@stream? && "stream"}>
            <.table_row
              :for={entry <- if @stream?, do: @rows, else: []}
              entry={entry}
              index={nil}
              id={@id}
              columns={@columns}
              column_count={@column_count}
              stream?={@stream?}
              row_key={@row_key}
              row_class={@row_class}
              row_click={@row_click}
              row_navigate={@row_navigate}
              selection={@selection}
              selected_rows={@selected_rows}
              select_event={@select_event}
              row_selectable={@row_selectable}
              selection_label={@selection_label}
              expandable?={@expandable?}
              row_expandable={@row_expandable}
              expanded_rows={@expanded_rows}
              row_toggle={@row_toggle}
              expand_label={@expand_label}
              expanded_content={@expanded_content}
              stripe={@stripe}
            />
            <.table_row
              :for={{entry, index} <- if @stream?, do: [], else: Enum.with_index(@rows)}
              entry={entry}
              index={index}
              id={@id}
              columns={@columns}
              column_count={@column_count}
              stream?={@stream?}
              row_key={@row_key}
              row_class={@row_class}
              row_click={@row_click}
              row_navigate={@row_navigate}
              selection={@selection}
              selected_rows={@selected_rows}
              select_event={@select_event}
              row_selectable={@row_selectable}
              selection_label={@selection_label}
              expandable?={@expandable?}
              row_expandable={@row_expandable}
              expanded_rows={@expanded_rows}
              row_toggle={@row_toggle}
              expand_label={@expand_label}
              expanded_content={@expanded_content}
              stripe={@stripe}
            />
            <tr :if={@empty?} class="ar-table-empty-row">
              <td colspan={@column_count}>
                <div :if={@empty == []} class="ar-table-empty">
                  <.icon name="empty" />
                  <span>{@empty_text}</span>
                </div>
                {render_slot(@empty)}
              </td>
            </tr>
          </tbody>
          <tfoot :if={@summary != []}>
            <tr>
              <td colspan={@column_count}>{render_slot(@summary, @rows)}</td>
            </tr>
          </tfoot>
        </table>
      </div>
      <div :if={@loading} class="ar-table-loading">
        <span class="ar-table-spinner" aria-hidden="true"></span>
        <span>{@loading_text}</span>
      </div>
      <div :if={@footer != []} class="ar-table-footer">{render_slot(@footer)}</div>
    </div>
    """
  end

  defp table_row(assigns) do
    {row, default_key} = row_entry(assigns.entry, assigns.stream?, assigns.index)
    row_key = if assigns.row_key, do: assigns.row_key.(row), else: default_key

    row_id =
      if assigns.stream? && !assigns.row_key,
        do: default_key,
        else: "#{assigns.id}-row-#{row_key}"

    expandable? =
      assigns.expandable? && (!assigns.row_expandable || assigns.row_expandable.(row))

    assigns =
      assigns
      |> assign(:row, row)
      |> assign(:row_key, row_key)
      |> assign(:row_id, row_id)
      |> assign(:expandable?, expandable?)
      |> assign(:expanded?, expandable? && row_key in assigns.expanded_rows)
      |> assign(:selected?, row_key in assigns.selected_rows)
      |> assign(:selectable?, is_nil(assigns.row_selectable) || assigns.row_selectable.(row))
      |> assign(:row_attributes, row_attributes(assigns.row_click, row, expandable?))
      |> assign(
        :stripe?,
        is_integer(assigns.index) && assigns.stripe && rem(assigns.index, 2) == 1
      )

    ~H"""
    <tr
      id={@row_id}
      class={["ar-table-tr", @row_class && @row_class.(@row, @index)]}
      data-state={@expandable? && if(@expanded?, do: "expanded", else: "collapsed")}
      data-selected={@selected?}
      data-stripe={@stripe?}
      {@row_attributes}
    >
      <td :if={@selection} class="ar-table-td ar-table-operation">
        <input
          type={@selection}
          name={@selection == "radio" && "#{@id}-selection"}
          value={@row_key}
          checked={@selected?}
          disabled={!@selectable?}
          aria-label={"#{@selection_label}: #{@row_key}"}
          phx-click={@select_event}
          phx-value-key={@row_key}
          phx-value-selected={to_string(!@selected?)}
        />
      </td>
      <td :if={@expanded_content != []} class="ar-table-td ar-table-operation">
        <button
          :if={@expandable? == true}
          type="button"
          class="ar-table-expand-toggle"
          aria-expanded={to_string(@expanded?)}
          aria-controls={"#{@row_id}-expanded"}
          aria-label={@expand_label}
          phx-click={expand_command(@row_toggle, @row, @row_id)}
        >
          <.icon name="right" />
        </button>
      </td>
      <td
        :for={col <- @columns}
        class={["ar-table-td", col[:class]]}
        style={fixed_style(col, col[:body_style])}
        data-align={col[:align]}
        data-fixed={col[:fixed]}
        data-ellipsis={col[:ellipsis]}
        data-sorted={col[:sort_order] && "true"}
        data-selectable={@row_navigate && !@expandable?}
      >
        <%= cond do %>
          <% @row_navigate && !@expandable? && col.index == 0 -> %>
            <.link navigate={@row_navigate.(@row)} class="ar-table-row-link">
              {render_slot(col, @row)}
            </.link>
          <% @row_navigate && !@expandable? -> %>
            {render_slot(col, @row)}
            <.link
              navigate={@row_navigate.(@row)}
              class="ar-table-row-link-overlay"
              tabindex="-1"
              aria-hidden="true"
            ></.link>
          <% true -> %>
            {render_slot(col, @row)}
        <% end %>
      </td>
    </tr>
    <tr :if={@expandable?} id={"#{@row_id}-expanded"} class="ar-table-expanded-row">
      <td colspan={@column_count} class="ar-table-expanded-content">
        <div class="ar-table-expand-wrapper">
          <div class="ar-table-expand-wrapper-content">
            {render_slot(@expanded_content, @row)}
          </div>
        </div>
      </td>
    </tr>
    """
  end

  defp sort_indicator(assigns) do
    ~H"""
    <span class="ar-table-sorter" aria-hidden="true">
      <.icon name="caret_up" />
      <.icon name="caret_down" />
    </span>
    """
  end

  defp prepare_columns(columns) do
    columns =
      Enum.with_index(columns) |> Enum.map(fn {col, index} -> Map.put(col, :index, index) end)

    {columns, _} =
      Enum.map_reduce(columns, 0, fn col, offset ->
        if col[:fixed] == "left" do
          {Map.put(col, :fixed_offset, offset), offset + fixed_width!(col)}
        else
          {col, offset}
        end
      end)

    {columns, _} =
      columns
      |> Enum.reverse()
      |> Enum.map_reduce(0, fn col, offset ->
        if col[:fixed] == "right" do
          {Map.put(col, :fixed_offset, offset), offset + fixed_width!(col)}
        else
          {col, offset}
        end
      end)

    Enum.reverse(columns)
  end

  defp fixed_width!(col) do
    case col[:width] do
      width when is_number(width) -> width
      _ -> raise ArgumentError, "ArcoLive.Table fixed columns require a numeric pixel width"
    end
  end

  defp fixed_style(col, custom_style) do
    [
      if(col[:fixed], do: "--ar-table-fixed-offset:#{col.fixed_offset}px;"),
      custom_style
    ]
    |> Enum.reject(&(&1 in [nil, ""]))
    |> IO.iodata_to_binary()
  end

  defp width_style(nil), do: nil
  defp width_style(width), do: "width:#{css_size(width)}"

  defp scroll_sizes(nil), do: {nil, nil}

  defp scroll_sizes(scroll) when is_list(scroll) do
    {axis_size(scroll[:x]), axis_size(scroll[:y])}
  end

  defp scroll_sizes(scroll) when is_map(scroll) do
    {axis_size(Map.get(scroll, :x)), axis_size(Map.get(scroll, :y))}
  end

  defp scroll_sizes(scroll) do
    raise ArgumentError,
          "ArcoLive.Table scroll must be a keyword list or map, got: #{inspect(scroll)}"
  end

  defp axis_size(nil), do: nil
  defp axis_size(true), do: "max-content"
  defp axis_size(value), do: css_size(value)

  defp css_size(size) when is_number(size), do: "#{size}px"
  defp css_size(size) when is_binary(size), do: size

  defp css_size(size) do
    raise ArgumentError,
          "ArcoLive.Table sizes must be numbers or CSS strings, got: #{inspect(size)}"
  end

  defp normalize_borders(border, border_cell) do
    config =
      case border do
        true -> %{wrapper: true}
        false -> %{}
        values when is_list(values) -> Map.new(values)
        values when is_map(values) -> values
      end

    cell = border_cell || Map.get(config, :cell, false)

    %{
      wrapper: Map.get(config, :wrapper, false),
      cell: cell,
      header_cell: cell || Map.get(config, :header_cell, false),
      body_cell: cell || Map.get(config, :body_cell, false)
    }
  end

  defp row_entry({dom_id, row}, true, _index), do: {row, dom_id}
  defp row_entry(row, false, index), do: {row, default_row_key(row, index)}

  defp default_row_key(row, index) when is_map(row) do
    Map.get(row, :id) || Map.get(row, :key) || index
  end

  defp default_row_key(_row, index), do: index

  defp row_attributes(nil, _row, _expandable?), do: %{}
  defp row_attributes(_row_click, _row, true), do: %{}
  defp row_attributes(row_click, row, false), do: row_click.(row) || %{}

  defp expand_command(nil, _row, row_id) do
    JS.toggle_attribute({"data-state", "expanded", "collapsed"}, to: "##{row_id}")
    |> JS.toggle_attribute({"aria-expanded", "true", "false"})
  end

  defp expand_command(row_toggle, row, _row_id), do: row_toggle.(row)

  defp aria_sort("ascend"), do: "ascending"
  defp aria_sort("descend"), do: "descending"
  defp aria_sort(_), do: nil

  defp next_sort_order("ascend"), do: "descend"
  defp next_sort_order(_), do: "ascend"

  defp bool_count(value) when value in [false, nil], do: 0
  defp bool_count(_value), do: 1
end
