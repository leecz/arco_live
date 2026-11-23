defmodule ArcoLive.Radio do
  @moduledoc """
  Renders native radio inputs and radio groups with Arco styling.

  Button-style groups keep native radio semantics and keyboard navigation.
  """

  use Phoenix.Component

  alias Phoenix.HTML.FormField

  @radio_sizes ~w(mini small default large)
  @radio_directions ~w(horizontal vertical)
  @radio_variants ~w(radio button)
  @radio_statuses ~w(error)

  def radio_sizes, do: @radio_sizes
  def radio_directions, do: @radio_directions
  def radio_variants, do: @radio_variants
  def radio_statuses, do: @radio_statuses

  attr(:id, :string, default: nil, doc: "Native radio input ID.")
  attr(:name, :string, default: nil, doc: "Name shared with other radios in the group.")
  attr(:value, :any, required: true, doc: "Value submitted when selected.")
  attr(:checked, :boolean, default: false, doc: "Whether the radio is selected.")
  attr(:disabled, :boolean, default: false, doc: "Disables the native radio.")
  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:label, :string, default: nil, doc: "Visible label. Provide this or the default slot.")
  attr(:description, :string, default: nil, doc: "Helper text linked through aria-describedby.")

  attr(:status, :string,
    values: ["default" | @radio_statuses],
    default: "default",
    doc: "Applies error styling to the radio."
  )

  attr(:variant, :string,
    values: @radio_variants,
    default: "radio",
    doc: "Renders a circular radio or a button-style radio."
  )

  attr(:size, :string,
    values: @radio_sizes,
    default: "default",
    doc: "Controls button-style height, padding, and text size."
  )

  attr(:rest, :global, doc: "Additional native radio attributes and LiveView event bindings.")
  slot(:inner_block, doc: "Rich label content used when `label` is not provided.")

  def radio(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    id = assigns.id || "ar-radio-#{assigns.name || assigns.value}"

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:rest, rest)
      |> assign(:class, ["ar-radio", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:describedby, assigns.description && "#{id}-description")

    ~H"""
    <label
      class={@class}
      style={@style}
      dir={@direction}
      for={@id}
      data-status={@status}
      data-variant={@variant}
      data-size={@size}
      data-disabled={@disabled}
    >
      <input
        id={@id}
        class="ar-radio-input"
        type="radio"
        name={@name}
        value={@value}
        checked={@checked}
        disabled={@disabled}
        required={@required}
        aria-invalid={@status == "error" && "true"}
        aria-describedby={@describedby}
        {@rest}
      />
      <span class="ar-radio-content">
        {if is_nil(@label), do: render_slot(@inner_block), else: @label}
        <span :if={@required && @show_required} class="ar-radio-required" aria-hidden="true">*</span>
      </span>
      <span :if={@description} id={"#{@id}-description"} class="ar-radio-description">
        {@description}
      </span>
    </label>
    """
  end

  attr(:id, :string, default: nil, doc: "Group ID used to derive stable option IDs.")
  attr(:field, FormField, default: nil, doc: "A Phoenix form field used to derive group assigns.")
  attr(:name, :string, default: nil, doc: "Shared option name.")
  attr(:value, :any, default: nil, doc: "Currently selected value, controlled by LiveView.")

  attr(:options, :list,
    default: [],
    doc: "Option labels/values or maps with label/value/disabled/description."
  )

  attr(:label, :string, default: nil, doc: "Visible legend for the radio group.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to every option.")
  attr(:error, :string, doc: "Error message displayed below the group.")
  attr(:errors, :list, doc: "Error messages, typically derived from a Phoenix form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")
  attr(:disabled, :boolean, default: false, doc: "Disables every radio in the group.")

  attr(:direction, :string,
    values: @radio_directions,
    default: "horizontal",
    doc: "Lays out options horizontally or vertically."
  )

  attr(:variant, :string,
    values: @radio_variants,
    default: "radio",
    doc: "Renders circular radios or button-style radios."
  )

  attr(:size, :string,
    values: @radio_sizes,
    default: "default",
    doc: "Controls button-style height, padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @radio_statuses],
    default: "default",
    doc: "Applies error styling to the group."
  )

  attr(:required, :boolean,
    default: false,
    doc: "Sets the native required constraint on options."
  )

  attr(:show_required, :boolean, default: true, doc: "Shows a required indicator in the legend.")

  attr(:change_event, :string,
    default: nil,
    doc: "LiveView change event forwarded to every option."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the fieldset.")

  slot :radio do
    attr(:value, :any, required: true, doc: "Value submitted for this option.")
    attr(:label, :string, required: true, doc: "Visible option label.")
    attr(:description, :string, doc: "Helper text for this option.")
    attr(:disabled, :boolean, doc: "Disables this option.")
  end

  def radio_group(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, Map.get(assigns, :name) || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value)
    |> assign_new(:errors, fn -> Enum.map(field.errors, fn {message, _opts} -> message end) end)
    |> radio_group()
  end

  def radio_group(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> nil end)
      |> assign_new(:error, fn -> nil end)
      |> assign_new(:errors, fn -> [] end)

    {class, rest} = Map.pop(assigns.rest, :class)
    id = assigns.id || "ar-radio-group-#{assigns.name || System.unique_integer([:positive])}"
    options = Enum.map(assigns.options ++ assigns.radio, &normalize_option/1)
    message = assigns.error || List.first(assigns.errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status

    describedby =
      [assigns.hint && !show_message && "#{id}-hint", show_message && "#{id}-error"]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:rest, rest)
      |> assign(:class, ["ar-radio-group", class])
      |> assign(:options, options)
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))

    ~H"""
    <fieldset
      id={@id}
      class={@class}
      disabled={@disabled}
      data-direction={@direction}
      data-variant={@variant}
      data-size={@size}
      data-status={@status}
      {@rest}
    >
      <legend :if={@label} class="ar-radio-group-legend">
        {@label}
        <span :if={@required && @show_required} class="ar-radio-required" aria-hidden="true">*</span>
      </legend>
      <div :if={@hint && !@show_message} id={"#{@id}-hint"} class="ar-radio-group-hint">{@hint}</div>
      <div class="ar-radio-group-options">
        <.radio
          :for={{option, index} <- Enum.with_index(@options)}
          id={"#{@id}-option-#{index}"}
          name={@name}
          value={option.value}
          label={option.label}
          description={option.description}
          checked={selected?(@value, option.value)}
          disabled={@disabled || option.disabled}
          required={@required}
          show_required={false}
          status={@status}
          variant={@variant}
          size={@size}
          aria-describedby={@describedby}
          phx-change={@change_event}
        />
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-radio-group-message ar-radio-error-message"
        role="alert"
      >
        {@message}
      </div>
    </fieldset>
    """
  end

  defp normalize_option(option) when is_map(option) do
    value = Map.get(option, :value) || Map.get(option, "value")
    label = Map.get(option, :label) || Map.get(option, "label") || to_string(value)

    %{
      value: value,
      label: label,
      disabled: Map.get(option, :disabled) || Map.get(option, "disabled") || false,
      description: Map.get(option, :description) || Map.get(option, "description")
    }
  end

  defp normalize_option(value) do
    %{value: value, label: to_string(value), disabled: false, description: nil}
  end

  defp selected?(nil, _value), do: false
  defp selected?(selected, value), do: to_string(selected) == to_string(value)
end
