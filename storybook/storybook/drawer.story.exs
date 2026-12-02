defmodule ArcoLive.Storybook.Drawer do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_drawer/1
  def container, do: {:iframe, style: "height: 480px"}
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          title: "Filters",
          default_open: false,
          on_open_change: "open",
          on_cancel: "cancel"
        },
        slots: [trigger(), content("Configure filters, sorting, and visible columns.")]
      },
      %VariationGroup{
        id: :placements,
        description: "top、right、bottom、left",
        variations:
          for placement <- ArcoLive.Drawer.drawer_placements() do
            %Variation{
              id: String.to_atom(placement),
              attributes: %{
                title: "#{String.capitalize(placement)} drawer",
                placement: placement,
                default_open: false,
                width: 320,
                height: 280
              },
              slots: [
                trigger(placement),
                content("This drawer opens from the #{placement} viewport edge.")
              ]
            }
          end
      },
      %Variation{
        id: :with_footer,
        attributes: %{
          title: "Apply settings",
          show_footer: true,
          default_open: false,
          ok_text: "Apply",
          cancel_text: "Reset",
          on_ok: "apply",
          on_cancel: "reset"
        },
        slots: [trigger(), content("The default footer contains reset and apply actions.")]
      },
      %Variation{
        id: :custom_footer,
        attributes: %{title: "Custom footer", default_open: false},
        slots: [
          trigger(),
          content("A custom button replaces the default actions."),
          "<:footer><.ar_button variant=\"primary\" label=\"Done\" /></:footer>"
        ]
      },
      %Variation{
        id: :loading,
        attributes: %{
          title: "Saving settings",
          show_footer: true,
          default_open: false,
          ok_loading: true,
          close_on_ok: false
        },
        slots: [trigger(), content("The apply button remains in its loading state.")]
      },
      %Variation{
        id: :no_mask,
        attributes: %{title: "Non-modal drawer", show_mask: false, default_open: false},
        slots: [
          trigger(),
          content("The page behind this drawer remains interactive and scrollable.")
        ]
      },
      %Variation{
        id: :title_icon,
        attributes: %{title: "Drawer with title icon", default_open: false},
        slots: [
          trigger(),
          content("A custom icon appears before the title."),
          "<:title_icon><.ar_icon name=\"settings\" /></:title_icon>"
        ]
      }
    ]
  end

  defp trigger(placement \\ '') do
    "<:trigger><.ar_button variant=\"primary\" label=\"Open #{placement} drawer\" /></:trigger>"
  end

  defp content(text) do
    "<p>#{text}</p>"
  end
end
