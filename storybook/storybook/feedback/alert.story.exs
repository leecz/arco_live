defmodule ArcoLive.Storybook.Alert do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_alert/1
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %VariationGroup{
        id: :statuses,
        description: "Info、success、warning、error",
        variations:
          for status <- ArcoLive.Alert.alert_statuses() do
            %Variation{
              id: String.to_atom(status),
              attributes: %{
                status: status,
                label:
                  "This is #{if status in ["info", "error"], do: "an", else: "a"} #{status} alert."
              }
            }
          end
      },
      %Variation{
        id: :with_title,
        attributes: %{
          status: "info",
          title: "New version available",
          label: "Restart the application to install the latest features and fixes."
        }
      },
      %Variation{
        id: :closable,
        attributes: %{
          status: "success",
          title: "Changes saved",
          label: "Your preferences have been updated successfully.",
          closable: true,
          on_close: "close",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :with_action,
        attributes: %{
          status: "warning",
          label: "Your trial expires in three days.",
          closable: true
        },
        slots: [
          "<:action><.ar_button variant=\"text\" status=\"warning\" label=\"Renew\" /></:action>"
        ]
      },
      %Variation{
        id: :custom_icon,
        attributes: %{
          status: "info",
          title: "Scheduled maintenance",
          label: "The service will be unavailable on Sunday from 02:00 to 03:00."
        },
        slots: ["<:icon><.ar_icon name=\"clock_circle\" /></:icon>"]
      },
      %Variation{
        id: :without_icon,
        attributes: %{
          status: "error",
          label: "The request could not be completed.",
          show_icon: false
        }
      },
      %Variation{
        id: :banner,
        attributes: %{
          status: "warning",
          label: "System maintenance is scheduled for tonight.",
          banner: true,
          closable: true
        }
      }
    ]
  end
end
