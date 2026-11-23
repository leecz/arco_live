defmodule ArcoLive.Storybook.Radio do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_radio/1
  def container, do: {:div, class: "ar-storybook-checkbox-catalog"}

  def variations do
    [
      %VariationGroup{
        id: :basic_states,
        description: "未选中、选中和错误状态",
        variations: [
          %Variation{
            id: :unchecked,
            attributes: %{name: "visibility", value: "public", label: "Public"}
          },
          %Variation{
            id: :checked,
            attributes: %{name: "visibility", value: "private", label: "Private", checked: true}
          },
          %Variation{
            id: :error,
            attributes: %{name: "visibility", value: "private", label: "Error", status: "error"}
          }
        ]
      },
      %VariationGroup{
        id: :disabled_states,
        description: "禁用状态",
        variations: [
          %Variation{
            id: :unchecked,
            attributes: %{
              name: "disabled",
              value: "off",
              label: "Disabled unchecked",
              disabled: true
            }
          },
          %Variation{
            id: :checked,
            attributes: %{
              name: "disabled_checked",
              value: "on",
              label: "Disabled checked",
              checked: true,
              disabled: true
            }
          }
        ]
      },
      %Variation{
        id: :description,
        attributes: %{
          name: "description",
          value: "enabled",
          label: "Enable comments",
          description: "Allow other people to reply to your posts"
        }
      },
      %Variation{
        id: :required,
        attributes: %{
          name: "required",
          value: "accepted",
          label: "Required radio",
          required: true
        }
      },
      %VariationGroup{
        id: :button_style,
        description: "按钮式单选及尺寸",
        variations:
          for size <- ArcoLive.Radio.radio_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "button_#{size}",
                value: size,
                label: String.capitalize(size),
                variant: "button",
                size: size,
                checked: true
              }
            }
          end
      },
      %Variation{
        id: :liveview_event,
        attributes: %{
          name: "liveview",
          value: "enabled",
          label: "Select through LiveView",
          "phx-change": "change"
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          value: "accepted",
          label: "أوافق",
          description: "اقرأ قبل المتابعة",
          dir: "rtl"
        }
      }
    ]
  end
end
