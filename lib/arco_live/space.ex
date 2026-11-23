defmodule ArcoLive.Space do
  @moduledoc """
  Lays out content with Arco spacing, alignment, wrapping, and separators.
  """

  use Phoenix.Component

  @space_sizes ~w(mini small medium large)
  @space_directions ~w(horizontal vertical)
  @space_alignments ~w(start center end baseline)

  def space_sizes, do: @space_sizes
  def space_directions, do: @space_directions
  def space_alignments, do: @space_alignments

  attr(:size, :any,
    default: "small",
    doc: "Spacing size: mini/small/medium/large, a number of pixels, or [horizontal, vertical]."
  )

  attr(:direction, :string,
    values: @space_directions,
    default: "horizontal",
    doc: "Lays out items horizontally or vertically."
  )

  attr(:align, :string,
    default: nil,
    doc:
      "Aligns items with start/center/end/baseline. Defaults to center horizontally and stretch vertically."
  )

  attr(:wrap, :boolean,
    default: false,
    doc: "Allows items to wrap with both row and column gaps."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the space container.")

  slot(:item, doc: "Repeatable item slot. Use this slot when inserting separators.")

  slot(:split,
    doc: "Separator rendered between adjacent item slots. It can contain text or an icon."
  )

  slot(:inner_block, doc: "Content rendered directly when item slots are not needed.")

  def space(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    {row_gap, column_gap} = gap_sizes(assigns.size)
    align = assigns.align || if(assigns.direction == "horizontal", do: "center", else: "stretch")

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-space", class])
      |> assign(:align, align)
      |> assign(:wrap, if(assigns.wrap, do: "true"))
      |> assign(:style, [
        "--ar-space-row-gap:",
        row_gap,
        ";--ar-space-column-gap:",
        column_gap,
        ";",
        custom_style || ""
      ])

    ~H"""
    <div
      class={@class}
      style={@style}
      data-direction={@direction}
      data-align={@align}
      data-wrap={@wrap}
      {@rest}
    >
      <%= for {item, index} <- Enum.with_index(@item) do %>
        <span :if={index > 0 && @split != []} class="ar-space-split">
          {render_slot(@split)}
        </span>
        <span class="ar-space-item">{render_slot(item)}</span>
      <% end %>
      {render_slot(@inner_block)}
    </div>
    """
  end

  defp gap_sizes(size) when is_number(size) do
    gap = css_size(size)
    {gap, gap}
  end

  defp gap_sizes(size) when is_binary(size) do
    gap = css_size(size)
    {gap, gap}
  end

  defp gap_sizes([horizontal, vertical]) do
    {css_size(vertical), css_size(horizontal)}
  end

  defp gap_sizes(size) do
    raise ArgumentError,
          "ArcoLive.Space size must be a named size, a number, or [horizontal, vertical], got: #{inspect(size)}"
  end

  defp css_size(size) when size in @space_sizes, do: "var(--ar-space-size-#{size})"
  defp css_size(size) when is_number(size), do: "#{size}px"

  defp css_size(size) do
    raise ArgumentError, "ArcoLive.Space size must be valid, got: #{inspect(size)}"
  end
end
