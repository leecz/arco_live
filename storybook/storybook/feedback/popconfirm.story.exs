defmodule ArcoLive.Storybook.Popconfirm do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_popconfirm/1
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def template do
    "<div style=\"padding: 80px 32px\"><.psb-variation/></div>"
  end

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          title: "Save changes?",
          content: "Your edits will be visible to all workspace members.",
          default_open: true,
          on_ok: "save",
          on_cancel: "cancel",
          on_open_change: "open"
        },
        slots: [trigger("Save changes", "primary")]
      },
      %VariationGroup{
        id: :placements,
        description: "十二种弹出方位",
        variations:
          for placement <- ArcoLive.Popconfirm.popconfirm_placements() do
            %Variation{
              id: String.to_atom(placement),
              attributes: %{title: "Confirm this action?", placement: placement},
              slots: [trigger(placement, "secondary")]
            }
          end
      },
      %Variation{
        id: :danger,
        attributes: %{
          title: "Delete this project?",
          content: "All project data will be permanently removed.",
          ok_text: "Delete",
          ok_status: "danger"
        },
        slots: [trigger("Delete project", "primary")]
      },
      %Variation{
        id: :loading,
        attributes: %{
          title: "Publishing changes",
          content: "The confirmation button stays open while loading.",
          ok_text: "Publish",
          ok_loading: true,
          close_on_ok: false
        },
        slots: [trigger("Publish", "primary")]
      },
      %Variation{
        id: :custom_icon,
        attributes: %{title: "Enable notifications?"},
        slots: [
          trigger("Enable", "secondary"),
          "<:icon><.ar_icon name=\"notification\" /></:icon>"
        ]
      },
      %Variation{
        id: :custom_footer,
        attributes: %{title: "Choose how to continue"},
        slots: [
          trigger("Custom actions", "secondary"),
          "<:footer><.ar_button size=\"mini\" variant=\"text\" label=\"Skip\" /><.ar_button size=\"mini\" variant=\"primary\" label=\"Continue\" /></:footer>"
        ]
      },
      %Variation{
        id: :disabled,
        attributes: %{title: "Unavailable", disabled: true},
        slots: [trigger("Disabled trigger", "secondary")]
      }
    ]
  end

  defp trigger(label, variant) do
    "<:trigger><.ar_button variant=\"#{variant}\" label=\"#{label}\" /></:trigger>"
  end
end
