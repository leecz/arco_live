defmodule ArcoLive.Storybook.Image do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_image/1
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          src: "/images/mountains.svg",
          alt: "Blue mountain landscape",
          width: 320,
          height: 210,
          show_loader: true
        }
      },
      %VariationGroup{
        id: :footer_positions,
        description: "inner、outer 说明区",
        variations:
          for position <- ArcoLive.Image.image_footer_positions() do
            %Variation{
              id: String.to_atom(position),
              attributes: %{
                src: "/images/mountains.svg",
                alt: "Mountain landscape",
                title: "Mountain landscape",
                description: "A responsive SVG illustration.",
                width: 320,
                height: 210,
                footer_position: position
              }
            }
          end
      },
      %Variation{
        id: :with_actions,
        attributes: %{
          src: "/images/workspace.svg",
          alt: "Workspace interface",
          title: "Workspace",
          description: "Image with custom footer actions.",
          width: 320,
          height: 210,
          footer_position: "outer"
        },
        slots: [
          "<:actions><.ar_button variant=\"text\" icon_only aria-label=\"Download\"><:icon><.ar_icon name=\"download\" /></:icon></.ar_button></:actions>"
        ]
      },
      %Variation{
        id: :simple,
        attributes: %{
          src: "/images/mountains.svg",
          alt: "Mountain landscape",
          title: "Simple caption",
          description: "Hidden in simple mode.",
          width: 320,
          height: 210,
          simple: true
        }
      },
      %VariationGroup{
        id: :fits,
        description: "contain、cover、fill、none、scale-down",
        variations:
          for fit <- ArcoLive.Image.image_fits() do
            %Variation{
              id: String.to_atom(fit),
              attributes: %{
                src: "/images/mountains.svg",
                alt: fit,
                width: 180,
                height: 120,
                fit: fit
              }
            }
          end
      },
      %Variation{
        id: :custom_loader,
        attributes: %{
          src: "/images/workspace.svg",
          alt: "Loading workspace",
          width: 320,
          height: 210,
          show_loader: true
        },
        slots: ["<:loader><.ar_icon name=\"loading\" /><span>Loading image…</span></:loader>"]
      },
      %Variation{
        id: :error,
        description: "加载失败时显示默认错误回退",
        attributes: %{
          src: "/images/missing-image.svg",
          alt: "Unable to load image",
          width: 320,
          height: 210
        }
      },
      %Variation{
        id: :custom_error,
        attributes: %{
          src: "/images/missing-custom.svg",
          width: 320,
          height: 210
        },
        slots: [
          "<:error><.ar_icon name=\"image_close\" /><span>Image unavailable</span></:error>"
        ]
      },
      %Variation{
        id: :without_preview,
        attributes: %{
          src: "/images/workspace.svg",
          alt: "Workspace without preview",
          width: 320,
          height: 210,
          preview: false
        }
      },
      %Variation{
        id: :responsive,
        description: "保留 srcset、sizes 和 fetchpriority 原生能力",
        attributes: %{
          src: "/images/mountains.svg",
          srcset: "/images/mountains.svg 960w, /images/workspace.svg 960w",
          sizes: "(max-width: 600px) 100vw, 320px",
          alt: "Responsive illustration",
          width: "100%",
          height: 240,
          loading: "eager",
          fetchpriority: "high"
        }
      }
    ]
  end
end
