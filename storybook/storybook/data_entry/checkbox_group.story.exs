defmodule ArcoLive.Storybook.CheckboxGroup do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_checkbox_group/1
  def container, do: {:div, class: "ar-storybook-checkbox-catalog"}

  def variations do
    [
      %Variation{
        id: :horizontal,
        attributes: %{
          name: "horizontal_options",
          label: "Options",
          options: options(),
          value: ["option-1", "option-3"],
          change_event: "change"
        }
      },
      %Variation{
        id: :vertical,
        attributes: %{
          name: "vertical_options",
          label: "Vertical options",
          options: options(),
          value: ["option-2"],
          direction: "vertical"
        }
      },
      %Variation{
        id: :disabled_option,
        attributes: %{
          name: "disabled_option",
          label: "One disabled option",
          options: [
            %{label: "Available", value: "available"},
            %{label: "Unavailable", value: "unavailable", disabled: true},
            %{label: "With description", value: "description", description: "More information"}
          ],
          value: ["available"]
        }
      },
      %Variation{
        id: :disabled_group,
        attributes: %{
          name: "disabled_group",
          label: "Disabled group",
          options: options(),
          value: ["option-1"],
          disabled: true
        }
      },
      %Variation{
        id: :error,
        attributes: %{
          name: "error_group",
          label: "Error group",
          options: options(),
          status: "error"
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl_group",
          label: "الخيارات",
          options: ["الأول", "الثاني", "الثالث"],
          value: ["الأول"],
          direction: "vertical",
          dir: "rtl"
        }
      }
    ]
  end

  defp options do
    [
      %{label: "Option 1", value: "option-1"},
      %{label: "Option 2", value: "option-2"},
      %{label: "Option 3", value: "option-3"}
    ]
  end
end
