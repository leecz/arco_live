defmodule ArcoLive.Storybook.Tag do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_tag/1
  def container, do: {:div, class: "ar-storybook-tag-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{id: :basic, attributes: %{label: "基础标签"}},
      %VariationGroup{
        id: :colors,
        description: "语义色板和 Arco 颜色名称",
        variations:
          for color <- ArcoLive.Tag.tag_colors() do
            %Variation{
              id: String.to_atom(color),
              attributes: %{label: color, color: color}
            }
          end
      },
      %VariationGroup{
        id: :variants,
        description: "light、solid、outline",
        variations:
          for variant <- ArcoLive.Tag.tag_variants() do
            %Variation{
              id: String.to_atom(variant),
              attributes: %{label: variant, color: "primary", variant: variant}
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "small、default、medium、large",
        variations:
          for size <- ArcoLive.Tag.tag_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{label: size, size: size}
            }
          end
      },
      %Variation{
        id: :bordered,
        attributes: %{label: "带边框", color: "primary", bordered: true}
      },
      %Variation{
        id: :icon,
        attributes: %{label: "图标标签"},
        slots: ["<:icon><.ar_icon name=\"check\" /></:icon>"]
      },
      %Variation{
        id: :closable,
        description: "关闭后立即隐藏并发送 close 事件",
        attributes: %{label: "可关闭", closable: true, on_close: "close"}
      },
      %Variation{
        id: :custom_close_icon,
        attributes: %{label: "自定义关闭图标", closable: true, on_close: "close"},
        slots: ["<:close_icon><.ar_icon name=\"close_circle_fill\" /></:close_icon>"]
      },
      %Variation{
        id: :checkable,
        description: "点击或 Enter/Space 切换选中状态",
        attributes: %{label: "未选中", checkable: true, on_check: "check"}
      },
      %Variation{
        id: :checked,
        attributes: %{
          label: "已选中",
          color: "primary",
          checkable: true,
          checked: true,
          on_check: "check"
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{
          label: "禁用",
          checkable: true,
          closable: true,
          disabled: true
        }
      },
      %Variation{
        id: :custom_color,
        attributes: %{label: "自定义颜色", color: "#7c3aed", bordered: true}
      },
      %Variation{
        id: :hidden,
        description: "visible: false",
        attributes: %{label: "不可见", visible: false}
      }
    ]
  end
end
