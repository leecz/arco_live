defmodule ArcoLive.Storybook.Breadcrumb do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_breadcrumb/1
  def container, do: {:div, class: "ar-storybook-breadcrumb-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{label: "Component navigation", items: basic_items()}
      },
      %Variation{
        id: :icons,
        attributes: %{label: "Navigation with icons", items: items_with_icons()}
      },
      %Variation{
        id: :custom_separator,
        attributes: %{label: "Custom separator navigation", items: basic_items(), separator: "›"}
      },
      %Variation{
        id: :separator_icon,
        attributes: %{label: "Icon separator navigation", items: basic_items()},
        slots: ["<:separator_icon><.ar_icon name=\"right\" /></:separator_icon>"]
      },
      %Variation{
        id: :max_count,
        description: "保留首项和末两项，隐藏的祖先链接可从省略号菜单访问",
        attributes: %{
          label: "Long navigation",
          items: long_items(),
          max_count: 3,
          on_select: "select",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :sibling_menu,
        description: "父级链接与下拉按钮相互独立，菜单复用 Menu 组件",
        attributes: %{
          label: "Navigation with sibling pages",
          items: [
            %{label: "Home", href: "#home", icon: "home"},
            %{
              label: "Components",
              href: "#components",
              children: [
                %{label: "Guides", href: "#guides"},
                %{label: "Patterns", href: "#patterns"},
                %{label: "Reference", href: "#reference"}
              ]
            },
            %{label: "Breadcrumb"}
          ],
          on_select: "select",
          on_open_change: "open"
        }
      },
      %Variation{
        id: :custom_size,
        attributes: %{
          label: "Custom size navigation",
          items: basic_items(),
          style: "font-size:12px"
        }
      },
      %Variation{
        id: :empty,
        attributes: %{label: "Empty breadcrumb", items: []}
      }
    ]
  end

  defp basic_items do
    [
      %{label: "Home", href: "#home"},
      %{label: "Components", href: "#components"},
      %{label: "Breadcrumb"}
    ]
  end

  defp items_with_icons do
    [
      %{label: "Home", href: "#home", icon: "home"},
      %{label: "Components", href: "#components", icon: "folder"},
      %{label: "Breadcrumb", icon: "file"}
    ]
  end

  defp long_items do
    [
      %{label: "Home", href: "#home"},
      %{label: "Components", href: "#components"},
      %{label: "Guides", href: "#guides"},
      %{label: "Patterns", href: "#patterns"},
      %{label: "Breadcrumb"}
    ]
  end
end
