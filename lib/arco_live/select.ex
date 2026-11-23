defmodule ArcoLive.Select do
  @moduledoc """
  Renders an accessible single-select dropdown with Arco styling.

  The `ArcoLiveSelect` hook owns keyboard navigation and option state. The hidden
  native select preserves form submission while LiveView owns the selected value.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  alias Phoenix.HTML.FormField

  @select_sizes ~w(mini small default large)
  @select_statuses ~w(error warning)

  def select_sizes, do: @select_sizes
  def select_statuses, do: @select_statuses

  attr(:id, :string, required: true, doc: "Unique root ID used for accessibility and the hook.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive select assigns."
  )

  attr(:name, :string, doc: "Native hidden select name. Optional for standalone selects.")

  attr(:value, :any,
    default: nil,
    doc: "Selected option value, or a list of values in multiple mode."
  )

  attr(:mode, :string,
    values: ~w(single multiple),
    default: "single",
    doc: "Selects one option or toggles multiple options with tag labels."
  )

  attr(:options, :list,
    default: [],
    doc: "Option labels/values or maps with label/value/disabled/icon."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the trigger button.")

  attr(:placeholder, :string,
    default: "Select an option",
    doc: "Text shown when no value is selected."
  )

  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the trigger.")
  attr(:error, :string, doc: "Error message displayed below the select.")
  attr(:errors, :list, doc: "Error messages, typically derived from a Phoenix form field.")

  attr(:show_error_message, :boolean,
    default: true,
    doc: "Shows the first error message below the select."
  )

  attr(:size, :string,
    values: @select_sizes,
    default: "default",
    doc: "Controls trigger height, padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @select_statuses],
    default: "default",
    doc: "Applies error or warning styling. Error messages also select error status."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the trigger and option interaction.")
  attr(:loading, :boolean, default: false, doc: "Shows a loading spinner in the trigger.")

  attr(:required, :boolean,
    default: false,
    doc: "Marks the trigger and hidden select as required."
  )

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:allow_clear, :boolean,
    default: false,
    doc: "Shows a button that clears the selected value."
  )

  attr(:clear_label, :string,
    default: "Clear selection",
    doc: "Accessible label for the clear button."
  )

  attr(:empty_text, :string,
    default: "No options",
    doc: "Text shown when the option list is empty."
  )

  attr(:default_open, :boolean, default: false, doc: "Opens the dropdown on initial mount.")

  attr(:on_value_change, :string,
    default: nil,
    doc: "LiveView event emitted with the selected value array and valueAsString."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the select container.")

  slot(:prefix, doc: "Icon or text rendered inside the trigger before its value.")

  slot :item do
    attr(:value, :any, required: true, doc: "Value submitted for this option.")
    attr(:label, :string, required: true, doc: "Visible option label.")
    attr(:disabled, :boolean, doc: "Disables this option.")
    attr(:icon, :string, doc: "Built-in icon shown before the option label.")
  end

  def select(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id, field.id))
    |> assign_new(:name, fn -> field.name end)
    |> assign(:value, Map.get(assigns, :value) || field.value)
    |> assign_new(:errors, fn -> Enum.map(field.errors, fn {message, _opts} -> message end) end)
    |> select()
  end

  def select(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:error, fn -> nil end)
      |> assign_new(:errors, fn -> [] end)

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)

    options = Enum.map(assigns.options ++ assigns.item, &normalize_option/1)
    values = normalize_values(assigns.value, assigns.mode)

    selected_options =
      Enum.flat_map(values, fn value ->
        case Enum.find(options, &(&1.value == value)) do
          nil -> []
          option -> [option]
        end
      end)

    selected = if assigns.mode == "single", do: List.first(selected_options), else: nil
    message = assigns.error || List.first(assigns.errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status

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
      |> assign(:class, ["ar-select", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:options, options)
      |> assign(:values, values)
      |> assign(:encoded_value, encode_values(values, assigns.mode))
      |> assign(:selected, selected)
      |> assign(:selected_options, selected_options)
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:clear_hidden, values == [] || assigns.disabled)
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
      data-name={@name}
      data-value={@encoded_value}
      data-on-value-change={@on_value_change}
      data-default-open={@default_open}
      phx-hook="ArcoLiveSelect"
      {@rest}
    >
      <label :if={@label} for={"#{@id}-trigger"} class="ar-select-label">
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
        <option :for={option <- @options} value={option.value} selected={option.value in @values}>
          {option.label}
        </option>
      </select>
      <div class="ar-select-control">
        <span :if={@prefix != []} class="ar-select-prefix">{render_slot(@prefix)}</span>
        <button
          id={"#{@id}-trigger"}
          type="button"
          class="ar-select-trigger"
          disabled={@disabled}
          aria-required={@required}
          aria-invalid={@status == "error" && "true"}
          aria-describedby={@describedby}
          data-part="trigger"
        >
          <span
            class="ar-select-value"
            data-placeholder={@placeholder}
            data-placeholder-active={!@has_value}
            data-part="label-wrapper"
          >
            <span :if={@mode == "single"} data-part="label">
              {@selected[:label] || @placeholder}
            </span>
            <span :if={@mode == "multiple"} data-part="label" hidden={@has_value}>
              {@placeholder}
            </span>
            <span :if={@mode == "multiple"} class="ar-select-tags" data-part="tags">
              <span
                :for={option <- @selected_options}
                class="ar-select-tag"
                data-part="tag"
                data-value={option.value}
              >
                {option.label}
              </span>
            </span>
          </span>
          <span :if={@loading} class="ar-select-spinner" aria-hidden="true"></span>
          <span class="ar-select-arrow" data-part="indicator">
            <.icon name="down" />
          </span>
        </button>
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
        <ul class="ar-select-content" data-part="content" hidden={!@default_open}>
          <li :if={@options == []} class="ar-select-empty">{@empty_text}</li>
          <li
            :for={option <- @options}
            class="ar-select-option"
            data-part="item"
            data-value={option.value}
            data-label={option.label}
            data-disabled={option.disabled}
          >
            <.icon :if={option.icon} name={option.icon} />
            <span>{option.label}</span>
            <.icon class="ar-select-option-check" name="check" />
          </li>
        </ul>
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

  defp normalize_values(nil, _mode), do: []
  defp normalize_values(value, "multiple"), do: value |> List.wrap() |> Enum.map(&to_string/1)
  defp normalize_values(value, _mode), do: [to_string(value)]

  defp encode_values(values, "multiple") do
    Enum.map_join(values, ",", &URI.encode_www_form/1)
  end

  defp encode_values(values, _mode), do: List.first(values)

  defp select_name(name, "single"), do: name

  defp select_name(name, "multiple") do
    if String.ends_with?(name, "[]"), do: name, else: name <> "[]"
  end

  defp normalize_option(option) when is_map(option) do
    value = Map.get(option, :value) || Map.get(option, "value")
    label = Map.get(option, :label) || Map.get(option, "label") || to_string(value)

    %{
      value: to_string(value),
      label: label,
      disabled: Map.get(option, :disabled) || Map.get(option, "disabled") || false,
      icon: Map.get(option, :icon) || Map.get(option, "icon")
    }
  end

  defp normalize_option(value) do
    %{value: to_string(value), label: to_string(value), disabled: false, icon: nil}
  end
end
