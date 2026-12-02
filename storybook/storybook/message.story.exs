defmodule ArcoLive.Storybook.Message do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_message/1
  def container, do: {:iframe, style: "height: 360px"}
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "This is an informational message.",
          default_open: false,
          duration: 0,
          on_close: "close",
          on_open_change: "open"
        },
        slots: [trigger("Show message")]
      },
      %VariationGroup{
        id: :statuses,
        description: "Info、success、warning、error、loading、normal",
        variations:
          for status <- ArcoLive.Message.message_statuses() do
            %Variation{
              id: String.to_atom(status),
              attributes: %{
                status: status,
                label: "This is a #{status} message.",
                default_open: false,
                duration: 0
              },
              slots: [trigger(String.capitalize(status))]
            }
          end
      },
      %Variation{
        id: :auto_close,
        attributes: %{
          status: "success",
          label: "Saved. This message closes after five seconds.",
          default_open: false,
          duration: 5000
        },
        slots: [trigger("Show for 5 seconds")]
      },
      %Variation{
        id: :bottom,
        attributes: %{
          status: "success",
          label: "This message appears at the bottom.",
          position: "bottom",
          default_open: false,
          duration: 0
        },
        slots: [trigger("Show at bottom")]
      },
      %Variation{
        id: :persistent,
        attributes: %{
          status: "warning",
          label: "This message remains until it is dismissed.",
          default_open: false,
          duration: 0
        },
        slots: [trigger("Show persistent message")]
      },
      %Variation{
        id: :custom_icon,
        attributes: %{
          status: "normal",
          label: "A new update is ready to install.",
          default_open: false,
          duration: 0
        },
        slots: [
          trigger("Show update"),
          "<:icon><.ar_icon name=\"notification\" /></:icon>"
        ]
      },
      %Variation{
        id: :without_close,
        attributes: %{
          status: "info",
          label: "This message only closes automatically.",
          default_open: false,
          duration: 5000,
          closable: false
        },
        slots: [trigger("Show without close button")]
      }
    ]
  end

  defp trigger(label) do
    "<:trigger><.ar_button variant=\"primary\" label=\"#{label}\" /></:trigger>"
  end
end
