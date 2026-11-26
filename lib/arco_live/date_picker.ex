defmodule ArcoLive.DatePicker do
  @moduledoc """
  Renders a date picker with a native form value and calendar popup.

  Date, DateTime, NaiveDateTime, and ISO 8601 date strings are normalized to
  `YYYY-MM-DD`. The hook owns popup, month navigation, and keyboard interaction.
  Use `ArcoLive.DateRangePicker` for inclusive start and end dates.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  alias Phoenix.HTML.FormField

  @date_picker_sizes ~w(mini small default large)
  @date_picker_statuses ~w(error warning)
  @date_picker_modes ~w(date week month quarter year)

  def date_picker_sizes, do: @date_picker_sizes
  def date_picker_statuses, do: @date_picker_statuses
  def date_picker_modes, do: @date_picker_modes

  attr(:id, :string, required: true, doc: "Unique root ID used by the hook and accessibility.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive picker assigns."
  )

  attr(:name, :string, default: nil, doc: "Native date input name. Optional for standalone use.")
  attr(:value, :any, default: nil, doc: "Selected Date or ISO 8601 date value.")

  attr(:mode, :string,
    values: @date_picker_modes,
    default: "date",
    doc: "Selects a day, week, month, quarter, or year."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the trigger.")
  attr(:placeholder, :string, default: "请选择日期", doc: "Text shown when no date is selected.")

  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the trigger.")
  attr(:error, :string, default: nil, doc: "Error message displayed below the picker.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")

  attr(:show_error_message, :boolean,
    default: true,
    doc: "Shows the first error message below the picker."
  )

  attr(:size, :string,
    values: @date_picker_sizes,
    default: "default",
    doc: "Controls trigger height, padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @date_picker_statuses],
    default: "default",
    doc: "Applies error or warning styling."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables trigger and calendar interaction.")
  attr(:required, :boolean, default: false, doc: "Sets native required and trigger semantics.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:allow_clear, :boolean, default: false, doc: "Shows a button that clears the date.")

  attr(:clear_label, :string,
    default: "清除日期",
    doc: "Accessible label for the clear button."
  )

  attr(:calendar_label, :string, default: "选择日期", doc: "Accessible calendar dialog label.")
  attr(:default_open, :boolean, default: false, doc: "Opens the calendar on initial mount.")
  attr(:min, :any, default: nil, doc: "Minimum selectable Date or ISO 8601 date.")
  attr(:max, :any, default: nil, doc: "Maximum selectable Date or ISO 8601 date.")

  attr(:start_of_week, :integer,
    default: 1,
    doc: "First weekday: 0 for Sunday, 1 for Monday, through 6."
  )

  attr(:locale, :string,
    default: "zh-CN",
    doc: "BCP 47 locale used for month and weekday names."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event emitted with the selected ISO value or nil."
  )

  attr(:rest, :global, doc: "Additional attributes for the picker container.")

  def date_picker(assigns), do: render_date_picker(assigns)

  @doc false
  def render_date_picker(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, Map.get(assigns, :name) || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value)
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> render_date_picker()
  end

  def render_date_picker(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)

    value = normalize_picker_value(assigns.value, assigns.mode, assigns.start_of_week)
    range? = assigns.mode == "range"
    {range_start, range_end} = if range?, do: value, else: {nil, nil}

    min = normalize_date(assigns.min, "min")
    max = normalize_date(assigns.max, "max")

    value
    |> picker_dates(range?)
    |> Enum.each(fn date ->
      if min && Date.compare(date, min) == :lt do
        raise ArgumentError, "ArcoLive.DatePicker value must not be before min"
      end

      if max && Date.compare(date, max) == :gt do
        raise ArgumentError, "ArcoLive.DatePicker value must not be after max"
      end
    end)

    if assigns.start_of_week not in 0..6 do
      raise ArgumentError, "ArcoLive.DatePicker start_of_week must be between 0 and 6"
    end

    errors = assigns.errors || []
    message = assigns.error || List.first(errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    active = range_start || if(range?, do: nil, else: value) || Date.utc_today()
    month = active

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
      |> assign(:class, ["ar-date-picker", range? && "ar-date-range-picker", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:value, value)
      |> assign(:range_start, range_start)
      |> assign(:range_end, range_end)
      |> assign(:range_name, range_name(assigns.name))
      |> assign(:min, min)
      |> assign(:max, max)
      |> assign(:month, month)
      |> assign(
        :panels,
        calendar_panels(
          assigns.mode,
          month,
          active,
          value,
          min,
          max,
          assigns.start_of_week,
          assigns.locale
        )
      )
      |> assign(:periods, periods(assigns.mode, month, active, value, min, max, assigns.locale))
      |> assign(:display_value, display_value(value, assigns.mode))
      |> assign(:weekdays, weekday_names(assigns.start_of_week, assigns.locale))
      |> assign(:month_label, panel_label(assigns.mode, month, assigns.locale))
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:clear_hidden, picker_empty?(value, range?) || assigns.disabled)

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
      data-value={encode_value(@value, @mode)}
      data-min={@min && Date.to_iso8601(@min)}
      data-max={@max && Date.to_iso8601(@max)}
      data-start-of-week={@start_of_week}
      data-locale={@locale}
      data-placeholder={@placeholder}
      data-on-change={@on_change}
      data-default-open={@default_open}
      phx-hook="ArcoLiveDatePicker"
      {@rest}
    >
      <label :if={@label} for={"#{@id}-trigger"} class="ar-date-picker-label">
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-date-picker-required" aria-hidden="true">*</span>
      </label>
      <div :if={@hint && !@show_message} id={"#{@id}-hint"} class="ar-date-picker-hint">
        {@hint}
      </div>
      <input
        :if={@name && @mode != "range"}
        id={"#{@id}-input"}
        class="ar-date-picker-input"
        type="date"
        name={@name}
        value={@value && Date.to_iso8601(@value)}
        min={@min && Date.to_iso8601(@min)}
        max={@max && Date.to_iso8601(@max)}
        required={@required}
        tabindex="-1"
        aria-hidden="true"
        data-part="input"
      />
      <input
        :if={@name && @mode == "range"}
        id={"#{@id}-input-start"}
        class="ar-date-picker-input"
        type="date"
        name={@range_name}
        value={@range_start && Date.to_iso8601(@range_start)}
        min={@min && Date.to_iso8601(@min)}
        max={@max && Date.to_iso8601(@max)}
        required={@required}
        tabindex="-1"
        aria-hidden="true"
        data-part="range-start"
      />
      <input
        :if={@name && @mode == "range"}
        id={"#{@id}-input-end"}
        class="ar-date-picker-input"
        type="date"
        name={@range_name}
        value={@range_end && Date.to_iso8601(@range_end)}
        min={@min && Date.to_iso8601(@min)}
        max={@max && Date.to_iso8601(@max)}
        required={@required}
        tabindex="-1"
        aria-hidden="true"
        data-part="range-end"
      />
      <div class="ar-date-picker-control">
        <button
          id={"#{@id}-trigger"}
          type="button"
          class="ar-date-picker-trigger"
          disabled={@disabled}
          aria-required={@required}
          aria-invalid={@status == "error" && "true"}
          aria-describedby={@describedby}
          aria-haspopup="dialog"
          aria-expanded={to_string(@default_open)}
          aria-controls={"#{@id}-calendar"}
          data-part="trigger"
        >
          <span
            :if={@mode != "range"}
            class="ar-date-picker-value"
            data-placeholder-active={is_nil(@value)}
            data-part="value"
          >
            {@display_value || @placeholder}
          </span>
          <span :if={@mode == "range"} class="ar-date-picker-range-values" data-part="value">
            <span
              class="ar-date-picker-range-value"
              data-part="range-value-start"
              data-placeholder={@range_start_placeholder}
              data-placeholder-active={is_nil(@range_start)}
            >
              {@range_start && Date.to_iso8601(@range_start)}
              <span :if={is_nil(@range_start)}>{@range_start_placeholder}</span>
            </span>
            <span class="ar-date-picker-range-separator" aria-hidden="true">{@range_separator}</span>
            <span
              class="ar-date-picker-range-value"
              data-part="range-value-end"
              data-placeholder={@range_end_placeholder}
              data-placeholder-active={is_nil(@range_end)}
            >
              {@range_end && Date.to_iso8601(@range_end)}
              <span :if={is_nil(@range_end)}>{@range_end_placeholder}</span>
            </span>
          </span>
          <span class="ar-date-picker-calendar-icon" data-part="calendar-icon">
            <.icon name="calendar" />
          </span>
        </button>
        <button
          :if={@allow_clear && !@disabled}
          type="button"
          class="ar-date-picker-clear"
          aria-label={@clear_label}
          hidden={@clear_hidden}
          data-part="clear"
        >
          <.icon name="close_circle_fill" />
        </button>
      </div>
      <div
        id={"#{@id}-calendar"}
        class="ar-date-picker-positioner"
        role="dialog"
        aria-label={@calendar_label}
        hidden={!@default_open}
        data-part="positioner"
        data-mode={@mode}
      >
        <div :if={@mode in ~w(date range week)} class="ar-date-picker-panels" data-part="panels">
          <.calendar_panel
            :for={{panel, index} <- Enum.with_index(@panels)}
            panel={panel}
            index={index}
            panel_count={length(@panels)}
            weekdays={@weekdays}
          />
        </div>
        <div :if={@mode not in ~w(date range week)} class="ar-date-picker-header">
          <button type="button" class="ar-date-picker-nav" aria-label="上一月" data-part="prev">
            <.icon name="left" />
          </button>
          <span class="ar-date-picker-month" data-part="month-label">{@month_label}</span>
          <button type="button" class="ar-date-picker-nav" aria-label="下一月" data-part="next">
            <.icon name="right" />
          </button>
        </div>
        <div
          :if={@mode in ~w(month quarter year)}
          class="ar-date-picker-days ar-date-picker-periods"
          data-part="periods"
        >
          <button
            :for={period <- @periods}
            type="button"
            class="ar-date-picker-day ar-date-picker-period"
            data-part="period"
            data-date={Date.to_iso8601(period.date)}
            data-outside={period.outside}
            data-selected={period.selected}
            disabled={period.disabled}
            tabindex={if period.active, do: "0", else: "-1"}
            aria-label={period.label}
            aria-pressed={period.selected}
          >
            {period.label}
          </button>
        </div>
        <div :if={@mode == "range"} class="ar-date-picker-footer">
          <button
            type="button"
            class="ar-date-picker-confirm"
            disabled={is_nil(@range_start) || is_nil(@range_end)}
            data-part="confirm"
          >
            {@confirm_label}
          </button>
        </div>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-date-picker-message ar-date-picker-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  defp calendar_panel(assigns) do
    ~H"""
    <section class="ar-date-picker-panel" data-part="panel">
      <div class="ar-date-picker-header">
        <button
          :if={@index == 0}
          type="button"
          class="ar-date-picker-nav"
          aria-label="上一月"
          data-part="prev"
        >
          <.icon name="left" />
        </button>
        <span :if={@index > 0} class="ar-date-picker-nav-placeholder" aria-hidden="true"></span>
        <span class="ar-date-picker-month" data-part="month-label">{@panel.month_label}</span>
        <button
          :if={@index == @panel_count - 1}
          type="button"
          class="ar-date-picker-nav"
          aria-label="下一月"
          data-part="next"
        >
          <.icon name="right" />
        </button>
        <span
          :if={@panel_count > 1 && @index == 0}
          class="ar-date-picker-nav-placeholder ar-date-picker-nav-desktop"
          aria-hidden="true"
        ></span>
        <button
          :if={@panel_count > 1 && @index == 0}
          type="button"
          class="ar-date-picker-nav ar-date-picker-nav-mobile"
          aria-label="下一月"
          data-part="next"
        >
          <.icon name="right" />
        </button>
      </div>
      <div class="ar-date-picker-weekdays" aria-hidden="true">
        <span :for={weekday <- @weekdays} data-part="weekday">{weekday}</span>
      </div>
      <div class="ar-date-picker-days" data-part="days">
        <button
          :for={day <- @panel.days}
          type="button"
          class="ar-date-picker-day"
          data-part="day"
          data-date={Date.to_iso8601(day.date)}
          data-outside={day.outside}
          data-selected={day.selected}
          data-in-range={day.in_range}
          data-range-start={day.range_start}
          data-range-end={day.range_end}
          data-today={day.today}
          disabled={day.disabled}
          tabindex={if day.active, do: "0", else: "-1"}
          aria-label={Date.to_iso8601(day.date)}
          aria-pressed={day.selected || day.in_range}
          aria-current={day.today && "date"}
        >
          <span class="ar-date-picker-day-value">{day.date.day}</span>
        </button>
      </div>
    </section>
    """
  end

  defp normalize_date(nil, _attribute), do: nil
  defp normalize_date("", _attribute), do: nil
  defp normalize_date(%Date{} = value, _attribute), do: value
  defp normalize_date(%DateTime{} = value, _attribute), do: DateTime.to_date(value)
  defp normalize_date(%NaiveDateTime{} = value, _attribute), do: NaiveDateTime.to_date(value)

  defp normalize_date(value, attribute) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      {:error, _} -> raise ArgumentError, "ArcoLive.DatePicker #{attribute} must be an ISO date"
    end
  end

  defp normalize_picker_value(value, "range", _start_of_week), do: normalize_range(value)

  defp normalize_picker_value(value, mode, start_of_week) do
    value
    |> normalize_date("value")
    |> normalize_value(mode, start_of_week)
  end

  defp normalize_range(nil), do: {nil, nil}
  defp normalize_range([]), do: {nil, nil}
  defp normalize_range({start_date, end_date}), do: normalize_range([start_date, end_date])

  defp normalize_range([start_date, end_date]) do
    case {normalize_date(start_date, "value"), normalize_date(end_date, "value")} do
      {nil, nil} ->
        {nil, nil}

      {%Date{} = start_date, %Date{} = end_date} ->
        if Date.compare(start_date, end_date) == :gt,
          do: {end_date, start_date},
          else: {start_date, end_date}

      _ ->
        raise ArgumentError, "ArcoLive.DatePicker range value must include start and end dates"
    end
  end

  defp normalize_range(_value) do
    raise ArgumentError,
          "ArcoLive.DatePicker range value must be a {start_date, end_date} tuple or two-item list"
  end

  defp picker_dates(value, true), do: value |> Tuple.to_list() |> Enum.reject(&is_nil/1)
  defp picker_dates(value, false), do: List.wrap(value)

  defp picker_empty?({nil, nil}, true), do: true
  defp picker_empty?(_value, true), do: false
  defp picker_empty?(value, false), do: is_nil(value)

  defp range_name(nil), do: nil
  defp range_name(name), do: if(String.ends_with?(name, "[]"), do: name, else: name <> "[]")

  defp encode_value({nil, nil}, "range"), do: nil

  defp encode_value({start_date, end_date}, "range") do
    Enum.map_join([start_date, end_date], ",", &Date.to_iso8601/1)
  end

  defp encode_value(value, _mode), do: value && Date.to_iso8601(value)

  defp normalize_value(nil, _mode, _start_of_week), do: nil
  defp normalize_value(value, "date", _start_of_week), do: value

  defp normalize_value(value, "week", start_of_week) do
    first_weekday = if start_of_week == 0, do: 7, else: start_of_week
    Date.add(value, -Integer.mod(Date.day_of_week(value) - first_weekday, 7))
  end

  defp normalize_value(value, "month", _start_of_week), do: Date.beginning_of_month(value)

  defp normalize_value(value, "quarter", _start_of_week) do
    Date.new!(value.year, div(value.month - 1, 3) * 3 + 1, 1)
  end

  defp normalize_value(value, "year", _start_of_week), do: Date.new!(value.year, 1, 1)

  defp display_value({nil, nil}, "range"), do: nil

  defp display_value({start_date, end_date}, "range") do
    "#{Date.to_iso8601(start_date)} 至 #{Date.to_iso8601(end_date)}"
  end

  defp display_value(nil, _mode), do: nil
  defp display_value(value, "date"), do: Date.to_iso8601(value)

  defp display_value(value, "week") do
    {year, week} = :calendar.iso_week_number(Date.to_erl(value))
    "#{year}-W#{String.pad_leading(to_string(week), 2, "0")}"
  end

  defp display_value(value, "month"),
    do: "#{value.year}-#{String.pad_leading(to_string(value.month), 2, "0")}"

  defp display_value(value, "quarter") do
    "#{value.year}-Q#{div(value.month - 1, 3) + 1}"
  end

  defp display_value(value, "year"), do: to_string(value.year)

  defp panel_label(mode, month, locale) when mode in ~w(date range week) do
    if chinese_locale?(locale) do
      "#{month.year}年#{month.month}月"
    else
      Calendar.strftime(month, "%B %Y")
    end
  end

  defp panel_label(mode, month, locale) when mode in ~w(month quarter) do
    if chinese_locale?(locale), do: "#{month.year}年", else: to_string(month.year)
  end

  defp panel_label("year", month, _locale) do
    start = div(month.year, 10) * 10
    "#{start} - #{start + 9}"
  end

  defp calendar_panels(mode, month, active, value, min, max, start_of_week, locale)
       when mode in ~w(date range week) do
    panel_count = if mode == "range", do: 2, else: 1

    Enum.map(0..(panel_count - 1), fn offset ->
      panel_month = shift_month(month, offset)

      %{
        month_label: panel_label(mode, panel_month, locale),
        days: calendar_days(panel_month, active, value, min, max, start_of_week, mode)
      }
    end)
  end

  defp calendar_panels(_mode, _month, _active, _value, _min, _max, _start_of_week, _locale),
    do: []

  defp shift_month(month, amount) do
    month_index = month.year * 12 + month.month - 1 + amount
    Date.new!(div(month_index, 12), rem(month_index, 12) + 1, 1)
  end

  defp calendar_days(month, active, value, min, max, start_of_week, mode) do
    first = Date.beginning_of_month(month)
    first_weekday = if start_of_week == 0, do: 7, else: start_of_week
    offset = Integer.mod(Date.day_of_week(first) - first_weekday, 7)
    start = Date.add(first, -offset)
    today = Date.utc_today()

    for index <- 0..41 do
      date = Date.add(start, index)

      %{
        date: date,
        outside: date.year != month.year || date.month != month.month,
        selected: selected_day?(date, value, mode),
        in_range: in_range?(date, value, mode),
        range_start: range_boundary?(date, value, mode, :start),
        range_end: range_boundary?(date, value, mode, :end),
        today: date == today,
        active: date == active,
        disabled: before_min?(date, min) || after_max?(date, max)
      }
    end
  end

  defp selected_day?(date, {start_date, end_date}, "range"),
    do: date == start_date || date == end_date

  defp selected_day?(_date, nil, _mode), do: false
  defp selected_day?(date, value, "date"), do: date == value

  defp selected_day?(date, value, "week") do
    Date.compare(date, value) in [:eq, :gt] &&
      Date.compare(date, Date.add(value, 6)) in [:eq, :lt]
  end

  defp selected_day?(_date, _value, _mode), do: false

  defp in_range?(_date, {nil, nil}, "range"), do: false

  defp in_range?(date, {start_date, end_date}, "range") do
    Date.compare(date, start_date) != :lt && Date.compare(date, end_date) != :gt
  end

  defp in_range?(_date, _value, _mode), do: false

  defp range_boundary?(date, {start_date, _end_date}, "range", :start),
    do: date == start_date

  defp range_boundary?(date, {_start_date, end_date}, "range", :end), do: date == end_date
  defp range_boundary?(_date, _value, _mode, _boundary), do: false

  defp periods(mode, _month, _active, _value, _min, _max, _locale)
       when mode in ~w(date range week),
       do: []

  defp periods("month", month, active, value, min, max, locale) do
    Enum.map(1..12, fn month_number ->
      date = Date.new!(month.year, month_number, 1)

      label =
        if chinese_locale?(locale),
          do: "#{month_number}月",
          else: Calendar.strftime(date, "%b")

      period(date, label, date == active, date == value, false, min, max)
    end)
  end

  defp periods("quarter", month, active, value, min, max, _locale) do
    Enum.map(0..3, fn index ->
      date = Date.new!(month.year, index * 3 + 1, 1)

      period(date, "Q#{index + 1}", date == active, date == value, false, min, max)
    end)
  end

  defp periods("year", month, active, value, min, max, _locale) do
    decade = div(month.year, 10) * 10

    Enum.map((decade - 1)..(decade + 10), fn year ->
      date = Date.new!(year, 1, 1)

      period(
        date,
        to_string(year),
        date == active,
        date == value,
        year < decade || year > decade + 9,
        min,
        max
      )
    end)
  end

  defp period(date, label, active, selected, outside, min, max) do
    %{
      date: date,
      label: label,
      active: active,
      selected: selected,
      outside: outside,
      disabled: before_min?(date, min) || after_max?(date, max)
    }
  end

  defp before_min?(date, min), do: min && Date.compare(date, min) == :lt
  defp after_max?(date, max), do: max && Date.compare(date, max) == :gt

  defp weekday_names(start_of_week, locale) do
    names =
      if chinese_locale?(locale),
        do: ~w(周日 周一 周二 周三 周四 周五 周六),
        else: ~w(Sun Mon Tue Wed Thu Fri Sat)

    Enum.map(0..6, fn index -> Enum.at(names, Integer.mod(start_of_week + index, 7)) end)
  end

  defp chinese_locale?(locale), do: locale |> String.downcase() |> String.starts_with?("zh")
end
