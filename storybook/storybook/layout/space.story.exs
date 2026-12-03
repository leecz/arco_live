defmodule ArcoLive.Storybook.Space do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_space/1
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        slots: [
          """
          <.ar_button variant="primary">保存</.ar_button>
          <.ar_button>取消</.ar_button>
          <.ar_button variant="outline">更多</.ar_button>
          """
        ]
      },
      %VariationGroup{
        id: :sizes,
        description: "mini 4px、small 8px、medium 16px、large 24px",
        variations:
          for size <- ArcoLive.Space.space_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{size: size},
              slots: ["<.ar_button>Item 1</.ar_button><.ar_button>Item 2</.ar_button>"]
            }
          end ++
            [
              %Variation{
                id: :numeric,
                attributes: %{size: 32},
                slots: ["<.ar_button>Item 1</.ar_button><.ar_button>Item 2</.ar_button>"]
              },
              %Variation{
                id: :axes,
                attributes: %{size: [12, 24]},
                slots: ["<.ar_button>Item 1</.ar_button><.ar_button>Item 2</.ar_button>"]
              }
            ]
      },
      %Variation{
        id: :vertical,
        attributes: %{direction: "vertical"},
        slots: [
          "<.ar_button variant=\"primary\">第一项</.ar_button><.ar_button>第二项</.ar_button>"
        ]
      },
      %VariationGroup{
        id: :alignments,
        description: "start、center、end、baseline",
        variations:
          for align <- ArcoLive.Space.space_alignments() do
            %Variation{
              id: String.to_atom(align),
              attributes: %{align: align},
              slots: [
                "<.ar_button size=\"small\">Small</.ar_button><.ar_button size=\"large\" variant=\"primary\">Large</.ar_button>"
              ]
            }
          end
      },
      %Variation{
        id: :wrap,
        attributes: %{wrap: true, size: [12, 18], class: "ar-storybook-space-wrap"},
        slots:
          for index <- 1..10 do
            "<.ar_button variant=\"primary\">Item #{index}</.ar_button>"
          end
      },
      %Variation{
        id: :split,
        slots: [
          """
          <:item><span>第一项</span></:item>
          <:item><span>第二项</span></:item>
          <:item><span>第三项</span></:item>
          <:split><.ar_icon name="right" /></:split>
          """
        ]
      },
      %Variation{
        id: :rtl,
        attributes: %{dir: "rtl"},
        slots: [
          """
          <.ar_button variant="primary">حفظ</.ar_button>
          <.ar_button>إلغاء</.ar_button>
          """
        ]
      }
    ]
  end
end
