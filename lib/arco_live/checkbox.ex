defmodule ArcoLive.Checkbox do
  @moduledoc """
  Renders native checkboxes and checkbox groups with Arco styling.

  The native input preserves form submission and keyboard interaction. The
  `ArcoLiveCheckbox` hook synchronizes the DOM-only indeterminate state.
  """

  use Phoenix.Component

  alias Phoenix.HTML.FormField

  @checkbox_statuses ~w(error)
  @checkbox_group_directions ~w(horizontal vertical)

  def checkbox_statuses, do: @checkbox_statuses
  def checkbox_group_directions, do: @checkbox_group_directions

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive checkbox assigns."
  )

  attr(:id, :string, doc: "Native input ID. Defaults to the field ID or a generated ID.")
  attr(:name, :string, doc: "Native form control name. Optional for standalone checkboxes.")
  attr(:value, :any, default: "true", doc: "Value submitted when the checkbox is checked.")

  attr(:checked, :boolean,
    doc: "Current checked state. Defaults to the form field value or false."
  )

  attr(:indeterminate, :boolean,
    default: false,
    doc: "Shows the mixed, partially selected state."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the native checkbox.")

  attr(:status, :string,
    values: ["default" | @checkbox_statuses],
    default: "default",
    doc: "Applies error styling. Error messages also select error status."
  )

  attr(:label, :string, default: nil, doc: "Visible label. Provide this or the default slot.")
  attr(:description, :string, default: nil, doc: "Helper text linked through aria-describedby.")
  attr(:error, :string, doc: "Error message displayed below the checkbox.")
  attr(:errors, :list, doc: "Error messages, typically derived from a Phoenix form field.")

  attr(:show_error_message, :boolean,
    default: true,
    doc: "Shows the first error message below the checkbox."
  )

  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a visual required indicator next to the label."
  )

  attr(:multiple, :boolean,
    default: false,
    doc: "Uses array-style names and omits the unchecked hidden value."
  )

  attr(:rest, :global, doc: "Additional native checkbox attributes and LiveView event bindings.")

  slot(:inner_block, doc: "Rich label content used when `label` is not provided.")
  slot(:icon, doc: "Custom indicator shown only in the checked state.")

  def checkbox(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign_new(:name, fn -> if assigns.multiple, do: field.name <> "[]", else: field.name end)
    |> assign_new(:checked, fn -> Phoenix.HTML.Form.normalize_value("checkbox", field.value) end)
    |> assign_new(:errors, fn -> Enum.map(field.errors, fn {message, _opts} -> message end) end)
    |> checkbox()
  end

  def checkbox(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:checked, fn -> false end)
      |> assign_new(:error, fn -> nil end)
      |> assign_new(:errors, fn -> [] end)

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)

    id =
      Map.get(assigns, :id) ||
        if(assigns.name,
          do: "ar-checkbox-#{assigns.name}",
          else: "ar-checkbox-#{System.unique_integer([:positive])}"
        )

    message = assigns.error || List.first(assigns.errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status

    describedby =
      [assigns.description && "#{id}-description", show_message && "#{id}-error"]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:root_id, "#{id}-root")
      |> assign(:rest, rest)
      |> assign(:class, ["ar-checkbox", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:checked, assigns.checked && !assigns.indeterminate)

    ~H"""
    <div
      id={@root_id}
      class={@class}
      style={@style}
      dir={@direction}
      data-status={@status}
      data-disabled={@disabled}
      data-indeterminate={@indeterminate}
      phx-hook="ArcoLiveCheckbox"
    >
      <input :if={@name && !@multiple} type="hidden" name={@name} value="false" />
      <label class="ar-checkbox-label" for={@id}>
        <span class="ar-checkbox-box">
          <input
            id={@id}
            class="ar-checkbox-input"
            type="checkbox"
            name={@name}
            value={@value}
            checked={@checked}
            disabled={@disabled}
            required={@required}
            aria-checked={@indeterminate && "mixed"}
            aria-invalid={@status == "error" && "true"}
            aria-describedby={@describedby}
            data-custom-icon={@icon != []}
            data-checkbox-control
            {@rest}
          />
          <span :if={@icon != []} class="ar-checkbox-custom-icon" aria-hidden="true">
            {render_slot(@icon)}
          </span>
        </span>
        <span class="ar-checkbox-text">
          {if is_nil(@label), do: render_slot(@inner_block), else: @label}
          <span :if={@required && @show_required} class="ar-checkbox-required" aria-hidden="true">
            *
          </span>
        </span>
      </label>
      <div :if={@description} id={"#{@id}-description"} class="ar-checkbox-description">
        {@description}
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-checkbox-message ar-checkbox-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  attr(:id, :string, default: nil, doc: "Group ID used to derive stable option IDs.")
  attr(:name, :string, default: nil, doc: "Shared option name. Array-style `[]` is added.")

  attr(:value, :list,
    default: [],
    doc: "Currently selected option values, controlled by LiveView."
  )

  attr(:options, :list,
    required: true,
    doc: "Option labels/values or maps with label/value/disabled/description."
  )

  attr(:label, :string, default: nil, doc: "Visible legend for the checkbox group.")
  attr(:disabled, :boolean, default: false, doc: "Disables every checkbox in the group.")

  attr(:direction, :string,
    values: @checkbox_group_directions,
    default: "horizontal",
    doc: "Lays out options horizontally or vertically."
  )

  attr(:status, :string,
    values: ["default" | @checkbox_statuses],
    default: "default",
    doc: "Applies error styling to the group."
  )

  attr(:change_event, :string,
    default: nil,
    doc: "LiveView change event forwarded to every option."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the fieldset.")

  def checkbox_group(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)

    group_id =
      assigns.id || "ar-checkbox-group-#{assigns.name || System.unique_integer([:positive])}"

    options =
      assigns.options
      |> Enum.with_index()
      |> Enum.map(fn {option, index} -> normalize_option(option, group_id, index) end)

    assigns =
      assigns
      |> assign(:id, group_id)
      |> assign(:rest, rest)
      |> assign(:class, ["ar-checkbox-group", class])
      |> assign(:options, options)

    ~H"""
    <fieldset
      id={@id}
      class={@class}
      disabled={@disabled}
      data-direction={@direction}
      data-status={@status}
      {@rest}
    >
      <legend :if={@label} class="ar-checkbox-group-legend">{@label}</legend>
      <div class="ar-checkbox-group-options">
        <.checkbox
          :for={option <- @options}
          id={option.id}
          name={@name && "#{@name}[]"}
          value={option.value}
          checked={option.value in @value}
          label={option.label}
          description={option.description}
          disabled={@disabled || option.disabled}
          status={@status}
          multiple
          phx-change={@change_event}
        />
      </div>
    </fieldset>
    """
  end

  defp normalize_option(option, group_id, index) when is_map(option) do
    value = Map.get(option, :value) || Map.get(option, "value")
    label = Map.get(option, :label) || Map.get(option, "label") || to_string(value)

    %{
      id: option_id(option, group_id, index, value),
      value: value,
      label: label,
      disabled: Map.get(option, :disabled) || Map.get(option, "disabled") || false,
      description: Map.get(option, :description) || Map.get(option, "description")
    }
  end

  defp normalize_option(value, group_id, index) do
    %{
      id: "#{group_id}-option-#{index}",
      value: value,
      label: to_string(value),
      disabled: false,
      description: nil
    }
  end

  defp option_id(option, group_id, index, value) do
    Map.get(option, :id) || Map.get(option, "id") || "#{group_id}-option-#{index}-#{value}"
  end
end
