defmodule ArcoLive.InputNumber do
  @moduledoc """
  Renders an Arco styled numeric input using `ArcoLive.Input` and `ArcoLive.Button`.

  Native number constraints remain available to forms. The hook adds increment,
  decrement, ArrowUp/ArrowDown, precision, range correction, and LiveView events.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]
  import ArcoLive.Icon, only: [icon: 1]
  import ArcoLive.Input, only: [input: 1]

  alias Phoenix.HTML.FormField

  @input_number_modes ~w(embed button)

  def input_number_modes, do: @input_number_modes
  def input_number_sizes, do: ArcoLive.Input.input_sizes()
  def input_number_statuses, do: ArcoLive.Input.input_statuses()

  attr(:field, FormField, default: nil, doc: "A Phoenix form field used to derive input assigns.")
  attr(:id, :string, default: nil, doc: "Native input ID. Defaults to the field or name.")

  attr(:name, :string,
    default: nil,
    doc: "Native form control name. Required unless `field` is set."
  )

  attr(:value, :any, default: nil, doc: "Current numeric value. Nil renders an empty input.")
  attr(:min, :any, default: nil, doc: "Minimum allowed value.")
  attr(:max, :any, default: nil, doc: "Maximum allowed value.")
  attr(:step, :any, default: 1, doc: "Increment and decrement amount.")

  attr(:precision, :integer,
    default: nil,
    doc: "Decimal places. Never lower than the number of decimal places in `step`."
  )

  attr(:mode, :string,
    values: @input_number_modes,
    default: "embed",
    doc: "Shows embedded up/down controls or minus/plus buttons on both sides."
  )

  attr(:size, :string,
    values: ArcoLive.Input.input_sizes(),
    default: "default",
    doc: "Controls input and step-button dimensions."
  )

  attr(:status, :string,
    values: ["default" | ArcoLive.Input.input_statuses()],
    default: "default",
    doc: "Applies warning or error styling."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the native input.")
  attr(:sublabel, :string, default: nil, doc: "Secondary text displayed after the label.")
  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the input.")
  attr(:error, :string, default: nil, doc: "Error message displayed instead of the hint.")
  attr(:errors, :list, default: [], doc: "Error messages, typically derived from a form field.")
  attr(:show_error_message, :boolean, default: true, doc: "Shows the first error message.")
  attr(:placeholder, :string, default: nil, doc: "Short example shown while empty.")
  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")
  attr(:show_required, :boolean, default: true, doc: "Shows the visual required indicator.")
  attr(:disabled, :boolean, default: false, doc: "Disables the input and all step controls.")

  attr(:readonly, :boolean,
    default: false,
    doc: "Prevents editing and stepping without disabling."
  )

  attr(:loading, :boolean, default: false, doc: "Shows the Input loading indicator.")
  attr(:hide_controls, :boolean, default: false, doc: "Hides all step controls.")
  attr(:height, :any, default: nil, doc: "Custom input height in pixels or as a CSS size.")
  attr(:autocomplete, :string, default: "off", doc: "Native autocomplete behavior.")

  attr(:strict_mode, :boolean,
    default: false,
    doc: "Sends formatted strings instead of numbers in LiveView event payloads."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event with `value`, `id`, `name`, and `reason` after committed changes."
  )

  attr(:on_input, :string,
    default: nil,
    doc: "LiveView event with `value`, `id`, `name`, and `reason` during editing or stepping."
  )

  attr(:increase_label, :string, default: "增加数值", doc: "Accessible increment button label.")
  attr(:decrease_label, :string, default: "减少数值", doc: "Accessible decrement button label.")
  attr(:rest, :global, doc: "Additional HTML attributes for the InputNumber container.")

  slot(:prefix, doc: "Icon or text rendered inside the input before its value.")
  slot(:suffix, doc: "Icon or text rendered inside the input after its value.")

  def input_number(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, if(is_nil(assigns.value), do: field.value, else: assigns.value))
    |> assign(:errors, Enum.map(field.errors, fn {message, _opts} -> message end))
    |> input_number()
  end

  def input_number(assigns) do
    if is_nil(assigns.name) do
      raise ArgumentError, "ArcoLive.InputNumber requires a name or a Phoenix form field"
    end

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    id = assigns.id || "ar-input-number-#{assigns.name}"
    precision = effective_precision(assigns.precision, assigns.step)
    value = format_value(assigns.value, precision, assigns.min, assigns.max, assigns.step)
    controls = !assigns.hide_controls

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-input-number", class])
      |> assign(:style, custom_style)
      |> assign(:input_id, id)
      |> assign(:root_id, "#{id}-number-root")
      |> assign(:formatted_value, value)
      |> assign(:effective_precision, precision)
      |> assign(:controls, controls)

    ~H"""
    <div
      id={@root_id}
      class={@class}
      style={@style}
      data-mode={@mode}
      data-value={@formatted_value}
      data-display-value={@formatted_value}
      data-min={@min}
      data-max={@max}
      data-step={@step}
      data-precision={@effective_precision}
      data-strict-mode={to_string(@strict_mode)}
      data-disabled={to_string(@disabled)}
      data-readonly={to_string(@readonly)}
      data-on-change={@on_change}
      data-on-input={@on_input}
      phx-hook="ArcoLiveInputNumber"
      {@rest}
    >
      <.input
        id={@input_id}
        name={@name}
        type="number"
        value={@formatted_value}
        label={@label}
        sublabel={@sublabel}
        hint={@hint}
        error={@error}
        errors={@errors}
        show_error_message={@show_error_message}
        placeholder={@placeholder}
        required={@required}
        show_required={@show_required}
        disabled={@disabled}
        readonly={@readonly}
        loading={@loading}
        size={@size}
        status={@status}
        height={@height}
        class="ar-input-number-input"
        min={@min}
        max={@max}
        step={@step}
        inputmode="decimal"
        autocomplete={@autocomplete}
      >
        <:prefix :if={@prefix != []}>{render_slot(@prefix)}</:prefix>
        <:suffix>
          <span
            :if={@controls && @mode == "embed" && !@readonly}
            class="ar-input-number-step-layer"
          >
            {step_button(
              "increase",
              "up",
              @disabled || at_limit?(@formatted_value, @max),
              @increase_label
            )}
            {step_button(
              "decrease",
              "down",
              @disabled || at_limit?(@formatted_value, @min),
              @decrease_label
            )}
          </span>
          <span :if={@suffix != []} class="ar-input-number-suffix">{render_slot(@suffix)}</span>
        </:suffix>
        <:addon_before :if={@controls && @mode == "button"}>
          <span class="ar-input-number-side">
            {step_button(
              "decrease",
              "minus",
              @disabled || @readonly || at_limit?(@formatted_value, @min),
              @decrease_label
            )}
          </span>
        </:addon_before>
        <:addon_after :if={@controls && @mode == "button"}>
          <span class="ar-input-number-side">
            {step_button(
              "increase",
              "plus",
              @disabled || @readonly || at_limit?(@formatted_value, @max),
              @increase_label
            )}
          </span>
        </:addon_after>
      </.input>
    </div>
    """
  end

  defp step_button(direction, icon_name, disabled, label) do
    assigns = %{
      direction: direction,
      icon_name: icon_name,
      disabled: disabled,
      label: label
    }

    ~H"""
    <.button
      type="button"
      variant="secondary"
      size="mini"
      icon_only={true}
      class={["ar-input-number-step", "ar-input-number-step-#{@direction}"]}
      disabled={@disabled}
      aria-label={@label}
      data-part={@direction}
      tabindex="-1"
    >
      <:icon><.icon name={@icon_name} /></:icon>
    </.button>
    """
  end

  @doc false
  def format_value(value, precision \\ nil, min \\ nil, max \\ nil, step \\ 1) do
    case numeric_value(value) do
      nil ->
        ""

      original_number ->
        number =
          original_number |> max_number(numeric_value(min)) |> min_number(numeric_value(max))

        precision = effective_precision(precision, step)

        cond do
          is_integer(precision) -> :erlang.float_to_binary(number, decimals: precision)
          number != original_number -> number_to_string(number)
          true -> to_string(value)
        end
    end
  end

  defp effective_precision(nil, _step), do: nil

  defp effective_precision(precision, step) when is_integer(precision) and precision >= 0 do
    max(precision, decimal_places(step))
  end

  defp effective_precision(_precision, step), do: decimal_places(step)

  defp decimal_places(value) do
    case value |> to_string() |> String.split(".", parts: 2) do
      [_integer] -> 0
      [_integer, decimal] -> String.length(decimal)
    end
  end

  defp numeric_value(value) when is_integer(value), do: value * 1.0
  defp numeric_value(value) when is_float(value), do: value

  defp numeric_value(value) when is_binary(value) do
    case Float.parse(value) do
      {number, ""} -> number
      _ -> nil
    end
  end

  defp numeric_value(_value), do: nil

  defp number_to_string(number) do
    if number == trunc(number), do: Integer.to_string(trunc(number)), else: to_string(number)
  end

  defp max_number(number, nil), do: number
  defp max_number(number, min), do: max(number, min)
  defp min_number(number, nil), do: number
  defp min_number(number, max), do: min(number, max)

  defp at_limit?(value, limit) do
    case {numeric_value(value), numeric_value(limit)} do
      {number, limit} when is_float(number) and is_float(limit) -> number == limit
      _ -> false
    end
  end
end
