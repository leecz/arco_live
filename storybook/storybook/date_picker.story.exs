defmodule ArcoLive.Storybook.DatePicker do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_date_picker/1
  def container, do: {:div, class: "ar-storybook-date-picker-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "birthday",
          label: "Birthday",
          value: ~D[2024-06-15],
          hint: "Choose a date",
          allow_clear: true,
          on_change: "change"
        }
      },
      %Variation{
        id: :placeholder,
        attributes: %{name: "appointment", label: "Appointment", placeholder: "Pick a day"}
      },
      %VariationGroup{
        id: :modes,
        description: "日期、周、月、季度和年份选择",
        variations:
          for mode <- ArcoLive.DatePicker.date_picker_modes() do
            %Variation{
              id: String.to_atom(mode),
              attributes: %{
                name: "mode_#{mode}",
                label: String.capitalize(mode),
                mode: mode,
                value: "2024-06-15"
              }
            }
          end
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.DatePicker.date_picker_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "date_#{size}",
                label: String.capitalize(size),
                value: "2024-06-15",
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
              name: "required_date",
              label: "Required date",
              error: "Select a valid date",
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
          value: "2024-06-15",
          disabled: true
        }
      },
      %Variation{
        id: :min_max,
        description: "仅允许 2024-06-10 至 2024-06-20",
        attributes: %{
          name: "bounded",
          label: "Bounded date",
          value: "2024-06-15",
          min: "2024-06-10",
          max: "2024-06-20"
        }
      },
      %Variation{
        id: :default_open,
        description: "初始展开日历",
        attributes: %{
          name: "open",
          label: "Initially open",
          value: "2024-06-15",
          default_open: true
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          label: "تاريخ الميلاد",
          value: "2024-06-15",
          locale: "ar",
          dir: "rtl"
        }
      }
    ]
  end
end
