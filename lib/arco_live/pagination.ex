defmodule ArcoLive.Pagination do
  @moduledoc """
  Renders Arco styled pagination with LiveView events and immediate local feedback.

  The hook manages page selection, page-size changes, and jumper input while LiveView
  remains responsible for loading and rendering the corresponding data.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Select, only: [select: 1]

  @pagination_sizes ~w(mini small default large)

  def pagination_sizes, do: @pagination_sizes

  attr(:id, :string, required: true, doc: "Unique root ID used for control labels and the hook.")
  attr(:label, :string, default: "分页", doc: "Accessible name for the navigation landmark.")

  attr(:total, :integer,
    default: 0,
    doc: "Total number of data items. Negative values become zero."
  )

  attr(:current, :integer,
    default: nil,
    doc: "Controlled current page. Nil allows local interaction and `default_current`."
  )

  attr(:default_current, :integer, default: 1, doc: "Initial current page when `current` is nil.")

  attr(:page_size, :integer,
    default: nil,
    doc: "Controlled number of items per page. Nil uses `default_page_size` and local changes."
  )

  attr(:default_page_size, :integer, default: 10, doc: "Initial number of items per page.")

  attr(:size, :string,
    values: @pagination_sizes,
    default: "default",
    doc: "Controls page button, selector, and jumper dimensions."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables every pagination control.")

  attr(:simple, :boolean,
    default: false,
    doc: "Shows only previous/next and a compact page jumper."
  )

  attr(:show_jumper, :boolean,
    default: nil,
    doc: "Shows the quick page jumper. Defaults to true in simple mode and false otherwise."
  )

  attr(:show_total, :boolean, default: false, doc: "Shows `total_text` before the page controls.")

  attr(:total_text, :string,
    default: "共 {total} 条",
    doc: "Total text supporting `{total}`, `{start}`, and `{end}` placeholders."
  )

  attr(:hide_on_single_page, :boolean,
    default: false,
    doc: "Hides pagination when there is at most one page."
  )

  attr(:size_can_change, :boolean,
    default: false,
    doc: "Shows an Arco select for items per page."
  )

  attr(:size_options, :list,
    default: [10, 20, 30, 40, 50],
    doc: "Positive integer page-size choices."
  )

  attr(:page_size_change_reset_current, :boolean,
    default: true,
    doc: "Resets to page one after a page-size change; otherwise clamps the current page."
  )

  attr(:buffer_size, :integer,
    default: 2,
    doc: "Number of page buttons on each side of the current page between jump controls."
  )

  attr(:show_more, :boolean,
    default: false,
    doc: "Adds a forward jump control after the visible page numbers."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event emitted with `current` and `page_size` after either value changes."
  )

  attr(:on_page_size_change, :string,
    default: nil,
    doc: "LiveView event emitted with `page_size` and the adjusted `current` page."
  )

  attr(:previous_label, :string, default: "上一页", doc: "Accessible name for the previous button.")
  attr(:next_label, :string, default: "下一页", doc: "Accessible name for the next button.")
  attr(:page_label, :string, default: "第 {page} 页", doc: "Page button name supporting `{page}`.")

  attr(:jump_label, :string,
    default: "跳转到指定页",
    doc: "Accessible name for the jumper input in simple mode."
  )

  attr(:previous_pages_label, :string,
    default: "向前 {count} 页",
    doc: "Previous jump button name supporting `{count}`."
  )

  attr(:next_pages_label, :string,
    default: "向后 {count} 页",
    doc: "Next jump button name supporting `{count}`."
  )

  attr(:page_size_label, :string,
    default: "每页条数",
    doc: "Accessible name for the page-size selector."
  )

  attr(:page_size_option_label, :string,
    default: "{size} 条/页",
    doc: "Page-size option text with `{size}`."
  )

  attr(:jumper_prefix, :string,
    default: "前往",
    doc: "Visible text before the standard jumper input."
  )

  attr(:jumper_suffix, :string,
    default: "页",
    doc: "Visible text after the standard jumper input."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the navigation element.")

  slot(:total_content,
    doc: "Custom total content. Receives total, start, end, current, and page_size."
  )

  slot(:previous_icon, doc: "Custom icon for the previous button.")
  slot(:next_icon, doc: "Custom icon for the next button.")
  slot(:more_icon, doc: "Custom icon for multi-page jump buttons.")

  def pagination(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    total = max(assigns.total, 0)
    page_size = positive_integer!(assigns.page_size || assigns.default_page_size, :page_size)
    page_count = page_count(total, page_size)
    current = clamp_current(assigns.current || assigns.default_current, page_count)
    buffer_size = max(assigns.buffer_size, 0)
    show_jumper = if is_nil(assigns.show_jumper), do: assigns.simple, else: assigns.show_jumper

    size_options =
      [page_size | assigns.size_options]
      |> Enum.map(&positive_integer!(&1, :size_options))
      |> Enum.uniq()

    range = page_range(current, page_size, total)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-pagination", class])
      |> assign(:style, custom_style)
      |> assign(:total, total)
      |> assign(:current, current)
      |> assign(:page_size, page_size)
      |> assign(:page_count, page_count)
      |> assign(:buffer_size, buffer_size)
      |> assign(:jump_size, buffer_size * 2 + 1)
      |> assign(:show_jumper, show_jumper)
      |> assign(:size_options, size_options)
      |> assign(
        :size_option_items,
        size_option_items(size_options, assigns.page_size_option_label)
      )
      |> assign(:range, range)
      |> assign(:items, pagination_items(current, page_count, buffer_size))
      |> assign(:hidden, assigns.hide_on_single_page && page_count <= 1)

    ~H"""
    <nav
      id={@id}
      class={@class}
      style={@style}
      aria-label={@label}
      hidden={@hidden}
      data-size={@size}
      data-simple={@simple}
      data-disabled={@disabled}
      data-current={@current}
      data-page-size={@page_size}
      data-total={@total}
      data-buffer-size={@buffer_size}
      data-reset-current={to_string(@page_size_change_reset_current)}
      data-on-change={@on_change}
      data-on-page-size-change={@on_page_size_change}
      phx-hook="ArcoLivePagination"
      {@rest}
    >
      <div :if={@show_total || @total_content != []} class="ar-pagination-total" data-part="total">
        {if @total_content == [],
          do:
            interpolate(@total_text, %{total: @total, start: elem(@range, 0), end: elem(@range, 1)}),
          else:
            render_slot(@total_content, %{
              total: @total,
              start: elem(@range, 0),
              end: elem(@range, 1),
              current: @current,
              page_size: @page_size
            })}
      </div>
      <ul class="ar-pagination-list" data-part="list">
        <li>
          <button
            type="button"
            class="ar-pagination-item ar-pagination-previous"
            disabled={@disabled || @current <= 1 || @page_count == 0}
            aria-label={@previous_label}
            data-part="previous"
            data-page={max(@current - 1, 1)}
          >
            <.icon :if={@previous_icon == []} name="left" />
            {if @previous_icon != [], do: render_slot(@previous_icon)}
          </button>
        </li>
        <li :if={@simple} class="ar-pagination-simple-pager">
          <div class="ar-pagination-jumper">
            <input
              :if={@show_jumper}
              id={"#{@id}-jumper"}
              class="ar-pagination-jumper-input"
              type="text"
              inputmode="numeric"
              pattern="[0-9]*"
              autocomplete="off"
              enterkeyhint="done"
              aria-label={@jump_label}
              value={@current}
              disabled={@disabled || @page_count == 0}
              data-part="jumper"
              data-simple="true"
            />
            <span :if={!@show_jumper} data-part="simple-current">{@current}</span>
            <span class="ar-pagination-jumper-separator" aria-hidden="true">/</span>
            <span data-part="page-count">{@page_count}</span>
          </div>
        </li>
        <%= unless @simple do %>
          <%= for item <- @items do %>
            <li :if={is_integer(item)}>
              <button
                type="button"
                class="ar-pagination-item"
                aria-label={interpolate(@page_label, %{page: item})}
                aria-current={item == @current && "page"}
                disabled={@disabled}
                data-active={item == @current}
                data-part="page"
                data-page={item}
              >
                {item}
              </button>
            </li>
            <li :if={match?({:jump, _, _}, item)}>
              <% {:jump, direction, target} = item %>
              <button
                type="button"
                class="ar-pagination-item ar-pagination-more"
                aria-label={
                  jump_label(direction, @jump_size, @previous_pages_label, @next_pages_label)
                }
                disabled={@disabled}
                data-part="jump"
                data-direction={direction}
                data-jump={@jump_size}
                data-page={target}
              >
                <.icon :if={@more_icon == []} name="more" />
                {if @more_icon != [], do: render_slot(@more_icon)}
              </button>
            </li>
          <% end %>
          <li :if={@show_more && @page_count > 0}>
            <button
              type="button"
              class="ar-pagination-item ar-pagination-more"
              aria-label={interpolate(@next_pages_label, %{count: @jump_size})}
              disabled={@disabled}
              data-part="jump"
              data-direction="next"
              data-jump={@jump_size}
              data-page={min(@current + @jump_size, @page_count)}
            >
              <.icon :if={@more_icon == []} name="more" />
              {if @more_icon != [], do: render_slot(@more_icon)}
            </button>
          </li>
        <% end %>
        <li>
          <button
            type="button"
            class="ar-pagination-item ar-pagination-next"
            disabled={@disabled || @current >= @page_count || @page_count == 0}
            aria-label={@next_label}
            data-part="next"
            data-page={min(@current + 1, @page_count)}
          >
            <.icon :if={@next_icon == []} name="right" />
            {if @next_icon != [], do: render_slot(@next_icon)}
          </button>
        </li>
      </ul>
      <div :if={@size_can_change} class="ar-pagination-size" data-part="page-size-container">
        <label class="ar-visually-hidden" for={"#{@id}-page-size-trigger"}>{@page_size_label}</label>
        <.select
          id={"#{@id}-page-size"}
          name={"#{@id}-page-size"}
          value={@page_size}
          options={@size_option_items}
          size={@size}
          disabled={@disabled}
        />
      </div>
      <div :if={!@simple && @show_jumper} class="ar-pagination-jumper" data-part="standard-jumper">
        <label for={"#{@id}-jumper"}>{@jumper_prefix}</label>
        <input
          id={"#{@id}-jumper"}
          class="ar-pagination-jumper-input"
          type="text"
          inputmode="numeric"
          pattern="[0-9]*"
          autocomplete="off"
          enterkeyhint="done"
          disabled={@disabled || @page_count == 0}
          data-part="jumper"
          data-simple="false"
        />
        <span>{@jumper_suffix}</span>
      </div>
    </nav>
    """
  end

  @doc false
  def pagination_items(_current, page_count, _buffer_size) when page_count <= 0, do: []

  def pagination_items(current, page_count, buffer_size) do
    current = clamp_current(current, page_count)
    buffer_size = max(buffer_size, 0)
    begin_fold = 3 + buffer_size
    end_fold = page_count - 2 - buffer_size
    jump_size = buffer_size * 2 + 1

    cond do
      page_count <= 4 + buffer_size * 2 ->
        Enum.to_list(1..page_count)

      current <= begin_fold ->
        right = min(max(begin_fold, current + buffer_size), page_count - 1)

        Enum.to_list(1..right) ++
          [{:jump, :next, min(current + jump_size, page_count)}, page_count]

      current >= end_fold ->
        left = max(min(end_fold, current - buffer_size), 2)
        [1, {:jump, :previous, max(current - jump_size, 1)}] ++ Enum.to_list(left..page_count)

      true ->
        left = current - buffer_size
        right = current + buffer_size

        [1, {:jump, :previous, max(current - jump_size, 1)}] ++
          Enum.to_list(left..right) ++
          [{:jump, :next, min(current + jump_size, page_count)}, page_count]
    end
  end

  defp page_count(total, page_size), do: ceil(total / page_size)

  defp clamp_current(_current, 0), do: 0
  defp clamp_current(current, page_count), do: current |> max(1) |> min(page_count)

  defp page_range(0, _page_size, _total), do: {0, 0}

  defp page_range(current, page_size, total) do
    {(current - 1) * page_size + 1, min(current * page_size, total)}
  end

  defp size_option_items(size_options, label_template) do
    Enum.map(size_options, fn size ->
      %{value: to_string(size), label: interpolate(label_template, %{size: size})}
    end)
  end

  defp positive_integer!(value, _name) when is_integer(value) and value > 0, do: value

  defp positive_integer!(value, name) do
    raise ArgumentError,
          "ArcoLive.Pagination #{name} must contain positive integers, got: #{inspect(value)}"
  end

  defp interpolate(template, values) do
    Enum.reduce(values, template, fn {key, value}, text ->
      String.replace(text, "{#{key}}", to_string(value))
    end)
  end

  defp jump_label(:previous, count, previous_label, _next_label),
    do: interpolate(previous_label, %{count: count})

  defp jump_label(:next, count, _previous_label, next_label),
    do: interpolate(next_label, %{count: count})
end
