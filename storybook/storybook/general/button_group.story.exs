defmodule ArcoLive.Storybook.ButtonGroup do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_button_group/1

  def imports do
    [{ArcoLive, [ar_button: 1, ar_icon: 1]}]
  end

  def variations do
    [
      %Variation{
        id: :primary,
        attributes: %{"aria-label": "发布操作"},
        slots: [
          """
          <.ar_button variant="primary">发布</.ar_button>
          <.ar_button variant="primary" icon_only aria-label="确认">
            <:icon><.ar_icon name="check" /></:icon>
          </.ar_button>
          """
        ]
      },
      %Variation{
        id: :round,
        attributes: %{"aria-label": "分页"},
        slots: [
          """
          <.ar_button variant="primary" shape="round">上一页</.ar_button>
          <.ar_button variant="primary" shape="round">下一页</.ar_button>
          """
        ]
      },
      %Variation{
        id: :outline_rtl,
        attributes: %{"aria-label": "إجراءات", dir: "rtl"},
        slots: [
          """
          <.ar_button variant="outline">حفظ</.ar_button>
          <.ar_button variant="outline" icon_only aria-label="تأكيد">
            <:icon><.ar_icon name="check" /></:icon>
          </.ar_button>
          """
        ]
      }
    ]
  end
end
