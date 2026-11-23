defmodule ArcoLive.Storybook.RadioGroup do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_radio_group/1
  def container, do: {:div, class: "ar-storybook-checkbox-catalog"}

  def variations do
    [
      %Variation{
        id: :horizontal,
        attributes: %{
          name: "horizontal_options",
          label: "Options",
          options: options(),
          value: "option-2",
          change_event: "change"
        }
      },
      %Variation{
        id: :vertical,
        attributes: %{
          name: "vertical_options",
          label: "Vertical options",
          options: options(),
          value: "option-1",
          direction: "vertical"
        }
      },
      %VariationGroup{
        id: :button_groups,
        description: "按钮式分组及尺寸",
        variations:
          for size <- ArcoLive.Radio.radio_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "button_#{size}",
                label: "Button group",
                options: options(),
                value: "option-1",
                variant: "button",
                size: size
              }
            }
          end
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
          value: "available"
        }
      },
      %Variation{
        id: :disabled_group,
        attributes: %{
          name: "disabled_group",
          label: "Disabled group",
          options: options(),
          value: "option-1",
          disabled: true
        }
      },
      %Variation{
        id: :error,
        attributes: %{
          name: "error_group",
          label: "Error group",
          options: options(),
          error: "Select an option"
        }
      },
      %Variation{
        id: :required,
        attributes: %{
          name: "required_group",
          label: "Required group",
          options: options(),
          required: true
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl_group",
          label: "الخيارات",
          options: ["الأول", "الثاني", "الثالث"],
          value: "الأول",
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
