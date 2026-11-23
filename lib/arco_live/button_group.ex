defmodule ArcoLive.ButtonGroup do
  @moduledoc """
  Groups related buttons and joins their borders and outer corners.
  """

  use Phoenix.Component

  attr(:rest, :global)
  slot(:inner_block, required: true)

  def button_group(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)

    assigns =
      assigns
      |> assign(:rest, rest)
      |> assign(:class, ["ar-button-group", class])

    ~H"""
    <div class={@class} role="group" {@rest}>
      {render_slot(@inner_block)}
    </div>
    """
  end
end
