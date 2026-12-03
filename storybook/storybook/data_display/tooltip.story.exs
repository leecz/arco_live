defmodule ArcoLive.Storybook.Tooltip do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_tooltip/1
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def template do
    "<div style=\"padding: 64px 32px\"><.psb-variation/></div>"
  end

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          content: "Save your changes",
          default_open: true,
          on_open_change: "open"
        },
        slots: [trigger("Hover or focus me")]
      },
      %VariationGroup{
        id: :placements,
        description: "top、tl、tr、bottom、bl、br、left、lt、lb、right、rt、rb",
        variations:
          for placement <- ArcoLive.Tooltip.tooltip_placements() do
            %Variation{
              id: String.to_atom(placement),
              attributes: %{content: "Placement: #{placement}", placement: placement},
              slots: [trigger(placement)]
            }
          end
      },
      %VariationGroup{
        id: :triggers,
        description: "hover、click、focus",
        variations:
          for mode <- ArcoLive.Tooltip.tooltip_triggers() do
            %Variation{
              id: String.to_atom(mode),
              attributes: %{content: "Opened by #{mode}", trigger: mode},
              slots: [trigger(mode)]
            }
          end
      },
      %Variation{
        id: :mini,
        attributes: %{content: "Compact tooltip", mini: true},
        slots: [trigger("Mini tooltip")]
      },
      %Variation{
        id: :custom_color,
        attributes: %{content: "Custom purple background", color: "#722ED1"},
        slots: [trigger("Custom color")]
      },
      %Variation{
        id: :rich_content,
        attributes: %{},
        slots: [
          trigger("Rich content"),
          "<strong>Keyboard shortcut</strong><br><span>Use ⌘ S to save this document.</span>"
        ]
      },
      %Variation{
        id: :icon_button,
        attributes: %{content: "More information"},
        slots: [
          "<:trigger_content><.ar_button variant=\"text\" icon_only aria-label=\"More information\"><:icon><.ar_icon name=\"info_circle\" /></:icon></.ar_button></:trigger>"
        ]
      },
      %Variation{
        id: :delays,
        attributes: %{content: "Opens after 500ms", open_delay: 500, close_delay: 300},
        slots: [trigger("Delayed tooltip")]
      },
      %Variation{
        id: :disabled,
        attributes: %{content: "This tooltip is disabled", disabled: true},
        slots: [trigger("Disabled tooltip")]
      }
    ]
  end

  defp trigger(label) do
    "<:trigger_content><.ar_button label=\"#{label}\" /></:trigger>"
  end
end
