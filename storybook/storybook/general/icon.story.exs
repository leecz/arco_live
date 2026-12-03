defmodule ArcoLive.Storybook.Icon do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLiveStorybookWeb.IconItem.ar_icon/1
  def container, do: {:div, class: "ar-storybook-icon-catalog"}

  defp builtin_groups do
    ArcoLiveStorybookWeb.IconCatalogData.groups()
    |> Enum.with_index(1)
    |> Enum.map(fn {group, index} ->
      %VariationGroup{
        id: String.to_atom("catalog_#{index}"),
        description: group.title,
        variations:
          for name <- group.icons do
            %Variation{id: String.to_atom(name), attributes: %{name: name}}
          end
      }
    end)
  end

  def variations do
    builtin_groups() ++
      [
        %VariationGroup{
          id: :accessibility,
          description: "装饰性图标和具有可访问名称的信息图标",
          variations: [
            %Variation{id: :decorative, attributes: %{name: "check", size: 32}},
            %Variation{
              id: :informative,
              attributes: %{name: "check", size: 32, label: "完成"}
            }
          ]
        },
        %VariationGroup{
          id: :sizes,
          description: "尺寸和颜色",
          variations:
            for size <- [16, 24, 40] do
              %Variation{
                id: String.to_atom("size_#{size}"),
                attributes: %{name: "star", size: size}
              }
            end ++
              [
                %Variation{
                  id: :danger_color,
                  attributes: %{name: "delete", size: 40, class: "ar-storybook-icon-danger"}
                }
              ]
        },
        %VariationGroup{
          id: :spin_and_stroke,
          description: "旋转动画与描边宽度",
          variations: [
            %Variation{id: :spin_loading, attributes: %{name: "loading", size: 40, spin: true}},
            %Variation{id: :spin_sync, attributes: %{name: "sync", size: 40, spin: true}},
            %Variation{
              id: :stroke_thin,
              attributes: %{name: "search", size: 40, stroke_width: 2}
            },
            %Variation{
              id: :stroke_default,
              attributes: %{name: "search", size: 40, stroke_width: 4}
            }
          ]
        },
        %VariationGroup{
          id: :rtl,
          description: "方向性图标在 RTL 中镜像",
          variations: [
            %Variation{id: :ltr_arrow, attributes: %{name: "arrow_left", size: 40, dir: "ltr"}},
            %Variation{id: :rtl_arrow, attributes: %{name: "arrow_left", size: 40, dir: "rtl"}}
          ]
        },
        %VariationGroup{
          id: :custom,
          description: "自定义 SVG 和外部 symbol",
          variations: [
            %Variation{
              id: :custom_svg,
              attributes: %{view_box: "0 0 48 48", size: 40, label: "自定义"},
              slots: [
                "<path d=\"M24 4 44 24 24 44 4 24Z\" fill=\"currentColor\" />"
              ]
            },
            %Variation{
              id: :symbol_definition,
              attributes: %{class: "ar-storybook-icon-definitions"},
              slots: [
                "<symbol id=\"ar-storybook-check\" viewBox=\"0 0 48 48\"><path d=\"M41.6776 11.0503 19.0502 33.6777 6.32227 20.9498\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"4\" /></symbol>"
              ]
            },
            %Variation{
              id: :external_symbol,
              attributes: %{href: "#ar-storybook-check", size: 40, label: "外部图标"}
            }
          ]
        }
      ]
  end
end
