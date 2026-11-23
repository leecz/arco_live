defmodule ArcoLiveStorybookWeb.IconItem do
  @moduledoc false
  use Phoenix.Component

  attr(:label, :string, default: nil)

  def ar_icon(assigns) do
    {label, icon_assigns} = Map.pop(assigns, :label)
    label = label || icon_assigns[:name]

    assigns =
      assigns
      |> assign(:label, label)
      |> assign(:icon_assigns, icon_assigns)

    ~H"""
    <span class="ar-storybook-icon-item">
      {ArcoLive.ar_icon(@icon_assigns)}
      <span :if={@label}>{@label}</span>
    </span>
    """
  end
end
