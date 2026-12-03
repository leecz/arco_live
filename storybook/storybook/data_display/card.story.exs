defmodule ArcoLive.Storybook.Card do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_card/1
  def container, do: {:div, class: "ar-storybook-form-catalog"}

  def imports do
    [
      {ArcoLive,
       [ar_avatar: 1, ar_button: 1, ar_card_grid: 1, ar_card_meta: 1, ar_icon: 1, ar_image: 1]}
    ]
  end

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          title: "Arco Card",
          extra: "More",
          style: "max-width: 360px"
        },
        slots: [
          "ByteDance's core product, Toutiao, is a content platform that delivers information in various formats."
        ]
      },
      %Variation{
        id: :only_content,
        description: "没有标题、封面或操作区时仅渲染正文",
        attributes: %{style: "max-width: 360px"},
        slots: ["A simple content-only card with an article root."]
      },
      %VariationGroup{
        id: :sizes,
        description: "default 与 small 间距",
        variations:
          for size <- ArcoLive.Card.card_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                title: String.capitalize(size),
                size: size,
                style: "max-width: 360px"
              },
              slots: ["Card body content"]
            }
          end
      },
      %VariationGroup{
        id: :presentation,
        description: "无边框和悬浮阴影",
        variations: [
          %Variation{
            id: :borderless,
            attributes: %{
              title: "Borderless",
              bordered: false,
              style: "max-width: 360px"
            },
            slots: ["No visible outer border."]
          },
          %Variation{
            id: :hoverable,
            attributes: %{
              title: "Hoverable",
              hoverable: true,
              style: "max-width: 360px"
            },
            slots: ["Hover this card to reveal its shadow."]
          }
        ]
      },
      %Variation{
        id: :cover,
        description: "复用 Image 渲染封面，并保留原生 footer 操作",
        attributes: %{
          title: "Mountain landscape",
          extra: "Explore",
          style: "max-width: 360px"
        },
        slots: [
          """
          <:cover><.ar_image id="card-mountain-cover" src="/images/mountains.svg" alt="Blue mountain landscape" width="100%" height={180} preview={false} /></:cover>
          A scenic destination for your next adventure.
          <:action><.ar_button variant="text">Save</.ar_button></:action>
          <:action><.ar_button variant="text">Share</.ar_button></:action>
          """
        ]
      },
      %Variation{
        id: :with_actions,
        attributes: %{
          title: "Project settings",
          style: "max-width: 360px"
        },
        slots: [
          """
          Manage visibility, notifications, and collaborators.
          <:action><.ar_button variant="text" icon_only aria-label="Edit"><:icon><.ar_icon name="edit" /></:icon></.ar_button></:action>
          <:action><.ar_button variant="text" icon_only aria-label="Delete"><:icon><.ar_icon name="delete" /></:icon></.ar_button></:action>
          """
        ]
      },
      %Variation{
        id: :meta,
        description: "Card.Meta 标题、描述、头像和独立操作区",
        attributes: %{style: "max-width: 360px"},
        slots: [
          """
          <.ar_card_meta title="Arco Design" description="A comprehensive design system for modern web applications.">
            <:avatar><.ar_avatar id="meta-avatar" label="A" size={32} /></:avatar>
            <:action><.ar_button variant="text">Follow</.ar_button></:action>
          </.ar_card_meta>
          """
        ]
      },
      %Variation{
        id: :rich_meta,
        description: "富文本标题和描述",
        attributes: %{style: "max-width: 360px"},
        slots: [
          """
          <.ar_card_meta>
            <:title_content><strong>Phoenix LiveView</strong></:title_content>
            <:description_content><span>Real-time interfaces with semantic server rendering.</span></:description_content>
            <:avatar><.ar_avatar id="rich-meta-avatar" icon="code" alt="Code" size={32} /></:avatar>
            <:action><.ar_button variant="text">Details</.ar_button></:action>
          </.ar_card_meta>
          """
        ]
      },
      %Variation{
        id: :loading,
        description: "加载时使用带可访问名称的原生 progress",
        attributes: %{
          title: "Loading results",
          loading: true,
          loading_label: "Loading project activity",
          style: "max-width: 360px"
        }
      },
      %Variation{
        id: :grid,
        description: "Card.Grid 将内容分隔为可悬浮网格",
        attributes: %{bordered: false},
        slots: [
          """
          <.ar_card_grid :for={index <- 1..6} style="width: 33.333333%" hoverable={rem(index, 2) == 0}>
            <div style="padding: 24px 16px; text-align: center">Grid cell <%= index %></div>
          </.ar_card_grid>
          """
        ]
      },
      %Variation{
        id: :custom_heading,
        description: "标题层级可配置为 h2–h6",
        attributes: %{
          title: "Semantic heading",
          heading_level: 4,
          header_style: "border-block-end: 0",
          body_style: "padding-block-start: 8px",
          style: "max-width: 360px"
        },
        slots: ["This card uses an h4 heading and custom region spacing."]
      }
    ]
  end
end
