defmodule ArcoLive.Input do
  @moduledoc """
  Renders an Arco styled single-line input with Phoenix form integration.

  A visible `label` is associated with the native input. Hint and error text are
  connected through `aria-describedby`. Clearing, password visibility, and word
  counts are enhanced by the `ArcoLiveInput` hook.
  """

  use Phoenix.Component

  import ArcoLive.Icon, only: [icon: 1]

  alias Phoenix.HTML.FormField

  @input_sizes ~w(mini small default large)
  @input_statuses ~w(error warning)
  @input_types ~w(text email password search tel url number)

  def input_sizes, do: @input_sizes
  def input_statuses, do: @input_statuses
  def input_types, do: @input_types

  attr(:field, FormField, default: nil, doc: "A Phoenix form field used to derive input assigns.")
  attr(:id, :string, doc: "Native input ID. Defaults to the field ID or a name-based ID.")
  attr(:name, :string, doc: "Native form control name. Required unless `field` is provided.")
  attr(:value, :any, doc: "Current input value. Defaults to an empty string.")

  attr(:standalone, :boolean,
    default: false,
    doc: "Allows a nameless input for interactive controls that do not submit a form value."
  )

  attr(:type, :string,
    default: "text",
    doc: "Native HTML input type, such as text, email, password, search, tel, url, or number."
  )

  attr(:size, :string,
    values: @input_sizes,
    default: "default",
    doc: "Controls input height, horizontal padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @input_statuses],
    default: "default",
    doc: "Applies error or warning styling. Error messages also select error status."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the input.")
  attr(:sublabel, :string, default: nil, doc: "Secondary text displayed after the label.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the input.")
  attr(:error, :string, doc: "Error message displayed instead of the hint.")
  attr(:errors, :list, doc: "Error messages, typically derived from a Phoenix form field.")

  attr(:show_error_message, :boolean,
    default: true,
    doc: "Shows the first error message below the input."
  )

  attr(:placeholder, :string, default: nil, doc: "Short example or hint shown while empty.")
  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a visual required indicator next to the label."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the native input and helper controls.")

  attr(:readonly, :boolean,
    default: false,
    doc: "Makes the value read-only without disabling it."
  )

  attr(:loading, :boolean, default: false, doc: "Displays a loading spinner inside the input.")

  attr(:allow_clear, :boolean,
    default: false,
    doc: "Shows a clear button for non-empty, editable values."
  )

  attr(:clear_event, :string,
    default: nil,
    doc: "Optional LiveView event emitted with an empty value when cleared."
  )

  attr(:clear_label, :string,
    default: "清除输入",
    doc: "Accessible label for the clear button."
  )

  attr(:max_length, :integer,
    default: nil,
    doc: "Sets the native maxlength constraint and enables the word-count denominator."
  )

  attr(:show_word_limit, :boolean,
    default: false,
    doc: "Shows the current character count next to `max_length`."
  )

  attr(:visibility_toggle, :boolean,
    default: true,
    doc: "Shows an accessible visibility toggle for password inputs."
  )

  attr(:visibility, :boolean,
    default: false,
    doc: "Initial or explicitly updated visibility of a password value."
  )

  attr(:show_password_label, :string,
    default: "显示密码",
    doc: "Accessible label used when the password is hidden."
  )

  attr(:hide_password_label, :string,
    default: "隐藏密码",
    doc: "Accessible label used when the password is visible."
  )

  attr(:height, :any,
    default: nil,
    doc: "Custom input height in pixels or as a CSS size."
  )

  attr(:rest, :global,
    include:
      ~w(autocomplete autocorrect autocapitalize spellcheck inputmode enterkeyhint min max step),
    doc: "Additional native input attributes and LiveView event bindings."
  )

  slot(:prefix, doc: "Icon or text rendered inside the input before its value.")
  slot(:suffix, doc: "Icon or text rendered inside the input after its value.")
  slot(:addon_before, doc: "Attached content rendered before the input control.")
  slot(:addon_after, doc: "Attached content rendered after the input control.")

  def input(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> assign_new(:errors, fn -> Enum.map(field.errors, fn {message, _opts} -> message end) end)
    |> input()
  end

  def input(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:value, fn -> "" end)
      |> assign_new(:error, fn -> nil end)
      |> assign_new(:errors, fn -> [] end)

    if is_nil(assigns.name) && !assigns.standalone do
      raise ArgumentError, "ArcoLive.Input requires a name or a Phoenix form field"
    end

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    id = Map.get(assigns, :id) || "ar-input-#{assigns.name}"
    value = to_string(assigns.value || "")
    message = assigns.error || List.first(assigns.errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    password? = assigns.type == "password"
    password_toggle? = password? && assigns.visibility_toggle && !assigns.disabled
    word_limit? = assigns.show_word_limit && not is_nil(assigns.max_length)
    hook? = assigns.allow_clear || password_toggle? || word_limit?

    describedby =
      [
        assigns.hint && !show_message && "#{id}-hint",
        show_message && "#{id}-error",
        word_limit? && "#{id}-limit"
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:root_id, "#{id}-root")
      |> assign(:direction, direction)
      |> assign(:rest, rest)
      |> assign(:class, ["ar-input-field", class])
      |> assign(:style, [height_style(assigns.height), custom_style || ""])
      |> assign(:value, value)
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:password_toggle?, password_toggle?)
      |> assign(:input_type, if(password? && assigns.visibility, do: "text", else: assigns.type))
      |> assign(:word_limit?, word_limit?)
      |> assign(:character_count, value |> String.codepoints() |> length())
      |> assign(:clear_hidden, value == "")
      |> assign(:hook?, hook?)

    ~H"""
    <div
      id={@root_id}
      class={@class}
      style={@style}
      dir={@direction}
      data-size={@size}
      data-status={@status}
      data-disabled={@disabled}
      data-readonly={@readonly}
      data-password-visible={@password_toggle? && to_string(@visibility)}
      data-visibility={@password_toggle? && to_string(@visibility)}
      data-clear-local={@allow_clear && is_nil(@clear_event)}
      data-show-label={@show_password_label}
      data-hide-label={@hide_password_label}
      phx-hook={@hook? && "ArcoLiveInput"}
    >
      <label :if={@label} for={@id} class="ar-input-label">
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-input-required" aria-hidden="true">*</span>
        <span :if={@sublabel} class="ar-input-sublabel">{@sublabel}</span>
      </label>
      <div :if={@hint && !@show_message} id={"#{@id}-hint"} class="ar-input-hint ar-input-hint-above">
        {@hint}
      </div>
      <div class="ar-input-group">
        <span :if={@addon_before != []} class="ar-input-addon ar-input-addon-before">
          {render_slot(@addon_before)}
        </span>
        <div class="ar-input-wrapper">
          <span :if={@prefix != []} class="ar-input-prefix">{render_slot(@prefix)}</span>
          <input
            id={@id}
            class="ar-input"
            type={@input_type}
            name={@name}
            value={@value}
            placeholder={@placeholder}
            required={@required}
            disabled={@disabled}
            readonly={@readonly}
            maxlength={@max_length}
            aria-invalid={@status == "error" && "true"}
            aria-describedby={@describedby}
            data-input-control
            {@rest}
          />
          <span :if={@loading} class="ar-input-spinner" aria-hidden="true"></span>
          <button
            :if={@allow_clear && !@disabled && !@readonly}
            type="button"
            class="ar-input-action ar-input-clear"
            aria-label={@clear_label}
            hidden={@clear_hidden}
            data-input-clear
            phx-click={@clear_event}
            phx-value-value=""
          >
            <.icon name="close_circle_fill" />
          </button>
          <button
            :if={@password_toggle?}
            type="button"
            class="ar-input-action ar-input-password-toggle"
            aria-label={if @visibility, do: @hide_password_label, else: @show_password_label}
            aria-pressed={to_string(@visibility)}
            data-input-password-toggle
          >
            <span class="ar-input-password-show"><.icon name="eye" /></span>
            <span class="ar-input-password-hide"><.icon name="eye_invisible" /></span>
          </button>
          <span :if={@suffix != []} class="ar-input-suffix">{render_slot(@suffix)}</span>
          <span
            :if={@word_limit?}
            id={"#{@id}-limit"}
            class="ar-input-word-limit"
            data-input-word-limit
          >
            <span data-input-current-count>{@character_count}</span>/{@max_length}
          </span>
        </div>
        <span :if={@addon_after != []} class="ar-input-addon ar-input-addon-after">
          {render_slot(@addon_after)}
        </span>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-error"}
        class="ar-input-message ar-input-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  defp height_style(nil), do: ""
  defp height_style(height) when is_number(height), do: "--ar-input-height:#{height}px;"
  defp height_style(height) when is_binary(height), do: "--ar-input-height:#{height};"
end
