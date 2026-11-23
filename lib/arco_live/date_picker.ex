defmodule ArcoLive.DatePicker do
  @moduledoc """
  Renders a single-date picker with a native form value and calendar popup.

  Date, DateTime, NaiveDateTime, and ISO 8601 date strings are normalized to
  `YYYY-MM-DD`. The hook owns popup, month navigation, and keyboard interaction.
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
  attr(:placeholder, :string, default: "Select date", doc: "Text shown when no date is selected.")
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
    default: "Clear date",
    doc: "Accessible label for the clear button."
  )

  attr(:calendar_label, :string, default: "Choose date", doc: "Accessible calendar dialog label.")
  attr(:default_open, :boolean, default: false, doc: "Opens the calendar on initial mount.")
  attr(:min, :any, default: nil, doc: "Minimum selectable Date or ISO 8601 date.")
  attr(:max, :any, default: nil, doc: "Maximum selectable Date or ISO 8601 date.")

  attr(:start_of_week, :integer,
    default: 1,
    doc: "First weekday: 0 for Sunday, 1 for Monday, through 6."
  )

  attr(:locale, :string,
    default: "en-US",
    doc: "BCP 47 locale used for month and weekday names."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event emitted with the selected ISO value or nil."
  )

  attr(:rest, :global, doc: "Additional attributes for the picker container.")

  def date_picker(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, Map.get(assigns, :name) || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value)
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> date_picker()
  end

  def date_picker(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)

    value =
      assigns.value
      |> normalize_date("value")
      |> normalize_value(assigns.mode, assigns.start_of_week)

    min = normalize_date(assigns.min, "min")
    max = normalize_date(assigns.max, "max")

    if value && min && Date.compare(value, min) == :lt do
      raise ArgumentError, "ArcoLive.DatePicker value must not be before min"
    end

    if value && max && Date.compare(value, max) == :gt do
      raise ArgumentError, "ArcoLive.DatePicker value must not be after max"
    end

    if assigns.start_of_week not in 0..6 do
      raise ArgumentError, "ArcoLive.DatePicker start_of_week must be between 0 and 6"
    end

    errors = assigns.errors || []
    message = assigns.error || List.first(errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    month = value || Date.utc_today()
    active = value || Date.utc_today()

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
      |> assign(:class, ["ar-date-picker", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:value, value)
      |> assign(:min, min)
      |> assign(:max, max)
      |> assign(:month, month)
      |> assign(
        :days,
        calendar_days(month, active, value, min, max, assigns.start_of_week, assigns.mode)
      )
      |> assign(:periods, periods(assigns.mode, month, active, value, min, max))
      |> assign(:display_value, display_value(value, assigns.mode))
      |> assign(:weekdays, weekday_names(assigns.start_of_week))
      |> assign(:month_label, panel_label(assigns.mode, month))
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:clear_hidden, is_nil(value) || assigns.disabled)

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
      data-value={@value && Date.to_iso8601(@value)}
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
        :if={@name}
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
            class="ar-date-picker-value"
            data-placeholder-active={is_nil(@value)}
            data-part="value"
          >
            {@display_value || @placeholder}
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
        <div class="ar-date-picker-header">
          <button
            type="button"
            class="ar-date-picker-nav"
            aria-label="Previous month"
            data-part="prev"
          >
            <.icon name="left" />
          </button>
          <span class="ar-date-picker-month" data-part="month-label">{@month_label}</span>
          <button type="button" class="ar-date-picker-nav" aria-label="Next month" data-part="next">
            <.icon name="right" />
          </button>
        </div>
        <div
          class="ar-date-picker-weekdays"
          aria-hidden="true"
          hidden={@mode not in ~w(date week)}
        >
          <span :for={weekday <- @weekdays} data-part="weekday">{weekday}</span>
        </div>
        <div
          :if={@mode in ~w(date week)}
          class="ar-date-picker-days"
          data-part="days"
        >
          <button
            :for={day <- @days}
            type="button"
            class="ar-date-picker-day"
            data-part="day"
            data-date={Date.to_iso8601(day.date)}
            data-outside={day.outside}
            data-selected={day.selected}
            data-today={day.today}
            disabled={day.disabled}
            tabindex={if day.active, do: "0", else: "-1"}
            aria-label={Date.to_iso8601(day.date)}
            aria-pressed={day.selected}
            aria-current={day.today && "date"}
          >
            {day.date.day}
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

  defp panel_label(mode, month) when mode in ~w(date week), do: Calendar.strftime(month, "%B %Y")
  defp panel_label(mode, month) when mode in ~w(month quarter), do: to_string(month.year)

  defp panel_label("year", month) do
    start = div(month.year, 10) * 10
    "#{start} - #{start + 9}"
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
        today: date == today,
        active: date == active,
        disabled: before_min?(date, min) || after_max?(date, max)
      }
    end
  end

  defp selected_day?(_date, nil, _mode), do: false
  defp selected_day?(date, value, "date"), do: date == value

  defp selected_day?(date, value, "week") do
    Date.compare(date, value) in [:eq, :gt] &&
      Date.compare(date, Date.add(value, 6)) in [:eq, :lt]
  end

  defp selected_day?(_date, _value, _mode), do: false

  defp periods(mode, _month, _active, _value, _min, _max) when mode in ~w(date week), do: []

  defp periods("month", month, active, value, min, max) do
    Enum.map(1..12, fn month_number ->
      date = Date.new!(month.year, month_number, 1)
      period(date, Calendar.strftime(date, "%b"), date == active, date == value, false, min, max)
    end)
  end

  defp periods("quarter", month, active, value, min, max) do
    Enum.map(0..3, fn index ->
      date = Date.new!(month.year, index * 3 + 1, 1)

      period(date, "Q#{index + 1}", date == active, date == value, false, min, max)
    end)
  end

  defp periods("year", month, active, value, min, max) do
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

  defp weekday_names(start_of_week) do
    names = ~w(Sun Mon Tue Wed Thu Fri Sat)
    Enum.map(0..6, fn index -> Enum.at(names, Integer.mod(start_of_week + index, 7)) end)
  end
end
