defmodule ArcoLive.Storybook.Button do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  @variants ArcoLive.Button.button_variants()
  @statuses ArcoLive.Button.button_statuses()
  @sizes ArcoLive.Button.button_sizes()

  def function, do: &ArcoLive.ar_button/1
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :default,
        attributes: %{label: "默认按钮"}
      },
      %VariationGroup{
        id: :variants,
        description: "视觉类型",
        variations:
          for variant <- @variants do
            %Variation{
              id: String.to_atom("variant_#{variant}"),
              attributes: %{variant: variant},
              slots: [String.capitalize(variant)]
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "尺寸：24 / 28 / 32 / 36px",
        variations:
          for size <- @sizes do
            %Variation{
              id: String.to_atom("size_#{size}"),
              attributes: %{variant: "primary", size: size},
              slots: [String.capitalize(size)]
            }
          end
      },
      %VariationGroup{
        id: :statuses,
        description: "状态色与全部视觉类型组合",
        variations:
          for status <- @statuses, variant <- @variants do
            %Variation{
              id: String.to_atom("status_#{status}_#{variant}"),
              attributes: %{variant: variant, status: status},
              slots: ["#{String.capitalize(status)} #{String.capitalize(variant)}"]
            }
          end
      },
      %VariationGroup{
        id: :disabled,
        description: "各类型默认及危险状态禁用",
        variations:
          for status <- ~w(default danger), variant <- @variants do
            %Variation{
              id: String.to_atom("disabled_#{status}_#{variant}"),
              attributes: %{variant: variant, status: status, disabled: true},
              slots: ["#{String.capitalize(status)} #{String.capitalize(variant)}"]
            }
          end
      },
      %VariationGroup{
        id: :loading,
        description: "加载状态会阻止激活，并使用 spinner 替换图标",
        variations:
          for variant <- @variants do
            %Variation{
              id: String.to_atom("loading_#{variant}"),
              attributes: %{variant: variant, loading: true},
              slots: ["Loading #{String.capitalize(variant)}"]
            }
          end ++
            [
              %Variation{
                id: :loading_fixed_width,
                attributes: %{variant: "primary", loading: true, loading_fixed_width: true},
                slots: ["固定宽度"]
              },
              %Variation{
                id: :loading_replaces_icon,
                attributes: %{variant: "primary", loading: true},
                slots: ["<:icon><.ar_icon name=\"check\" /></:icon>", "加载时替换图标"]
              },
              %Variation{
                id: :loading_circle,
                attributes: %{
                  variant: "primary",
                  loading: true,
                  shape: "circle",
                  "aria-label": "加载中"
                }
              }
            ]
      },
      %VariationGroup{
        id: :shapes,
        description: "方形、全圆角、圆形和纯图标按钮",
        variations: [
          %Variation{
            id: :shape_square,
            attributes: %{variant: "primary", shape: "square"},
            slots: ["Square"]
          },
          %Variation{
            id: :shape_round,
            attributes: %{variant: "primary", shape: "round"},
            slots: ["Round"]
          },
          %Variation{
            id: :shape_circle,
            attributes: %{variant: "primary", shape: "circle", "aria-label": "完成"},
            slots: ["<:icon><.ar_icon name=\"check\" /></:icon>"]
          },
          %Variation{
            id: :icon_only,
            attributes: %{variant: "secondary", icon_only: true, "aria-label": "关闭"},
            slots: ["<:icon><.ar_icon name=\"close\" /></:icon>"]
          }
        ]
      },
      %VariationGroup{
        id: :icons,
        description: "前置、后置和自动纯图标",
        variations: [
          %Variation{
            id: :icon_leading,
            attributes: %{variant: "primary"},
            slots: ["<:icon><.ar_icon name=\"check\" /></:icon>", "完成"]
          },
          %Variation{
            id: :icon_trailing,
            attributes: %{variant: "primary"},
            slots: ["完成 <.ar_icon name=\"check\" />"]
          },
          %Variation{
            id: :icon_automatic,
            attributes: %{variant: "outline", "aria-label": "完成"},
            slots: ["<:icon><.ar_icon name=\"check\" /></:icon>"]
          }
        ]
      },
      %VariationGroup{
        id: :long,
        description: "宽度撑满容器",
        variations:
          for variant <- @variants do
            %Variation{
              id: String.to_atom("long_#{variant}"),
              attributes: %{variant: variant, long: true},
              slots: ["Long #{String.capitalize(variant)}"]
            }
          end
      },
      %VariationGroup{
        id: :links,
        description: "链接、禁用链接和加载链接",
        variations: [
          %Variation{
            id: :link,
            attributes: %{variant: "primary", href: "#link-button"},
            slots: ["链接按钮"]
          },
          %Variation{
            id: :link_target,
            attributes: %{
              variant: "outline",
              href: "#link-button-target",
              target: "_blank",
              rel: "noreferrer"
            },
            slots: ["新窗口打开"]
          },
          %Variation{
            id: :link_navigate,
            attributes: %{variant: "primary", navigate: "/storybook/general/button"},
            slots: ["LiveView Navigate"]
          },
          %Variation{
            id: :link_patch,
            attributes: %{variant: "outline", patch: "/storybook/general/button?locale=zh-CN"},
            slots: ["LiveView Patch"]
          },
          %Variation{
            id: :link_disabled,
            attributes: %{variant: "primary", href: "#disabled", disabled: true},
            slots: ["禁用链接"]
          },
          %Variation{
            id: :link_loading,
            attributes: %{variant: "primary", href: "#loading", loading: true},
            slots: ["加载链接"]
          }
        ]
      },
      %VariationGroup{
        id: :native_types,
        description: "原生表单类型和值",
        variations:
          for type <- ~w(button submit reset) do
            %Variation{
              id: String.to_atom("native_#{type}"),
              attributes: %{variant: "primary", type: type, name: "action", value: type},
              slots: [String.capitalize(type)]
            }
          end
      },
      %VariationGroup{
        id: :typography_and_rtl,
        description: "两个汉字间距、禁用自动间距和 RTL",
        variations: [
          %Variation{
            id: :two_chinese_characters,
            attributes: %{variant: "primary"},
            slots: ["保存"]
          },
          %Variation{
            id: :two_chinese_characters_disabled,
            attributes: %{variant: "primary", auto_insert_space: false},
            slots: ["保存"]
          },
          %Variation{
            id: :rtl,
            attributes: %{variant: "primary", dir: "rtl"},
            slots: ["<:icon><.ar_icon name=\"check\" /></:icon>", "حفظ"]
          }
        ]
      }
    ]
  end
end
