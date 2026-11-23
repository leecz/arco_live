defmodule ArcoLive.Storybook.Checkbox do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_checkbox/1
  def container, do: {:div, class: "ar-storybook-checkbox-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %VariationGroup{
        id: :basic_states,
        description: "未选中、选中和半选状态",
        variations: [
          %Variation{
            id: :unchecked,
            attributes: %{name: "notifications", label: "Enable notifications"}
          },
          %Variation{
            id: :checked,
            attributes: %{name: "email_alerts", label: "Email alerts", checked: true}
          },
          %Variation{
            id: :indeterminate,
            attributes: %{name: "partial", label: "Partially selected", indeterminate: true}
          }
        ]
      },
      %VariationGroup{
        id: :status_and_description,
        description: "描述、错误状态和错误消息",
        variations: [
          %Variation{
            id: :description,
            attributes: %{
              name: "marketing",
              label: "Marketing emails",
              description: "Receive updates about new features and promotions"
            }
          },
          %Variation{
            id: :error,
            attributes: %{name: "error", label: "Error status", status: "error"}
          },
          %Variation{
            id: :error_message,
            attributes: %{
              name: "terms_error",
              label: "Accept the terms",
              description: "Read the terms before continuing",
              error: "You must accept the terms to register"
            }
          },
          %Variation{
            id: :hidden_error_message,
            attributes: %{
              name: "hidden_error",
              label: "Error without message",
              error: "Invalid",
              show_error_message: false,
              description: "The error border remains visible"
            }
          }
        ]
      },
      %VariationGroup{
        id: :disabled_states,
        description: "禁用状态",
        variations: [
          %Variation{
            id: :unchecked,
            attributes: %{name: "disabled", label: "Disabled unchecked", disabled: true}
          },
          %Variation{
            id: :checked,
            attributes: %{
              name: "disabled_checked",
              label: "Disabled checked",
              checked: true,
              disabled: true
            }
          },
          %Variation{
            id: :indeterminate,
            attributes: %{
              name: "disabled_indeterminate",
              label: "Disabled indeterminate",
              indeterminate: true,
              disabled: true
            }
          }
        ]
      },
      %VariationGroup{
        id: :required,
        description: "原生必填约束和视觉指示",
        variations: [
          %Variation{
            id: :required,
            attributes: %{name: "required", label: "Required checkbox", required: true}
          },
          %Variation{
            id: :without_indicator,
            attributes: %{
              name: "required_without_indicator",
              label: "Required without asterisk",
              required: true,
              show_required: false
            }
          }
        ]
      },
      %Variation{
        id: :custom_icon,
        description: "自定义选中态图标",
        attributes: %{name: "custom_icon", label: "Custom icon", checked: true},
        slots: ["<:icon><.ar_icon name=\"at\" /></:icon>"]
      },
      %Variation{
        id: :liveview_event,
        description: "通过 phx-change 处理 LiveView 状态更新",
        attributes: %{
          name: "liveview",
          label: "Toggle through LiveView",
          "phx-change": "toggle"
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          label: "أوافق على الشروط",
          description: "اقرأ الشروط قبل المتابعة",
          dir: "rtl"
        }
      }
    ]
  end
end
