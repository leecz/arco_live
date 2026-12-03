defmodule ArcoLive.AutoComplete do
  @moduledoc """
  Renders a free-form text input with Arco styled suggestions.

  The native input keeps focus while the `ArcoLiveAutoComplete` hook filters
  options and manages combobox keyboard interaction. `ArcoLive.Input` supplies
  labels, validation, addons, loading, and the local clear action.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Input, only: [input: 1]

  alias ArcoLive.Input
  alias Phoenix.HTML.FormField

  @auto_complete_sizes Input.input_sizes()
  @auto_complete_statuses Input.input_statuses()

  def auto_complete_sizes, do: @auto_complete_sizes
  def auto_complete_statuses, do: @auto_complete_statuses

  attr(:id, :string, required: true, doc: "Unique root ID used for accessibility and hooks.")
  attr(:field, FormField, default: nil, doc: "A Phoenix form field used to derive input assigns.")
  attr(:name, :string, default: nil, doc: "Native input name. Omit for a standalone control.")

  attr(:value, :any,
    default: nil,
    doc: "Current text value, including values absent from options. Defaults to an empty string."
  )

  attr(:options, :list,
    default: [],
    doc: "Suggestion strings or maps with value, label, disabled, description, and icon."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the native input.")
  attr(:sublabel, :string, default: nil, doc: "Secondary text displayed after the label.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the input.")
  attr(:placeholder, :string, default: "请输入", doc: "Short example or hint shown while empty.")
  attr(:error, :string, default: nil, doc: "Error message displayed instead of the hint.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")

  attr(:size, :string,
    values: @auto_complete_sizes,
    default: "default",
    doc: "Controls input height, horizontal padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @auto_complete_statuses],
    default: "default",
    doc: "Applies error or warning styling. Error messages also select error status."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the input and suggestion interaction.")
  attr(:readonly, :boolean, default: false, doc: "Prevents editing without disabling focus.")
  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:loading, :boolean, default: false, doc: "Displays a loading spinner inside the input.")
  attr(:allow_clear, :boolean, default: false, doc: "Shows a clear button for editable text.")
  attr(:clear_label, :string, default: "清除输入", doc: "Accessible label for the clear button.")

  attr(:filter_option, :boolean,
    default: true,
    doc: "Filters suggestions by a substring match against their values."
  )

  attr(:strict, :boolean,
    default: false,
    doc: "Makes suggestion filtering case-sensitive."
  )

  attr(:default_active_first_option, :boolean,
    default: true,
    doc: "Highlights the first enabled suggestion when the list opens."
  )

  attr(:open_on_focus, :boolean,
    default: true,
    doc: "Opens suggestions when the input receives focus."
  )

  attr(:close_on_select, :boolean, default: true, doc: "Closes suggestions after selection.")
  attr(:empty_text, :string, default: "暂无选项", doc: "Text shown when no suggestions match.")
  attr(:default_open, :boolean, default: false, doc: "Opens suggestions on initial mount.")

  attr(:open, :boolean,
    default: nil,
    doc: "Explicitly controls visibility. LiveView updates override the current local state."
  )

  attr(:on_search, :string,
    default: nil,
    doc: "LiveView event emitted with the current text after input or clearing."
  )

  attr(:on_select, :string,
    default: nil,
    doc: "LiveView event emitted with the selected suggestion value and label."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event emitted with value and reason: input, select, or clear."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event emitted with open and the visibility change reason."
  )

  attr(:on_clear, :string, default: nil, doc: "LiveView event emitted after the text is cleared.")

  attr(:rest, :global,
    include: ~w(autocomplete autocorrect autocapitalize spellcheck inputmode enterkeyhint),
    doc: "Additional native input attributes and LiveView event bindings."
  )

  slot(:prefix, doc: "Icon or text rendered inside the input before its value.")
  slot(:suffix, doc: "Icon or text rendered inside the input after its value.")
  slot(:addon_before, doc: "Attached content rendered before the input control.")
  slot(:addon_after, doc: "Attached content rendered after the input control.")

  def auto_complete(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value || "")
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> auto_complete()
  end

  def auto_complete(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    value = to_string(assigns.value || "")
    options = Enum.map(assigns.options, &normalize_option/1)
    initial_open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    assigns =
      assigns
      |> assign(:rest, Map.put_new(rest, :autocomplete, "off"))
      |> assign(:class, ["ar-auto-complete", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:value, value)
      |> assign(:options, options)
      |> assign(:initial_open, initial_open)

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      dir={@direction}
      data-value={@value}
      data-open={if is_nil(@open), do: nil, else: to_string(@open)}
      data-default-open={to_string(@default_open)}
      data-disabled={to_string(@disabled)}
      data-readonly={to_string(@readonly)}
      data-filter-option={to_string(@filter_option)}
      data-strict={to_string(@strict)}
      data-default-active-first-option={to_string(@default_active_first_option)}
      data-open-on-focus={to_string(@open_on_focus)}
      data-close-on-select={to_string(@close_on_select)}
      data-on-search={@on_search}
      data-on-select={@on_select}
      data-on-change={@on_change}
      data-on-open-change={@on_open_change}
      data-on-clear={@on_clear}
      phx-hook="ArcoLiveAutoComplete"
    >
      <div class="ar-auto-complete-control">
        <.input
          id={"#{@id}-input"}
          name={@name}
          standalone={true}
          class="ar-auto-complete-input"
          value={@value}
          label={@label}
          sublabel={@sublabel}
          hint={@hint}
          error={@error}
          errors={@errors || []}
          show_error_message={@show_error_message}
          placeholder={@placeholder}
          size={@size}
          status={@status}
          disabled={@disabled}
          readonly={@readonly}
          required={@required}
          show_required={@show_required}
          loading={@loading}
          allow_clear={@allow_clear}
          clear_label={@clear_label}
          role="combobox"
          aria-autocomplete="list"
          aria-haspopup="listbox"
          aria-expanded={to_string(@initial_open)}
          aria-controls={"#{@id}-listbox"}
          {@rest}
        >
          <:prefix :if={@prefix != []}>{render_slot(@prefix)}</:prefix>
          <:suffix :if={@suffix != []}>{render_slot(@suffix)}</:suffix>
          <:addon_before :if={@addon_before != []}>{render_slot(@addon_before)}</:addon_before>
          <:addon_after :if={@addon_after != []}>{render_slot(@addon_after)}</:addon_after>
        </.input>
        <div
          class="ar-auto-complete-positioner"
          data-part="positioner"
          hidden={!@initial_open}
        >
          <ul
            id={"#{@id}-listbox"}
            class="ar-auto-complete-listbox"
            role="listbox"
            aria-label={@label || @placeholder}
            data-part="listbox"
            hidden={!@initial_open}
          >
            <li
              class="ar-auto-complete-empty"
              data-part="empty"
              hidden={@options != []}
            >
              {@empty_text}
            </li>
            <li
              :for={{option, index} <- Enum.with_index(@options)}
              id={"#{@id}-option-#{index}"}
              class="ar-auto-complete-option"
              role="option"
              aria-selected="false"
              aria-disabled={to_string(option.disabled)}
              data-part="option"
              data-value={option.value}
              data-label={option.label}
              data-disabled={option.disabled}
            >
              <.icon :if={option.icon} name={option.icon} />
              <span class="ar-auto-complete-option-text">
                <span class="ar-auto-complete-option-label">{option.label}</span>
                <span :if={option.description} class="ar-auto-complete-option-description">
                  {option.description}
                </span>
              </span>
            </li>
          </ul>
        </div>
      </div>
    </div>
    """
  end

  defp normalize_option(option) when is_map(option) do
    value = Map.get(option, :value) || Map.get(option, "value")
    label = Map.get(option, :label) || Map.get(option, "label") || to_string(value)

    %{
      value: to_string(value),
      label: to_string(label),
      disabled: Map.get(option, :disabled) || Map.get(option, "disabled") || false,
      description: Map.get(option, :description) || Map.get(option, "description"),
      icon: Map.get(option, :icon) || Map.get(option, "icon")
    }
  end

  defp normalize_option(value) do
    %{
      value: to_string(value),
      label: to_string(value),
      disabled: false,
      description: nil,
      icon: nil
    }
  end
end
