defmodule ArcoLive.TimePicker do
  @moduledoc """
  Renders an Arco styled time picker with a native time form value.

  Time, DateTime, NaiveDateTime, and ISO-like time strings are normalized to
  24-hour `HH:mm:ss` or `HH:mm`. The hook owns the popup and column keyboard
  navigation. Values outside `min` or `max` are rejected during rendering.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  alias Phoenix.HTML.FormField

  @time_picker_sizes ~w(mini small default large)
  @time_picker_statuses ~w(error warning)

  def time_picker_sizes, do: @time_picker_sizes
  def time_picker_statuses, do: @time_picker_statuses

  attr(:id, :string, required: true, doc: "Unique root ID used by the hook and accessibility.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive picker assigns."
  )

  attr(:name, :string, default: nil, doc: "Native time input name. Optional for standalone use.")
  attr(:value, :any, default: nil, doc: "Selected Time, DateTime, NaiveDateTime, or time string.")
  attr(:label, :string, default: nil, doc: "Visible label associated with the trigger.")
  attr(:placeholder, :string, default: "请选择时间", doc: "Text shown when no time is selected.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the trigger.")
  attr(:error, :string, default: nil, doc: "Error message displayed below the picker.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")

  attr(:size, :string,
    values: @time_picker_sizes,
    default: "default",
    doc: "Controls trigger height, padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @time_picker_statuses],
    default: "default",
    doc: "Applies error or warning styling."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the trigger and time options.")
  attr(:required, :boolean, default: false, doc: "Sets native required and trigger semantics.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:allow_clear, :boolean, default: false, doc: "Shows a button that clears the time.")
  attr(:clear_label, :string, default: "清除时间", doc: "Accessible label for the clear button.")
  attr(:panel_label, :string, default: "选择时间", doc: "Accessible time panel label.")
  attr(:default_open, :boolean, default: false, doc: "Opens the time panel on initial mount.")
  attr(:use_12_hours, :boolean, default: false, doc: "Displays 12-hour options with AM/PM.")

  attr(:show_seconds, :boolean,
    default: true,
    doc: "Shows seconds and includes them in the value."
  )

  attr(:hour_step, :integer, default: 1, doc: "Interval between selectable hours.")
  attr(:minute_step, :integer, default: 1, doc: "Interval between selectable minutes.")
  attr(:second_step, :integer, default: 1, doc: "Interval between selectable seconds.")
  attr(:min, :any, default: nil, doc: "Minimum selectable time.")
  attr(:max, :any, default: nil, doc: "Maximum selectable time.")

  attr(:hide_disabled_options, :boolean,
    default: false,
    doc: "Hides options outside the allowed range instead of disabling them."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event emitted with the 24-hour value string or nil."
  )

  attr(:rest, :global, doc: "Additional attributes for the picker container.")
  slot(:extra, doc: "Additional content displayed below the time columns.")

  def time_picker(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, assigns.value || field.value)
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> time_picker()
  end

  def time_picker(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)

    validate_step!(assigns.hour_step, "hour_step")
    validate_step!(assigns.minute_step, "minute_step")
    validate_step!(assigns.second_step, "second_step")

    value = normalize_time(assigns.value, assigns.show_seconds, "value")
    min = normalize_time(assigns.min, assigns.show_seconds, "min")
    max = normalize_time(assigns.max, assigns.show_seconds, "max")

    if min && max && seconds(min) > seconds(max) do
      raise ArgumentError, "ArcoLive.TimePicker min must not be after max"
    end

    if value && min && seconds(value) < seconds(min) do
      raise ArgumentError, "ArcoLive.TimePicker value must not be before min"
    end

    if value && max && seconds(value) > seconds(max) do
      raise ArgumentError, "ArcoLive.TimePicker value must not be after max"
    end

    errors = assigns.errors || []
    message = assigns.error || List.first(errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    encoded_value = value && format_value(value, assigns.show_seconds)
    min_value = min && format_value(min, assigns.show_seconds)
    max_value = max && format_value(max, assigns.show_seconds)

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
      |> assign(:class, ["ar-time-picker", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:value, value)
      |> assign(:encoded_value, encoded_value)
      |> assign(:min_value, min_value)
      |> assign(:max_value, max_value)
      |> assign(
        :display_value,
        value && display_value(value, assigns.use_12_hours, assigns.show_seconds)
      )
      |> assign(:columns, columns(assigns, value, min, max))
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
      data-disabled={@disabled}
      data-value={@encoded_value}
      data-min={@min_value}
      data-max={@max_value}
      data-twelve-hours={to_string(@use_12_hours)}
      data-show-seconds={to_string(@show_seconds)}
      data-hide-disabled-options={to_string(@hide_disabled_options)}
      data-placeholder={@placeholder}
      data-on-change={@on_change}
      data-default-open={@default_open}
      phx-hook="ArcoLiveTimePicker"
      {@rest}
    >
      <label :if={@label} for={"#{@id}-trigger"} class="ar-time-picker-label">
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-time-picker-required" aria-hidden="true">*</span>
      </label>
      <div :if={@hint && !@show_message} id={"#{@id}-hint"} class="ar-time-picker-hint">{@hint}</div>
      <input
        :if={@name}
        id={"#{@id}-input"}
        class="ar-time-picker-input"
        type="time"
        name={@name}
        value={@encoded_value}
        min={@min_value}
        max={@max_value}
        step={if @show_seconds, do: @second_step, else: @minute_step * 60}
        required={@required}
        tabindex="-1"
        aria-hidden="true"
        data-part="input"
      />
      <div class="ar-time-picker-control">
        <button
          id={"#{@id}-trigger"}
          type="button"
          class="ar-time-picker-trigger"
          disabled={@disabled}
          aria-required={@required}
          aria-invalid={@status == "error" && "true"}
          aria-describedby={@describedby}
          aria-haspopup="dialog"
          aria-expanded={to_string(@default_open)}
          aria-controls={"#{@id}-panel"}
          data-part="trigger"
        >
          <span
            class="ar-time-picker-value"
            data-placeholder-active={is_nil(@value)}
            data-part="value"
          >
            {@display_value || @placeholder}
          </span>
          <span class="ar-time-picker-clock-icon"><.icon name="clock_circle" /></span>
        </button>
        <button
          :if={@allow_clear && !@disabled}
          type="button"
          class="ar-time-picker-clear"
          aria-label={@clear_label}
          hidden={@clear_hidden}
          data-part="clear"
        >
          <.icon name="close_circle_fill" />
        </button>
      </div>
      <div
        id={"#{@id}-panel"}
        class="ar-time-picker-positioner"
        role="dialog"
        aria-label={@panel_label}
        hidden={!@default_open}
        data-part="positioner"
      >
        <div class="ar-time-picker-columns">
          <div
            :for={column <- @columns}
            class="ar-time-picker-column"
            role="listbox"
            aria-label={column.label}
            data-part="column"
            data-unit={column.unit}
          >
            <button
              :for={option <- column.options}
              type="button"
              class="ar-time-picker-option"
              role="option"
              aria-selected={to_string(option.selected)}
              data-part="option"
              data-unit={column.unit}
              data-value={option.value}
              disabled={option.disabled}
              hidden={option.hidden}
              tabindex={if option.selected, do: "0", else: "-1"}
            >
              {option.label}
            </button>
          </div>
        </div>
        <div :if={@extra != []} class="ar-time-picker-extra">{render_slot(@extra)}</div>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-time-picker-message ar-time-picker-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  defp columns(assigns, value, min, max) do
    columns = [
      {:hour, "小时", 0, if(assigns.use_12_hours, do: 11, else: 23), assigns.hour_step},
      {:minute, "分钟", 0, 59, assigns.minute_step}
    ]

    columns =
      if assigns.show_seconds,
        do: columns ++ [{:second, "秒", 0, 59, assigns.second_step}],
        else: columns

    columns = if assigns.use_12_hours, do: columns ++ [{:period, "上午或下午", 0, 1, 1}], else: columns

    Enum.map(columns, fn {unit, label, first, last, step} ->
      options =
        for number <- Enum.to_list(first..last//step) do
          option_value = if unit == :period, do: number, else: number
          option_label = option_label(unit, number, assigns.use_12_hours)
          candidate = candidate_time(value, unit, number, assigns.use_12_hours)
          disabled = outside_range?(candidate, min, max)

          %{
            value: option_value,
            label: option_label,
            selected: selected_option?(value, unit, number, assigns.use_12_hours),
            disabled: disabled,
            hidden: assigns.hide_disabled_options && disabled
          }
        end

      %{unit: Atom.to_string(unit), label: label, options: options}
    end)
  end

  defp candidate_time(value, unit, number, use_12_hours) do
    current = value || Time.new!(0, 0, 0)

    hour =
      cond do
        unit == :period -> rem(current.hour, 12) + number * 12
        unit == :hour && use_12_hours -> number + if(current.hour >= 12, do: 12, else: 0)
        unit == :hour -> number
        true -> current.hour
      end

    minute = if unit == :minute, do: number, else: current.minute
    second = if unit == :second, do: number, else: current.second
    Time.new!(hour, minute, second)
  end

  defp selected_option?(nil, _unit, _number, _use_12_hours), do: false

  defp selected_option?(value, :hour, number, true),
    do: rem(value.hour, 12) == number

  defp selected_option?(value, :hour, number, false), do: value.hour == number
  defp selected_option?(value, :minute, number, _use_12_hours), do: value.minute == number
  defp selected_option?(value, :second, number, _use_12_hours), do: value.second == number
  defp selected_option?(value, :period, number, _use_12_hours), do: div(value.hour, 12) == number

  defp option_label(:period, 0, _use_12_hours), do: "AM"
  defp option_label(:period, 1, _use_12_hours), do: "PM"

  defp option_label(:hour, number, true) do
    number |> rem(12) |> then(&if &1 == 0, do: 12, else: &1) |> pad2()
  end

  defp option_label(_unit, number, _use_12_hours), do: pad2(number)

  defp outside_range?(value, min, max) do
    (min && seconds(value) < seconds(min)) || (max && seconds(value) > seconds(max))
  end

  @doc false
  def normalize_time(value, show_seconds \\ true, attribute \\ "value")
  def normalize_time(nil, _show_seconds, _attribute), do: nil
  def normalize_time("", _show_seconds, _attribute), do: nil

  def normalize_time(%Time{} = value, show_seconds, _attribute),
    do: truncate_seconds(value, show_seconds)

  def normalize_time(%DateTime{} = value, show_seconds, _attribute),
    do: value |> DateTime.to_time() |> truncate_seconds(show_seconds)

  def normalize_time(%NaiveDateTime{} = value, show_seconds, _attribute),
    do: value |> NaiveDateTime.to_time() |> truncate_seconds(show_seconds)

  def normalize_time(value, show_seconds, attribute) when is_binary(value) do
    case Regex.named_captures(
           ~r/^(?<hour>\d{1,2}):(?<minute>\d{2})(?::(?<second>\d{2}))?(?:\s*(?<period>AM|PM|am|pm))?$/,
           String.trim(value)
         ) do
      %{"hour" => hour, "minute" => minute} = captures ->
        build_time(
          hour,
          minute,
          if(captures["second"] in [nil, ""], do: "0", else: captures["second"]),
          if(captures["period"] == "", do: nil, else: captures["period"]),
          show_seconds,
          attribute
        )

      _ ->
        raise ArgumentError, "ArcoLive.TimePicker #{attribute} must be a valid time"
    end
  end

  def normalize_time(_value, _show_seconds, attribute) do
    raise ArgumentError, "ArcoLive.TimePicker #{attribute} must be a valid time"
  end

  defp build_time(hour, minute, second, period, show_seconds, attribute) do
    hour = String.to_integer(hour)

    hour =
      if period do
        if hour not in 1..12,
          do: raise(ArgumentError, "ArcoLive.TimePicker #{attribute} must be a valid time")

        rem(hour, 12) + if(String.downcase(period) == "pm", do: 12, else: 0)
      else
        hour
      end

    Time.new!(hour, String.to_integer(minute), String.to_integer(second))
    |> truncate_seconds(show_seconds)
  rescue
    ArgumentError -> raise ArgumentError, "ArcoLive.TimePicker #{attribute} must be a valid time"
  end

  defp truncate_seconds(%Time{} = value, true), do: %Time{value | microsecond: {0, 0}}

  defp truncate_seconds(%Time{} = value, false),
    do: %Time{value | second: 0, microsecond: {0, 0}}

  defp format_value(value, true),
    do: "#{pad2(value.hour)}:#{pad2(value.minute)}:#{pad2(value.second)}"

  defp format_value(value, false), do: "#{pad2(value.hour)}:#{pad2(value.minute)}"

  defp display_value(value, false, show_seconds), do: format_value(value, show_seconds)

  defp display_value(value, true, show_seconds) do
    hour = value.hour |> rem(12) |> then(&if &1 == 0, do: 12, else: &1) |> pad2()
    base = "#{hour}:#{pad2(value.minute)}"
    base = if show_seconds, do: "#{base}:#{pad2(value.second)}", else: base
    "#{base} #{if value.hour < 12, do: "AM", else: "PM"}"
  end

  defp seconds(value), do: value.hour * 3600 + value.minute * 60 + value.second
  defp pad2(value), do: value |> to_string() |> String.pad_leading(2, "0")

  defp validate_step!(value, attribute) do
    if not is_integer(value) || value <= 0 do
      raise ArgumentError, "ArcoLive.TimePicker #{attribute} must be a positive integer"
    end
  end
end
