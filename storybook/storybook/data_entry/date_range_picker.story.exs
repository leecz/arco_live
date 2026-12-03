defmodule ArcoLive.Storybook.DateRangePicker do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_date_range_picker/1
  def container, do: {:div, class: "ar-storybook-date-range-picker-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        description: "依次选择开始和结束日期，反向选择会自动排序",
        attributes: %{
          name: "date_range",
          label: "出行日期",
          value: ["2024-06-10", "2024-06-20"],
          hint: "选择完整日期范围后，点击确定触发 change 事件",
          allow_clear: true,
          default_open: true,
          on_change: "change"
        }
      },
      %Variation{
        id: :placeholder,
        attributes: %{
          name: "hotel_dates",
          label: "入住与退房",
          start_placeholder: "入住日期",
          end_placeholder: "退房日期",
          separator: "至"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.DateRangePicker.date_range_picker_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "date_range_#{size}",
                label: String.capitalize(size),
                value: ["2024-06-10", "2024-06-20"],
                size: size
              }
            }
          end
      },
      %VariationGroup{
        id: :statuses,
        description: "warning、error 和错误消息",
        variations: [
          %Variation{
            id: :warning,
            attributes: %{name: "warning", label: "Warning", status: "warning"}
          },
          %Variation{
            id: :error,
            attributes: %{name: "error", label: "Error", status: "error"}
          },
          %Variation{
            id: :error_message,
            attributes: %{
              name: "required_date_range",
              label: "Required date range",
              error: "请选择有效的日期范围",
              required: true
            }
          }
        ]
      },
      %Variation{
        id: :disabled,
        attributes: %{
          name: "disabled",
          label: "Disabled",
          value: ["2024-06-10", "2024-06-20"],
          disabled: true
        }
      },
      %Variation{
        id: :min_max,
        description: "仅允许 2024-06-10 至 2024-06-20",
        attributes: %{
          name: "bounded",
          label: "Bounded date range",
          value: ["2024-06-10", "2024-06-20"],
          min: "2024-06-10",
          max: "2024-06-20"
        }
      },
      %Variation{
        id: :rtl,
        description: "RTL 下仍使用中文，范围端点按逻辑方向圆角",
        attributes: %{
          name: "range_rtl",
          label: "出行日期",
          class: "ar-storybook-date-range-picker-rtl",
          value: ["2024-06-10", "2024-06-20"],
          dir: "rtl"
        }
      }
    ]
  end
end
