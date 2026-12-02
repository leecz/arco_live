defmodule ArcoLive.Storybook.Statistic do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_statistic/1
  def container, do: {:div, class: "ar-storybook-statistic-catalog"}
  def imports, do: [{ArcoLive, [ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{title: "Active users", value: 1892}
      },
      %Variation{
        id: :precision,
        attributes: %{
          title: "Conversion rate",
          value: 86.356,
          precision: 2,
          suffix: "%"
        }
      },
      %Variation{
        id: :group_separator,
        attributes: %{
          title: "Total revenue",
          value: 1_289_360,
          group_separator: true,
          prefix: "¥"
        }
      },
      %Variation{
        id: :prefix_suffix,
        attributes: %{
          title: "Weekly growth",
          value: 12.8,
          precision: 1,
          suffix: "%"
        },
        slots: ["<:prefix_slot><.ar_icon name=\"arrow_up\" /></:prefix_slot>"]
      },
      %Variation{
        id: :extra,
        attributes: %{
          title: "New customers",
          value: 328,
          extra: "42 more than last week"
        }
      },
      %Variation{
        id: :count_up,
        description: "数字在 2 秒内滚动到最终值",
        attributes: %{
          title: "Total downloads",
          value: 98650,
          group_separator: true,
          count_up: true,
          count_from: 0.0,
          count_duration: 2000
        }
      },
      %Variation{
        id: :negative,
        attributes: %{
          title: "Balance change",
          value: -1280.5,
          precision: 2,
          group_separator: true,
          prefix: "¥"
        }
      },
      %Variation{
        id: :text,
        attributes: %{title: "Deployment status", value: "In progress"}
      },
      %Variation{
        id: :loading,
        attributes: %{title: "Active users", loading: true}
      },
      %Variation{
        id: :custom_value_style,
        attributes: %{
          title: "Success rate",
          value: 99.95,
          precision: 2,
          suffix: "%",
          value_style: "color: var(--ar-color-success)",
          decimal_style: "font-size: 20px"
        }
      }
    ]
  end
end
