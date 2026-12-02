defmodule ArcoLive.Statistic do
  @moduledoc """
  Renders an Arco styled statistic with numeric formatting and optional count-up.

  The final formatted value is rendered on the server. The hook progressively
  enhances numeric values with animation and respects reduced-motion preferences.
  """

  use Phoenix.Component

  attr(:id, :string, required: true, doc: "Unique statistic ID used by the animation hook.")
  attr(:title, :string, default: nil, doc: "Title displayed above the value.")
  attr(:value, :any, default: 0, doc: "Numeric or plain-text value to display.")

  attr(:precision, :integer,
    default: nil,
    doc: "Number of decimal places. Nil preserves the supplied value's precision."
  )

  attr(:group_separator, :boolean,
    default: false,
    doc: "Separates thousands in the integer part with commas."
  )

  attr(:prefix, :string, default: nil, doc: "Plain text displayed before the value.")
  attr(:suffix, :string, default: nil, doc: "Plain text displayed after the value.")
  attr(:extra, :string, default: nil, doc: "Supplemental text displayed below the value.")
  attr(:loading, :boolean, default: false, doc: "Replaces the value with a loading placeholder.")
  attr(:count_up, :boolean, default: false, doc: "Animates numeric values when they change.")
  attr(:count_from, :any, default: 0, doc: "Initial number for the first count-up animation.")

  attr(:count_duration, :integer,
    default: 2000,
    doc: "Count-up duration in milliseconds. Zero displays the final value immediately."
  )

  attr(:value_style, :string, default: nil, doc: "Custom CSS for the value container.")
  attr(:decimal_style, :string, default: nil, doc: "Custom CSS for the decimal part.")
  attr(:rest, :global, doc: "Additional HTML attributes for the statistic container.")

  slot(:title_slot, doc: "Rich title content used instead of the title attribute.")
  slot(:prefix_slot, doc: "Rich prefix content used instead of the prefix attribute.")
  slot(:suffix_slot, doc: "Rich suffix content used instead of the suffix attribute.")
  slot(:extra_slot, doc: "Rich supplemental content used instead of the extra attribute.")

  def statistic(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    formatted = format_value(assigns.value, assigns.precision, assigns.group_separator)
    numeric_value = numeric_value(assigns.value)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-statistic", class])
      |> assign(:integer, formatted.integer)
      |> assign(:decimal, formatted.decimal)
      |> assign(:numeric_value, numeric_value)
      |> assign(:has_title, not is_nil(assigns.title) || assigns.title_slot != [])
      |> assign(:has_prefix, not is_nil(assigns.prefix) || assigns.prefix_slot != [])
      |> assign(:has_suffix, not is_nil(assigns.suffix) || assigns.suffix_slot != [])
      |> assign(:has_extra, not is_nil(assigns.extra) || assigns.extra_slot != [])

    ~H"""
    <div
      id={@id}
      class={@class}
      data-value={@numeric_value}
      data-integer={@integer}
      data-decimal={@decimal}
      data-precision={@precision}
      data-group-separator={to_string(@group_separator)}
      data-count-up={to_string(@count_up && not is_nil(@numeric_value))}
      data-count-from={@count_from}
      data-count-duration={@count_duration}
      data-state="idle"
      phx-hook="ArcoLiveStatistic"
      {@rest}
    >
      <div :if={@has_title} class="ar-statistic-title">
        {if @title_slot == [], do: @title, else: render_slot(@title_slot)}
      </div>
      <div class="ar-statistic-content">
        <div class="ar-statistic-value" style={@value_style} aria-busy={to_string(@loading)}>
          <span :if={@loading} class="ar-statistic-skeleton" role="status" aria-label="加载中"></span>
          <%= if !@loading do %>
            <span :if={@has_prefix} class="ar-statistic-prefix">
              {if @prefix_slot == [], do: @prefix, else: render_slot(@prefix_slot)}
            </span>
            <span class="ar-statistic-number" data-part="number">
              <span class="ar-statistic-integer" data-part="integer">{@integer}</span><span
                class="ar-statistic-decimal"
                style={@decimal_style}
                data-part="decimal"
                hidden={is_nil(@decimal)}
              >{if @decimal, do: ".#{@decimal}"}</span>
            </span>
            <span :if={@has_suffix} class="ar-statistic-suffix">
              {if @suffix_slot == [], do: @suffix, else: render_slot(@suffix_slot)}
            </span>
          <% end %>
        </div>
        <div :if={@has_extra} class="ar-statistic-extra">
          {if @extra_slot == [], do: @extra, else: render_slot(@extra_slot)}
        </div>
      </div>
    </div>
    """
  end

  @doc false
  def format_value(value, precision \\ nil, group_separator \\ false) do
    precision = if is_integer(precision) && precision >= 0, do: precision

    formatted =
      cond do
        is_integer(precision) && not is_nil(numeric_value(value)) ->
          :erlang.float_to_binary(numeric_value(value), decimals: precision)

        is_binary(value) ->
          value

        true ->
          to_string(value)
      end

    [integer | decimal_parts] = String.split(formatted, ".", parts: 2)
    integer = if group_separator, do: group_integer(integer), else: integer
    %{integer: integer, decimal: List.first(decimal_parts)}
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

  defp group_integer(integer) do
    String.replace(integer, ~r/\B(?=(\d{3})+(?!\d))/, ",")
  end
end
