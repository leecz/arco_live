defmodule ArcoLive.Switch do
  @moduledoc """
  Renders a native switch control with Arco styling.

  The native checkbox preserves form submission and keyboard interaction. A
  conditional polyfill enhances browsers without the HTML switch attribute.
  """

  use Phoenix.Component

  alias Phoenix.HTML.FormField

  @switch_sizes ~w(small default)
  @switch_variants ~w(circle round line)

  def switch_sizes, do: @switch_sizes
  def switch_variants, do: @switch_variants

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive switch assigns."
  )

  attr(:id, :string, default: nil, doc: "Native switch input ID.")

  attr(:name, :string,
    default: nil,
    doc: "Native form control name. Optional for standalone switches."
  )

  attr(:value, :any, default: "true", doc: "Value submitted when enabled.")

  attr(:checked, :boolean,
    doc: "Current checked state. Defaults to the form field value or false."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables the native switch.")
  attr(:loading, :boolean, default: false, doc: "Shows a spinner and prevents activation.")
  attr(:label, :string, default: nil, doc: "Visible label associated with the switch.")
  attr(:description, :string, default: nil, doc: "Helper text linked through aria-describedby.")
  attr(:required, :boolean, default: false, doc: "Sets the native required constraint.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:size, :string,
    values: @switch_sizes,
    default: "default",
    doc: "Controls track, thumb, and text size."
  )

  attr(:variant, :string,
    values: @switch_variants,
    default: "circle",
    doc: "Renders a pill, rounded rectangle, or line-style switch."
  )

  attr(:checked_text, :string, default: nil, doc: "Text shown inside the track while enabled.")
  attr(:unchecked_text, :string, default: nil, doc: "Text shown inside the track while disabled.")

  attr(:rest, :global,
    include: ~w(switch),
    doc: "Additional native switch attributes and LiveView bindings."
  )

  slot(:checked_icon, doc: "Icon shown on the thumb while enabled.")
  slot(:unchecked_icon, doc: "Icon shown on the thumb while disabled.")

  def switch(%{field: %FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, Map.get(assigns, :id) || field.id)
    |> assign(:name, Map.get(assigns, :name) || field.name)
    |> assign_new(:checked, fn -> Phoenix.HTML.Form.normalize_value("checkbox", field.value) end)
    |> switch()
  end

  def switch(assigns) do
    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign_new(:checked, fn -> false end)

    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {direction, rest} = Map.pop(rest, :dir)
    id = assigns.id || "ar-switch-#{assigns.name || System.unique_integer([:positive])}"

    assigns =
      assigns
      |> assign(:id, id)
      |> assign(:rest, rest)
      |> assign(:class, ["ar-switch", class])
      |> assign(:style, custom_style)
      |> assign(:direction, direction)
      |> assign(:describedby, assigns.description && "#{id}-description")

    ~H"""
    <label
      id={"#{@id}-root"}
      class={@class}
      style={@style}
      dir={@direction}
      for={@id}
      data-size={@size}
      data-variant={@variant}
      data-disabled={@disabled}
      data-loading={@loading}
      phx-hook="ArcoLiveSwitch"
    >
      <input :if={@name} type="hidden" name={@name} value="false" />
      <input
        id={@id}
        class="ar-switch-input"
        type="checkbox"
        switch
        role="switch"
        name={@name}
        value={@value}
        checked={@checked}
        disabled={@disabled || @loading}
        required={@required}
        aria-describedby={@describedby}
        {@rest}
      />
      <span class="ar-switch-dot" aria-hidden="true">
        <span :if={@loading} class="ar-switch-spinner"></span>
        <span :if={!@loading} class="ar-switch-icon ar-switch-icon-checked">
          {render_slot(@checked_icon)}
        </span>
        <span :if={!@loading} class="ar-switch-icon ar-switch-icon-unchecked">
          {render_slot(@unchecked_icon)}
        </span>
      </span>
      <span :if={@checked_text} class="ar-switch-text ar-switch-text-checked">{@checked_text}</span>
      <span :if={@unchecked_text} class="ar-switch-text ar-switch-text-unchecked">
        {@unchecked_text}
      </span>
      <span :if={@label} class="ar-switch-label">
        {@label}
        <span :if={@required && @show_required} class="ar-switch-required" aria-hidden="true">*</span>
      </span>
      <span :if={@description} id={"#{@id}-description"} class="ar-switch-description">
        {@description}
      </span>
    </label>
    """
  end
end
