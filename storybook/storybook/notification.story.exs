defmodule ArcoLive.Storybook.Notification do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_notification/1
  def container, do: {:iframe, style: "height: 480px"}
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          title: "Deployment complete",
          label: "Version 2.4 is now available in production.",
          default_open: false,
          duration: 0,
          on_close: "close",
          on_open_change: "open"
        },
        slots: [trigger("Show notification")]
      },
      %VariationGroup{
        id: :statuses,
        description: "info、success、warning、error、normal",
        variations:
          for status <- ArcoLive.Notification.notification_statuses() do
            %Variation{
              id: String.to_atom(status),
              attributes: %{
                status: status,
                title: String.capitalize(status),
                label: "This is a #{status} notification.",
                default_open: false,
                duration: 0
              },
              slots: [trigger(String.capitalize(status))]
            }
          end
      },
      %VariationGroup{
        id: :positions,
        description: "topLeft、topRight、bottomLeft、bottomRight",
        variations:
          for position <- ArcoLive.Notification.notification_positions() do
            %Variation{
              id: String.to_atom(position),
              attributes: %{
                title: position,
                label: "Notification at #{position}.",
                position: position,
                default_open: false,
                duration: 0
              },
              slots: [trigger(position)]
            }
          end
      },
      %Variation{
        id: :auto_close,
        attributes: %{
          status: "success",
          title: "Changes saved",
          label: "This notification closes after five seconds.",
          default_open: false,
          duration: 5000
        },
        slots: [trigger("Show for 5 seconds")]
      },
      %Variation{
        id: :with_action,
        attributes: %{
          title: "New comment",
          label: "Alex mentioned you in the design review.",
          default_open: false,
          duration: 0
        },
        slots: [
          trigger("Show with action"),
          "<:action><.ar_button size=\"small\" variant=\"primary\" label=\"View comment\" /></:action>"
        ]
      },
      %Variation{
        id: :custom_icon,
        attributes: %{
          status: "normal",
          title: "Scheduled maintenance",
          label: "Sunday from 02:00 to 03:00.",
          default_open: false,
          duration: 0
        },
        slots: [
          trigger("Show custom icon"),
          "<:icon><.ar_icon name=\"clock_circle\" /></:icon>"
        ]
      }
    ]
  end

  defp trigger(label) do
    "<:trigger><.ar_button variant=\"primary\" label=\"#{label}\" /></:trigger>"
  end
end
