defmodule ArcoLive.Storybook.Switch do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_switch/1
  def container, do: {:div, class: "ar-storybook-checkbox-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %VariationGroup{
        id: :basic_states,
        description: "关闭、开启和禁用状态",
        variations: [
          %Variation{
            id: :unchecked,
            attributes: %{name: "notifications", label: "Enable notifications"}
          },
          %Variation{
            id: :checked,
            attributes: %{name: "notifications_checked", label: "Email alerts", checked: true}
          },
          %Variation{
            id: :disabled,
            attributes: %{name: "disabled", label: "Disabled", disabled: true}
          },
          %Variation{
            id: :disabled_checked,
            attributes: %{
              name: "disabled_checked",
              label: "Disabled checked",
              checked: true,
              disabled: true
            }
          }
        ]
      },
      %VariationGroup{
        id: :sizes,
        description: "small 与 default",
        variations:
          for size <- ArcoLive.Switch.switch_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "size_#{size}",
                label: String.capitalize(size),
                size: size,
                checked: true
              }
            }
          end
      },
      %VariationGroup{
        id: :variants,
        description: "circle、round、line 三种形态",
        variations:
          for variant <- ArcoLive.Switch.switch_variants() do
            %Variation{
              id: String.to_atom(variant),
              attributes: %{
                name: "variant_#{variant}",
                label: String.capitalize(variant),
                variant: variant,
                checked: true
              }
            }
          end
      },
      %Variation{
        id: :text,
        description: "开启与关闭文案，small 尺寸不显示",
        attributes: %{
          name: "text",
          label: "Power",
          checked_text: "ON",
          unchecked_text: "OFF"
        }
      },
      %Variation{
        id: :icons,
        description: "滑块图标",
        attributes: %{name: "icons", label: "Icons", checked: true},
        slots: [
          """
          <:checked_icon><.ar_icon name="check" /></:checked_icon>
          <:unchecked_icon><.ar_icon name="close" /></:unchecked_icon>
          """
        ]
      },
      %Variation{
        id: :loading,
        attributes: %{name: "loading", label: "Loading", loading: true}
      },
      %Variation{
        id: :description,
        attributes: %{
          name: "description",
          label: "Dark mode",
          description: "Use a darker color scheme"
        }
      },
      %Variation{
        id: :required,
        attributes: %{name: "required", label: "Required switch", required: true}
      },
      %Variation{
        id: :liveview_event,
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
          label: "الوضع الداكن",
          description: "استخدم نظام ألوان أغمق",
          dir: "rtl"
        }
      }
    ]
  end
end
