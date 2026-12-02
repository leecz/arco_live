defmodule ArcoLive.Storybook.TimePicker do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_time_picker/1
  def container, do: {:iframe, style: "height: 420px"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "appointment",
          label: "Appointment time",
          value: "09:30:15",
          allow_clear: true,
          default_open: true,
          on_change: "change"
        }
      },
      %Variation{
        id: :without_seconds,
        attributes: %{
          name: "meeting",
          label: "Without seconds",
          value: "14:30",
          show_seconds: false
        }
      },
      %Variation{
        id: :twelve_hours,
        attributes: %{
          name: "twelve_hours",
          label: "12-hour format",
          value: "14:30:00",
          use_12_hours: true,
          default_open: true
        }
      },
      %VariationGroup{
        id: :steps,
        description: "时、分、秒步长",
        variations: [
          %Variation{
            id: :hours,
            attributes: %{
              name: "hour_step",
              label: "Every 2 hours",
              hour_step: 2,
              default_open: true
            }
          },
          %Variation{
            id: :minutes,
            attributes: %{
              name: "minute_step",
              label: "Every 15 minutes",
              minute_step: 15,
              show_seconds: false,
              default_open: true
            }
          },
          %Variation{
            id: :seconds,
            attributes: %{
              name: "second_step",
              label: "Every 15 seconds",
              second_step: 15,
              default_open: true
            }
          }
        ]
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.TimePicker.time_picker_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                name: "time_#{size}",
                label: String.capitalize(size),
                value: "09:30:00",
                size: size
              }
            }
          end
      },
      %Variation{
        id: :range,
        description: "仅允许 09:00 至 17:00",
        attributes: %{
          name: "working_time",
          label: "Working hours",
          value: "12:00:00",
          min: "09:00:00",
          max: "17:00:00",
          default_open: true
        }
      },
      %VariationGroup{
        id: :states,
        variations: [
          %Variation{
            id: :disabled,
            attributes: %{name: "disabled", label: "Disabled", value: "09:30:00", disabled: true}
          },
          %Variation{
            id: :warning,
            attributes: %{name: "warning", label: "Warning", status: "warning"}
          },
          %Variation{
            id: :error,
            attributes: %{
              name: "required_time",
              label: "Required time",
              required: true,
              error: "Select a valid time."
            }
          }
        ]
      },
      %Variation{
        id: :extra,
        attributes: %{name: "extra", label: "Custom footer", value: "09:30:00"},
        slots: ["<:extra>All times use the local timezone.</:extra>"]
      }
    ]
  end
end
