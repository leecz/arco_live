defmodule ArcoLive.Slider do
  @moduledoc """
  Renders a native range slider with Arco styling.

  Native input behavior preserves keyboard, pointer, and form interaction. The
  `ArcoLiveSlider` hook synchronizes fill, tooltip text, and `aria-valuetext`.
  """

  use Phoenix.Component

  alias Phoenix.HTML.FormField

  @slider_orientations ~w(horizontal vertical)

  def slider_orientations, do: @slider_orientations

  attr(:id, :string, required: true, doc: "Unique root ID used for accessibility and the hook.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive slider assigns."
  )

  attr(:name, :string, default: nil, doc: "Native range input name.")

  attr(:value, :any,
    default: nil,
    doc: "Current numeric value. Defaults to the form field value or 0."
  )

  attr(:min, :any, default: 0, doc: "Minimum numeric value.")
  attr(:max, :any, default: 100, doc: "Maximum numeric value.")
  attr(:step, :any, default: 1, doc: "Step between valid values.")
  attr(:disabled, :boolean, default: false, doc: "Disables the native range input and marks.")
  attr(:vertical, :boolean, default: false, doc: "Uses a vertical slider.")
  attr(:reverse, :boolean, default: false, doc: "Reverses the value axis.")
  attr(:show_ticks, :boolean, default: false, doc: "Shows step ticks along the track.")

  attr(:only_mark_value, :boolean,
    default: false,
    doc: "Restricts choices to values in `marks` using a native datalist."
  )

  attr(:marks, :any,
    default: %{},
    doc: "Map or keyword list of numeric values to mark labels."
  )

  attr(:tooltip_visible, :boolean,
    default: nil,
    doc: "Always shows the value tooltip when true; otherwise it appears on hover or focus."
  )

  attr(:suffix, :string,
    default: "",
    doc: "Suffix appended to tooltip and aria-valuetext, such as `%` or `px`."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the range input.")
  attr(:description, :string, default: nil, doc: "Helper text linked through aria-describedby.")
  attr(:rest, :global, doc: "Additional native range attributes and LiveView event bindings.")

  def slider(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, Map.get(assigns, :name) || field.name)
    |> assign(:value, Map.get(assigns, :value) || field.value)
    |> slider()
  end

  def slider(assigns) do
    assigns = assign_new(assigns, :name, fn -> nil end)
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)

    if assigns.min >= assigns.max do
      raise ArgumentError, "ArcoLive.Slider min must be less than max"
    end

    if assigns.step <= 0 do
      raise ArgumentError, "ArcoLive.Slider step must be greater than zero"
    end

    marks = normalize_marks(assigns.marks)

    assigns =
      assigns
      |> assign(:value, Map.get(assigns, :value) || 0)
      |> assign(:rest, rest)
      |> assign(:class, ["ar-slider", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:marks, marks)
      |> assign(:ticks, tick_values(assigns.min, assigns.max, assigns.step, marks))
      |> assign(:describedby, assigns.description && "#{assigns.id}-description")
      |> assign(:orientation, if(assigns.vertical, do: "vertical", else: "horizontal"))

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      dir={@direction}
      data-orientation={@orientation}
      data-reverse={@reverse}
      data-tooltip-visible={@tooltip_visible}
      data-suffix={@suffix}
      phx-hook="ArcoLiveSlider"
    >
      <label :if={@label} for={"#{@id}-input"} class="ar-slider-label">{@label}</label>
      <div :if={@description} id={"#{@id}-description"} class="ar-slider-description">
        {@description}
      </div>
      <div class="ar-slider-control">
        <div class="ar-slider-track" aria-hidden="true"></div>
        <input
          id={"#{@id}-input"}
          class="ar-slider-input"
          type="range"
          name={@name}
          value={@value}
          min={@min}
          max={@max}
          step={@step}
          disabled={@disabled}
          dir={input_direction(@vertical, @reverse)}
          list={@only_mark_value && "#{@id}-marks"}
          aria-describedby={@describedby}
          aria-valuetext={"#{@value}#{@suffix}"}
          data-slider-input
          {@rest}
        />
        <output class="ar-slider-tooltip" data-slider-tooltip>{@value}{@suffix}</output>
        <div :if={@show_ticks} class="ar-slider-ticks" aria-hidden="true">
          <span
            :for={tick <- @ticks}
            class="ar-slider-tick"
            style={position_style(tick.value, @min, @max)}
          ></span>
        </div>
        <div :if={@marks != []} class="ar-slider-marks">
          <button
            :for={mark <- @marks}
            type="button"
            class="ar-slider-mark"
            style={position_style(mark.value, @min, @max)}
            disabled={@disabled}
            data-slider-mark={mark.value}
          >
            {mark.label}
          </button>
        </div>
      </div>
      <datalist :if={@only_mark_value} id={"#{@id}-marks"}>
        <option :for={mark <- @marks} value={mark.value}></option>
      </datalist>
    </div>
    """
  end

  defp normalize_marks(marks) do
    marks
    |> Enum.map(fn {value, label} -> %{value: to_number(value), label: label} end)
    |> Enum.sort_by(& &1.value)
  end

  defp tick_values(min, max, step, marks) do
    values =
      if marks == [] do
        min
        |> Stream.iterate(&(&1 + step))
        |> Enum.take_while(&(&1 <= max))
      else
        Enum.map(marks, & &1.value)
      end

    Enum.map(values, &%{value: &1})
  end

  defp position_style(value, min, max) do
    percentage = (value - min) / (max - min) * 100
    "--ar-slider-position:#{percentage}%"
  end

  defp input_direction(true, reverse), do: if(reverse, do: "ltr", else: "rtl")
  defp input_direction(false, true), do: "rtl"
  defp input_direction(false, false), do: nil

  defp to_number(value) when is_number(value), do: value
  defp to_number(value) when is_binary(value), do: String.to_float(value)
end
