defmodule ArcoLive.Storybook.AvatarGroup do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_avatar_group/1
  def container, do: {:div, class: "ar-storybook-tag-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "Project team",
          size: 40,
          items: team()
        }
      },
      %Variation{
        id: :square,
        attributes: %{
          label: "Square team",
          size: 40,
          shape: "square",
          items: team()
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "统一设置组内头像尺寸和重叠距离",
        variations:
          for size <- [24, 32, 48, 64] do
            %Variation{
              id: :"size_#{size}",
              attributes: %{label: "#{size}px team", size: size, items: team()}
            }
          end
      },
      %Variation{
        id: :mixed_content,
        description: "文字、图标和图片头像混合",
        attributes: %{
          label: "Mixed avatars",
          size: 48,
          items: [
            %{label: "A"},
            %{icon: "user", alt: "User"},
            %{src: "/images/mountains.svg", alt: "Mountain", label: "M"},
            %{src: "/images/workspace.svg", alt: "Workspace", label: "W"},
            %{label: "Design"}
          ]
        }
      },
      %Variation{
        id: :max_count,
        description: "最多显示三个，点击 +N 查看其余头像",
        attributes: %{
          label: "Large team",
          size: 40,
          max_count: 3,
          items: ["Arco", "Design", "Phoenix", "LiveView", "Elixir", "Ecto"]
        }
      },
      %Variation{
        id: :zero_max_count,
        description: "max_count 为 0 时仅显示溢出触发器",
        attributes: %{
          label: "Collapsed team",
          size: 40,
          max_count: 0,
          items: team()
        }
      },
      %VariationGroup{
        id: :stacking,
        description: "默认前项覆盖后项，可改为 z-index 递增",
        variations: [
          %Variation{
            id: :descending,
            attributes: %{label: "Descending stack", size: 48, items: ["A", "B", "C", "D"]}
          },
          %Variation{
            id: :ascending,
            attributes: %{
              label: "Ascending stack",
              size: 48,
              z_index_ascend: true,
              items: ["A", "B", "C", "D"]
            }
          }
        ]
      },
      %Variation{
        id: :item_overrides,
        description: "单个头像可覆盖组形状与尺寸",
        attributes: %{
          label: "Custom team",
          size: 36,
          avatar: [
            %{__slot__: :avatar, label: "A"},
            %{__slot__: :avatar, label: "B", shape: "square", size: 48},
            %{__slot__: :avatar, label: "C"}
          ]
        }
      }
    ]
  end

  defp team do
    [
      %{label: "A", style: "background: #7bc616; color: #fff"},
      %{label: "B", style: "background: #14c9c9; color: #fff"},
      %{label: "C", style: "background: #168cff; color: #fff"},
      %{label: "Arco", style: "background: #ff7d00; color: #fff"},
      %{label: "Design", style: "background: #ffc72e; color: #1d2129"}
    ]
  end
end
