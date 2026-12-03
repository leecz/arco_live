defmodule ArcoLive.Storybook.Slider do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_slider/1
  def container, do: {:div, class: "ar-storybook-slider-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          name: "volume",
          label: "Volume",
          description: "Adjust playback volume",
          value: 70,
          suffix: "%"
        }
      },
      %Variation{
        id: :step_and_ticks,
        description: "step=10 并显示刻度",
        attributes: %{
          name: "step",
          label: "Step",
          step: 10,
          value: 40,
          show_ticks: true
        }
      },
      %Variation{
        id: :marks,
        description: "带文本标签的 marks",
        attributes: %{
          name: "marks",
          label: "Temperature",
          min: 0,
          max: 100,
          step: 5,
          value: 50,
          marks: %{0 => "0°C", 25 => "25°C", 50 => "50°C", 75 => "75°C", 100 => "100°C"}
        }
      },
      %Variation{
        id: :only_mark_value,
        description: "只能选择 marks 中的值",
        attributes: %{
          name: "only_mark",
          label: "Only marks",
          value: 50,
          only_mark_value: true,
          marks: %{0 => "Off", 50 => "Half", 100 => "Full"}
        }
      },
      %Variation{
        id: :persistent_tooltip,
        description: "始终显示 tooltip",
        attributes: %{
          name: "persistent_tooltip",
          label: "Tooltip",
          value: 65,
          tooltip_visible: true,
          suffix: "%"
        }
      },
      %Variation{
        id: :vertical,
        description: "纵向 Slider",
        attributes: %{
          name: "vertical",
          label: "Vertical",
          value: 60,
          vertical: true,
          tooltip_visible: true,
          marks: %{0 => "0", 50 => "50", 100 => "100"}
        }
      },
      %Variation{
        id: :reverse,
        description: "反向坐标轴",
        attributes: %{
          name: "reverse",
          label: "Reverse",
          value: 35,
          reverse: true,
          tooltip_visible: true
        }
      },
      %Variation{
        id: :disabled,
        attributes: %{
          name: "disabled",
          label: "Disabled",
          value: 45,
          disabled: true,
          marks: %{0 => "0", 50 => "50", 100 => "100"}
        }
      },
      %Variation{
        id: :liveview_event,
        attributes: %{
          name: "liveview",
          label: "LiveView change",
          value: 55,
          "phx-input": "change"
        }
      },
      %Variation{
        id: :rtl,
        attributes: %{
          name: "rtl",
          label: "الصوت",
          description: "اضبط مستوى الصوت",
          value: 65,
          dir: "rtl",
          tooltip_visible: true
        }
      }
    ]
  end
end
