defmodule ArcoLive.Mentions do
  @moduledoc """
  Renders a native textarea with Arco styled mention suggestions.

  The `ArcoLiveMentions` hook detects trigger prefixes at the caret, filters
  options, and keeps keyboard focus in the textarea. Selecting an option replaces
  only the active trigger text and preserves the surrounding content.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  alias ArcoLive.Input
  alias Phoenix.HTML.FormField

  @mentions_sizes Input.input_sizes()
  @mentions_statuses Input.input_statuses()
  @mentions_positions ~w(top tl tr bottom bl br)
  @mentions_resize ~w(none both vertical horizontal)

  def mentions_sizes, do: @mentions_sizes
  def mentions_statuses, do: @mentions_statuses
  def mentions_positions, do: @mentions_positions
  def mentions_resize, do: @mentions_resize

  attr(:id, :string, required: true, doc: "Unique root ID used for accessibility and the hook.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive textarea assigns."
  )

  attr(:name, :string, default: nil, doc: "Native textarea name. Omit for a standalone control.")

  attr(:value, :any,
    default: nil,
    doc: "Current textarea value. Defaults to an empty string."
  )

  attr(:options, :list,
    default: [],
    doc: "Suggestion strings or maps with value, label, disabled, description, and icon."
  )

  attr(:prefix, :any,
    default: "@",
    doc: "Trigger prefix string or list of strings, such as `@` or `[\"@\", \"#\"]`."
  )

  attr(:split, :string,
    default: " ",
    doc: "Separator inserted around a selected mention when adjacent text needs one."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the textarea.")
  attr(:sublabel, :string, default: nil, doc: "Secondary text displayed after the label.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the textarea.")
  attr(:placeholder, :string, default: "请输入", doc: "Short example or hint shown while empty.")
  attr(:error, :string, default: nil, doc: "Error message displayed instead of the hint.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")

  attr(:size, :string,
    values: @mentions_sizes,
    default: "default",
    doc: "Controls textarea padding and text size."
  )

  attr(:status, :string,
    values: ["default" | @mentions_statuses],
    default: "default",
    doc: "Applies error or warning styling. Error messages also select error status."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the textarea and mention interaction.")
  attr(:readonly, :boolean, default: false, doc: "Prevents editing without disabling focus.")
  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:rows, :integer, default: 1, doc: "Number of visible text rows in the native textarea.")

  attr(:resize, :string,
    values: @mentions_resize,
    default: "vertical",
    doc: "Sets the native textarea resize direction."
  )

  attr(:max_length, :integer, default: nil, doc: "Sets the native maxlength constraint.")

  attr(:show_word_limit, :boolean,
    default: false,
    doc: "Shows the current character count next to max_length."
  )

  attr(:loading, :boolean, default: false, doc: "Displays a loading spinner inside the textarea.")
  attr(:allow_clear, :boolean, default: false, doc: "Shows a clear button for editable text.")
  attr(:clear_label, :string, default: "清除输入", doc: "Accessible label for the clear button.")
  attr(:filter_option, :boolean, default: true, doc: "Filters suggestions by their values.")
  attr(:strict, :boolean, default: false, doc: "Makes suggestion filtering case-sensitive.")

  attr(:default_active_first_option, :boolean,
    default: true,
    doc: "Highlights the first enabled suggestion when the list opens."
  )

  attr(:empty_text, :string, default: "暂无选项", doc: "Text shown when no suggestions match.")

  attr(:position, :string,
    values: @mentions_positions,
    default: "bl",
    doc: "Places suggestions above or below and aligns them to either textarea edge."
  )

  attr(:align_textarea, :boolean,
    default: true,
    doc: "Makes the suggestion popup as wide as the textarea."
  )

  attr(:on_search, :string,
    default: nil,
    doc: "LiveView event emitted with query and prefix when the active mention changes."
  )

  attr(:on_select, :string,
    default: nil,
    doc: "LiveView event emitted with value, label, and prefix after selection."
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
    include:
      ~w(autocomplete autocorrect autocapitalize spellcheck inputmode enterkeyhint minlength),
    doc: "Additional native textarea attributes and LiveView event bindings."
  )

  def mentions(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value || "")
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> mentions()
  end

  def mentions(assigns) do
    if assigns.rows < 1 do
      raise ArgumentError, "ArcoLive.Mentions rows must be a positive integer"
    end

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    value = to_string(assigns.value || "")
    options = Enum.map(assigns.options, &normalize_option/1)
    errors = assigns.errors || []
    message = assigns.error || List.first(errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    word_limit? = assigns.show_word_limit && not is_nil(assigns.max_length)
    input_id = "#{assigns.id}-input"

    describedby =
      [
        assigns.hint && !show_message && "#{input_id}-hint",
        show_message && "#{input_id}-error",
        word_limit? && "#{assigns.id}-limit"
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assigns
      |> assign(:rest, Map.put_new(rest, :autocomplete, "off"))
      |> assign(:class, ["ar-mentions", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:value, value)
      |> assign(:options, options)
      |> assign(:prefixes, assigns.prefix |> List.wrap() |> Enum.map(&to_string/1))
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:word_limit?, word_limit?)
      |> assign(:character_count, value |> String.codepoints() |> length())
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(
        :placement,
        if(String.starts_with?(assigns.position, "t"), do: "top", else: "bottom")
      )

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      dir={@direction}
      data-size={@size}
      data-status={@status}
      data-position={@position}
      data-resize={@resize}
      data-value={@value}
      data-prefixes={@prefixes |> Enum.map(&URI.encode_www_form/1) |> Enum.join("\u001F")}
      data-split={@split}
      data-disabled={to_string(@disabled)}
      data-readonly={to_string(@readonly)}
      data-filter-option={to_string(@filter_option)}
      data-strict={to_string(@strict)}
      data-default-active-first-option={to_string(@default_active_first_option)}
      data-on-search={@on_search}
      data-on-select={@on_select}
      data-on-change={@on_change}
      data-on-open-change={@on_open_change}
      data-on-clear={@on_clear}
      phx-hook="ArcoLiveMentions"
    >
      <label :if={@label} for={"#{@id}-input"} class="ar-input-label ar-mentions-label">
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-input-required" aria-hidden="true">*</span>
        <span :if={@sublabel} class="ar-input-sublabel">{@sublabel}</span>
      </label>
      <div
        :if={@hint && !@show_message}
        id={"#{@id}-input-hint"}
        class="ar-input-hint ar-mentions-hint"
      >
        {@hint}
      </div>
      <div class="ar-mentions-control">
        <div class="ar-mentions-wrapper">
          <textarea
            id={"#{@id}-input"}
            class="ar-mentions-textarea"
            name={@name}
            rows={@rows}
            placeholder={@placeholder}
            required={@required}
            disabled={@disabled}
            readonly={@readonly}
            maxlength={@max_length}
            role="combobox"
            aria-autocomplete="list"
            aria-haspopup="listbox"
            aria-expanded="false"
            aria-controls={"#{@id}-listbox"}
            aria-invalid={@status == "error" && "true"}
            aria-describedby={@describedby}
            data-part="textarea"
            {@rest}
          >{@value}</textarea>
          <span :if={@loading} class="ar-mentions-spinner" aria-hidden="true"></span>
          <button
            :if={@allow_clear && !@disabled && !@readonly}
            type="button"
            class="ar-mentions-clear"
            aria-label={@clear_label}
            hidden={@value == ""}
            data-part="clear"
          >
            <.icon name="close_circle_fill" />
          </button>
          <span
            :if={@word_limit?}
            id={"#{@id}-limit"}
            class="ar-mentions-word-limit"
            data-part="word-limit"
          >
            <span data-part="current-count">{@character_count}</span>/{@max_length}
          </span>
        </div>
        <div
          class="ar-mentions-positioner"
          data-part="positioner"
          data-placement={@placement}
          data-position={@position}
          data-align={to_string(@align_textarea)}
          hidden
        >
          <ul
            id={"#{@id}-listbox"}
            class="ar-mentions-listbox"
            role="listbox"
            aria-label={@label || @placeholder}
            data-part="listbox"
            hidden
          >
            <li class="ar-mentions-empty" data-part="empty" hidden={@options != []}>
              {@empty_text}
            </li>
            <li
              :for={{option, index} <- Enum.with_index(@options)}
              id={"#{@id}-option-#{index}"}
              class="ar-mentions-option"
              role="option"
              aria-selected="false"
              aria-disabled={to_string(option.disabled)}
              data-part="option"
              data-value={option.value}
              data-label={option.label}
              data-disabled={option.disabled}
            >
              <.icon :if={option.icon} name={option.icon} />
              <span class="ar-mentions-option-text">
                <span class="ar-mentions-option-label">{option.label}</span>
                <span :if={option.description} class="ar-mentions-option-description">
                  {option.description}
                </span>
              </span>
            </li>
          </ul>
        </div>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-input-error"}
        class="ar-input-message ar-input-error-message ar-mentions-message"
        role="alert"
      >
        {@message}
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
