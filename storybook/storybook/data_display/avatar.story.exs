defmodule ArcoLive.Storybook.Avatar do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_avatar/1
  def container, do: {:div, class: "ar-storybook-tag-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{label: "A"}
      },
      %Variation{
        id: :icon,
        attributes: %{alt: "User", icon: "user", size: 48}
      },
      %VariationGroup{
        id: :shapes,
        description: "circle 圆形、square 圆角方形",
        variations:
          for shape <- ArcoLive.Avatar.avatar_shapes() do
            %Variation{
              id: String.to_atom(shape),
              attributes: %{label: "A", shape: shape, size: 48}
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "支持任意像素尺寸",
        variations:
          for size <- [24, 32, 40, 56, 72] do
            %Variation{
              id: :"size_#{size}",
              attributes: %{label: "A", size: size}
            }
          end
      },
      %Variation{
        id: :image,
        attributes: %{
          src: "/images/mountains.svg",
          alt: "Mountain avatar",
          label: "M",
          size: 56,
          loading: "eager"
        }
      },
      %Variation{
        id: :square_image,
        attributes: %{
          src: "/images/workspace.svg",
          alt: "Workspace avatar",
          label: "W",
          shape: "square",
          size: 56
        }
      },
      %Variation{
        id: :image_error,
        description: "图片加载失败后显示文字回退，并发送错误事件",
        attributes: %{
          src: "/images/missing-avatar.svg",
          alt: "Arco Design",
          label: "AD",
          size: 56,
          on_error: "error"
        }
      },
      %Variation{
        id: :auto_fix,
        description: "长文本自动缩放以适应头像",
        attributes: %{label: "Design", size: 48}
      },
      %Variation{
        id: :auto_fix_disabled,
        description: "关闭自动字号缩放",
        attributes: %{label: "Design", size: 48, auto_fix_font_size: false}
      },
      %Variation{
        id: :custom_content,
        attributes: %{alt: "Applications", size: 48},
        slots: ["<.ar_icon name=\"apps\" />"]
      },
      %Variation{
        id: :colors,
        attributes: %{
          label: "A",
          size: 48,
          style: "background: #168cff; color: #fff"
        }
      },
      %VariationGroup{
        id: :triggers,
        description: "原生键盘可操作的角落按钮和遮罩按钮",
        variations: [
          %Variation{
            id: :button,
            attributes: %{
              label: "A",
              size: 56,
              trigger_icon: "camera",
              trigger_label: "Upload avatar",
              on_click: "edit",
              style: "background: #168cff; color: #fff"
            }
          },
          %Variation{
            id: :mask,
            attributes: %{
              src: "/images/mountains.svg",
              alt: "Mountain avatar",
              label: "M",
              size: 56,
              trigger_icon: "edit",
              trigger_type: "mask",
              trigger_label: "Edit avatar",
              on_click: "edit"
            }
          },
          %Variation{
            id: :disabled,
            attributes: %{
              label: "A",
              size: 56,
              trigger_icon: "edit",
              trigger_label: "Editing unavailable",
              disabled: true,
              on_click: "edit"
            }
          }
        ]
      },
      %Variation{
        id: :decorative,
        description: "alt 为空字符串时作为装饰头像，不进入辅助树",
        attributes: %{label: "A", alt: "", size: 48}
      }
    ]
  end
end
