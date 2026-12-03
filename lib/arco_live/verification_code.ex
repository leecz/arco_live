defmodule ArcoLive.VerificationCode do
  @moduledoc """
  Renders an Arco styled segmented verification code control.

  A single native text input owns the value, form submission, clipboard, and
  one-time-code autofill. Decorative cells render the segmented appearance while
  the `ArcoLiveVerificationCode` hook synchronizes their value and focus state.
  """

  use Phoenix.Component

  alias ArcoLive.Input
  alias Phoenix.HTML.FormField

  @verification_code_formats ~w(numeric alphanumeric text)
  @verification_code_sizes Input.input_sizes()
  @verification_code_statuses Input.input_statuses()

  def verification_code_formats, do: @verification_code_formats
  def verification_code_sizes, do: @verification_code_sizes
  def verification_code_statuses, do: @verification_code_statuses

  attr(:id, :string, required: true, doc: "Unique root ID used for labels and the hook.")
  attr(:field, FormField, default: nil, doc: "A Phoenix form field used to derive input assigns.")
  attr(:name, :string, default: nil, doc: "Native input name. Omit for a standalone control.")

  attr(:value, :any,
    default: nil,
    doc: "Current code value. Invalid characters and characters beyond length are removed."
  )

  attr(:length, :integer, default: 6, doc: "Number of characters and visual cells.")

  attr(:format, :string,
    values: @verification_code_formats,
    default: "numeric",
    doc: "Accepts digits, ASCII letters and digits, or non-whitespace text."
  )

  attr(:masked, :boolean, default: false, doc: "Displays filled cells as bullets.")
  attr(:disabled, :boolean, default: false, doc: "Disables the native input.")
  attr(:readonly, :boolean, default: false, doc: "Prevents editing without disabling focus.")
  attr(:required, :boolean, default: false, doc: "Requires a complete code on form submission.")
  attr(:label, :string, default: nil, doc: "Visible label associated with the native input.")
  attr(:sublabel, :string, default: nil, doc: "Secondary text displayed after the label.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the input.")
  attr(:error, :string, default: nil, doc: "Error message displayed instead of the hint.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:input_label, :string,
    default: "验证码",
    doc: "Accessible input name used when no visible label is provided."
  )

  attr(:size, :string,
    values: @verification_code_sizes,
    default: "default",
    doc: "Controls cell dimensions and text size."
  )

  attr(:status, :string,
    values: ["default" | @verification_code_statuses],
    default: "default",
    doc: "Applies error or warning styling. Error messages also select error status."
  )

  attr(:separator, :string,
    default: nil,
    doc: "Text rendered between code groups when separator_every is set."
  )

  attr(:separator_every, :integer,
    default: nil,
    doc: "Positive group size after which separator is rendered, except after the last cell."
  )

  attr(:autocomplete, :string,
    default: "one-time-code",
    doc: "Native autocomplete behavior for one-time-code autofill."
  )

  attr(:input_mode, :string,
    default: nil,
    doc: "Optional native inputmode override. Numeric format defaults to numeric."
  )

  attr(:pattern, :string,
    default: nil,
    doc: "Optional native pattern constraint. Format provides a default pattern."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event emitted with value and reason after user edits or paste."
  )

  attr(:on_finish, :string,
    default: nil,
    doc: "LiveView event emitted with value whenever an edit completes the code."
  )

  attr(:rest, :global,
    include: ~w(autocorrect autocapitalize spellcheck enterkeyhint),
    doc: "Additional native input attributes and LiveView event bindings."
  )

  def verification_code(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value || "")
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> verification_code()
  end

  def verification_code(assigns) do
    if assigns.length < 1 do
      raise ArgumentError, "ArcoLive.VerificationCode length must be a positive integer"
    end

    if not is_nil(assigns.separator_every) and assigns.separator_every < 1 do
      raise ArgumentError, "ArcoLive.VerificationCode separator_every must be a positive integer"
    end

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    value = normalize_value(assigns.value, assigns.length, assigns.format)
    errors = assigns.errors || []
    message = assigns.error || List.first(errors)
    show_message = not is_nil(message) && assigns.show_error_message
    status = if message, do: "error", else: assigns.status
    input_id = "#{assigns.id}-input"
    characters = String.graphemes(value)

    cells =
      for index <- 0..(assigns.length - 1) do
        character = Enum.at(characters, index, "")

        %{
          index: index,
          character: if(assigns.masked && character != "", do: "•", else: character),
          separator:
            assigns.separator && assigns.separator_every &&
              rem(index + 1, assigns.separator_every) == 0 && index < assigns.length - 1
        }
      end

    describedby =
      [
        assigns.hint && !show_message && "#{input_id}-hint",
        show_message && "#{input_id}-error"
      ]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    rest =
      rest
      |> Map.put_new(:autocorrect, "off")
      |> Map.put_new(:autocapitalize, "none")
      |> Map.put_new(:spellcheck, "false")
      |> Map.put_new(:enterkeyhint, "done")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-verification-code", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:value, value)
      |> assign(:cells, cells)
      |> assign(:message, message)
      |> assign(:show_message, show_message)
      |> assign(:status, status)
      |> assign(:describedby, if(describedby == "", do: nil, else: describedby))
      |> assign(:inputmode, assigns.input_mode || default_input_mode(assigns.format))
      |> assign(:native_pattern, assigns.pattern || default_pattern(assigns.format))

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      dir={@direction}
      data-size={@size}
      data-status={@status}
      data-value={@value}
      data-length={@length}
      data-format={@format}
      data-masked={to_string(@masked)}
      data-disabled={to_string(@disabled)}
      data-readonly={to_string(@readonly)}
      data-on-change={@on_change}
      data-on-finish={@on_finish}
      phx-hook="ArcoLiveVerificationCode"
    >
      <label :if={@label} for={"#{@id}-input"} class="ar-input-label">
        <span>{@label}</span>
        <span :if={@required && @show_required} class="ar-input-required" aria-hidden="true">*</span>
        <span :if={@sublabel} class="ar-input-sublabel">{@sublabel}</span>
      </label>
      <div :if={@hint && !@show_message} id={"#{@id}-input-hint"} class="ar-input-hint">
        {@hint}
      </div>
      <div class="ar-verification-code-control">
        <input
          id={"#{@id}-input"}
          class="ar-verification-code-native"
          type="text"
          name={@name}
          value={@value}
          maxlength={@length}
          minlength={@required && @length}
          required={@required}
          disabled={@disabled}
          readonly={@readonly}
          inputmode={@inputmode}
          autocomplete={@autocomplete}
          pattern={@native_pattern}
          aria-label={if is_nil(@label), do: @input_label}
          aria-invalid={@status == "error" && "true"}
          aria-describedby={@describedby}
          data-part="input"
          {@rest}
        />
        <div class="ar-verification-code-cells" aria-hidden="true">
          <span :for={cell <- @cells} class="ar-verification-code-group">
            <span
              id={"#{@id}-cell-#{cell.index}"}
              class="ar-verification-code-cell"
              data-part="cell"
              data-index={cell.index}
              data-filled={to_string(cell.character != "")}
            >{cell.character}</span>
            <span :if={cell.separator} class="ar-verification-code-separator" data-part="separator">
              {@separator}
            </span>
          </span>
        </div>
      </div>
      <div
        :if={@show_message}
        id={"#{@id}-input-error"}
        class="ar-input-message ar-input-error-message"
        role="alert"
      >
        {@message}
      </div>
    </div>
    """
  end

  @doc false
  def normalize_value(value, length, format) do
    value = to_string(value || "")

    value =
      case format do
        "numeric" -> String.replace(value, ~r/[^0-9]/, "")
        "alphanumeric" -> String.replace(value, ~r/[^A-Za-z0-9]/, "")
        "text" -> String.replace(value, ~r/\s/u, "")
      end

    value |> String.graphemes() |> Enum.take(length) |> Enum.join()
  end

  defp default_input_mode("numeric"), do: "numeric"
  defp default_input_mode(_format), do: "text"

  defp default_pattern("numeric"), do: "[0-9]*"
  defp default_pattern("alphanumeric"), do: "[A-Za-z0-9]*"
  defp default_pattern("text"), do: "\\S*"
end
