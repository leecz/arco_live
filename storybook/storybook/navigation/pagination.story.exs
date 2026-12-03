defmodule ArcoLive.Storybook.Pagination do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_pagination/1
  def layout, do: :one_column
  def container, do: {:div, class: "ar-storybook-pagination-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          label: "Search results pages",
          total: 100,
          default_current: 2,
          on_change: "change"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.Pagination.pagination_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{label: "#{size} pagination", total: 50, size: size}
            }
          end
      },
      %Variation{
        id: :collapsed,
        description: "当前页两侧保留两个页码，省略按钮每次跳转五页",
        attributes: %{
          label: "Collapsed pages",
          total: 500,
          current: 25,
          on_change: "change"
        }
      },
      %Variation{
        id: :small_buffer,
        attributes: %{
          label: "Small buffer pagination",
          total: 200,
          current: 10,
          buffer_size: 1
        }
      },
      %Variation{
        id: :simple,
        description: "精简模式默认显示当前页输入框，按 Enter 或失焦跳转",
        attributes: %{
          label: "Simple pagination",
          total: 100,
          current: 3,
          simple: true,
          on_change: "change"
        }
      },
      %Variation{
        id: :simple_static,
        attributes: %{
          label: "Static simple pagination",
          total: 100,
          current: 3,
          simple: true,
          show_jumper: false
        }
      },
      %Variation{
        id: :total,
        attributes: %{
          label: "Pagination with total",
          total: 95,
          current: 10,
          show_total: true
        }
      },
      %Variation{
        id: :custom_total,
        attributes: %{label: "Pagination with range", total: 95, current: 10},
        slots: [
          """
          <:total_content :let={info}>显示 {info.start}-{info.end} 条，共 {info.total} 条</:total_content>
          """
        ]
      },
      %Variation{
        id: :page_size,
        description: "改变每页条数时发送 resize 和 change 事件，并默认回到第一页",
        attributes: %{
          label: "Adjustable page size",
          total: 200,
          current: 3,
          size_can_change: true,
          size_options: [10, 20, 50, 100],
          on_page_size_change: "resize",
          on_change: "change"
        }
      },
      %Variation{
        id: :keep_current,
        attributes: %{
          label: "Keep current pagination",
          total: 55,
          current: 6,
          size_can_change: true,
          size_options: [10, 20, 50],
          page_size_change_reset_current: false,
          on_page_size_change: "resize",
          on_change: "change"
        }
      },
      %Variation{
        id: :jumper,
        attributes: %{
          label: "Pagination with jumper",
          total: 500,
          current: 10,
          show_jumper: true,
          on_change: "change"
        }
      },
      %Variation{
        id: :all_options,
        attributes: %{
          label: "Full pagination",
          total: 500,
          current: 10,
          show_total: true,
          size_can_change: true,
          show_jumper: true,
          on_page_size_change: "resize",
          on_change: "change"
        }
      },
      %Variation{
        id: :show_more,
        attributes: %{label: "Pagination with more", total: 100, current: 8, show_more: true}
      },
      %Variation{
        id: :disabled,
        attributes: %{
          label: "Disabled pagination",
          total: 200,
          current: 3,
          disabled: true,
          show_total: true,
          size_can_change: true,
          show_jumper: true
        }
      },
      %Variation{
        id: :single_page,
        attributes: %{label: "Single page", total: 10}
      },
      %Variation{
        id: :hide_single_page,
        description: "只有一页时隐藏整个导航区域",
        attributes: %{label: "Hidden single page", total: 10, hide_on_single_page: true}
      },
      %Variation{
        id: :empty,
        attributes: %{label: "Empty pagination", total: 0, show_total: true, simple: true}
      }
    ]
  end
end
