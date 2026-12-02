defmodule ArcoLive.ColorPicker do
  @moduledoc """
  Renders an Arco styled color picker with a native popover panel.

  Native range inputs provide keyboard-accessible saturation, value, hue, and alpha
  controls. The hook adds pointer selection, color conversion, presets, formatting,
  form synchronization, and optional LiveView events.
  """

  use Phoenix.Component

  import ArcoLive.Button, only: [button: 1]

  alias Phoenix.HTML.FormField

  @color_picker_formats ~w(hex rgb hsb)

  def color_picker_formats, do: @color_picker_formats
  def color_picker_sizes, do: ArcoLive.Input.input_sizes()

  attr(:id, :string,
    required: true,
    doc: "Unique picker ID used for the trigger, panel, and inputs."
  )

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive name and value."
  )

  attr(:name, :string,
    default: nil,
    doc: "Hidden form input name used to submit the formatted color."
  )

  attr(:value, :string,
    default: nil,
    doc: "Current HEX, RGB(A), HSB(A), or HSV(A) value. Defaults to `#165DFF`."
  )

  attr(:format, :string,
    values: @color_picker_formats,
    default: "hex",
    doc: "Initial and displayed color format."
  )

  attr(:size, :string,
    values: ArcoLive.Input.input_sizes(),
    default: "default",
    doc: "Controls trigger and swatch dimensions."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the picker trigger.")
  attr(:show_text, :boolean, default: true, doc: "Shows the formatted value in the trigger.")
  attr(:show_alpha, :boolean, default: false, doc: "Shows the alpha channel control.")
  attr(:disabled, :boolean, default: false, doc: "Disables the trigger and all panel controls.")
  attr(:default_open, :boolean, default: false, doc: "Opens the panel on initial mount.")

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled panel visibility. Nil uses `default_open` and local interaction."
  )

  attr(:placeholder, :string, default: "请选择颜色", doc: "Fallback accessible trigger label.")
  attr(:preset_label, :string, default: "预设颜色", doc: "Label displayed above preset colors.")

  attr(:presets, :list,
    default: [],
    doc: "Preset HEX, RGB, or HSB color strings shown as selectable swatches."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event with the formatted `value`, `format`, and picker `id`."
  )

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after panel visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the color picker container.")

  slot(:trigger, doc: "Custom non-interactive content appended inside the trigger button.")
  slot(:footer, doc: "Custom content displayed at the bottom of the picker panel.")

  def color_picker(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, assigns.value || field.value || "#165DFF")
    |> color_picker()
  end

  def color_picker(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    assigns =
      assigns
      |> assign(:value, assigns.value || "#165DFF")
      |> assign(:rest, rest)
      |> assign(:class, ["ar-color-picker", class])
      |> assign(
        :style,
        ["--ar-color-value: #{assigns.value}", custom_style]
        |> Enum.reject(&is_nil/1)
        |> Enum.join(";")
      )
      |> assign(:open, open)
      |> assign(:formats, @color_picker_formats)
      |> assign(:label_id, assigns.label && "#{assigns.id}-label")

    ~H"""
    <div
      id={@id}
      class={@class}
      style={@style}
      data-size={@size}
      data-value={@value}
      data-format={@format}
      data-show-alpha={to_string(@show_alpha)}
      data-open={to_string(@open)}
      data-disabled={to_string(@disabled)}
      data-on-change={@on_change}
      data-on-open-change={@on_open_change}
      data-state={(@open && "open") || "closed"}
      phx-hook="ArcoLiveColorPicker"
      {@rest}
    >
      <span :if={@label} id={@label_id} class="ar-color-picker-label">{@label}</span>
      <.button
        id={"#{@id}-trigger"}
        variant="secondary"
        size={@size}
        disabled={@disabled}
        class="ar-color-picker-trigger"
        aria-label={if @label, do: nil, else: @placeholder}
        aria-labelledby={@label_id}
        aria-expanded={to_string(@open)}
        aria-controls={"#{@id}-panel"}
        data-part="trigger"
        popovertarget={"#{@id}-panel"}
      >
        <:icon>
          <span class="ar-color-picker-trigger-preview" data-part="trigger-preview"></span>
        </:icon>
        <span :if={@show_text} class="ar-color-picker-value-text" data-part="value-text">{@value}</span>
        {render_slot(@trigger)}
      </.button>
      <input :if={@name} type="hidden" name={@name} value={@value} data-part="value-input" />
      <div
        id={"#{@id}-panel"}
        class="ar-color-picker-panel"
        popover="auto"
        role="group"
        aria-label="颜色选择面板"
        data-part="panel"
      >
        <div class="ar-color-picker-palette" data-part="palette">
          <span class="ar-color-picker-palette-thumb" data-part="palette-thumb"></span>
          <label class="ar-color-picker-axis" for={"#{@id}-saturation"}>饱和度</label>
          <input
            id={"#{@id}-saturation"}
            class="ar-color-picker-axis"
            type="range"
            min="0"
            max="100"
            step="1"
            value="100"
            disabled={@disabled}
            data-part="saturation"
          />
          <label class="ar-color-picker-axis" for={"#{@id}-value"}>明度</label>
          <input
            id={"#{@id}-value"}
            class="ar-color-picker-axis"
            type="range"
            min="0"
            max="100"
            step="1"
            value="100"
            disabled={@disabled}
            data-part="value"
          />
        </div>
        <div class="ar-color-picker-controls">
          <div class="ar-color-picker-channel-row">
            <div class="ar-color-picker-channels">
              <div class="ar-color-picker-channel ar-color-picker-hue">
                <label for={"#{@id}-hue"}>色相</label>
                <input
                  id={"#{@id}-hue"}
                  type="range"
                  min="0"
                  max="360"
                  step="1"
                  value="0"
                  disabled={@disabled}
                  data-part="hue"
                />
              </div>
              <div :if={@show_alpha} class="ar-color-picker-channel ar-color-picker-alpha">
                <label for={"#{@id}-alpha"}>透明度</label>
                <input
                  id={"#{@id}-alpha"}
                  type="range"
                  min="0"
                  max="1"
                  step="0.01"
                  value="1"
                  disabled={@disabled}
                  data-part="alpha"
                />
              </div>
            </div>
            <span class="ar-color-picker-current-preview" data-part="current-preview"></span>
          </div>
          <div class="ar-color-picker-input-row">
            <select
              class="ar-color-picker-format"
              aria-label="颜色格式"
              disabled={@disabled}
              data-part="format"
            >
              <option :for={format <- @formats} value={format} selected={@format == format}>
                {format |> String.upcase()}
              </option>
            </select>
            <input
              type="text"
              class="ar-color-picker-text"
              value={@value}
              aria-label="颜色值"
              autocomplete="off"
              autocapitalize="off"
              spellcheck="false"
              disabled={@disabled}
              data-part="text-input"
            />
          </div>
        </div>
        <div :if={@presets != []} class="ar-color-picker-presets">
          <div class="ar-color-picker-presets-label">{@preset_label}</div>
          <div class="ar-color-picker-preset-list">
            <.button
              :for={color <- @presets}
              type="button"
              variant="secondary"
              size="small"
              icon_only={true}
              class="ar-color-picker-preset"
              disabled={@disabled}
              aria-label={"选择颜色 #{color}"}
              data-part="preset"
              data-color={color}
            >
              <:icon>
                <span class="ar-color-picker-preset-swatch" style={"--ar-color-preset: #{color}"}></span>
              </:icon>
            </.button>
          </div>
        </div>
        <div :if={@footer != []} class="ar-color-picker-footer">{render_slot(@footer)}</div>
      </div>
    </div>
    """
  end
end
