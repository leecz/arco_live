defmodule ArcoLive.Storybook.Modal do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_modal/1
  def container, do: {:iframe, style: "height: 480px"}
  def imports, do: [{ArcoLive, [ar_button: 1, ar_icon: 1]}]

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          title: "Edit profile",
          default_open: false,
          on_ok: "save",
          on_cancel: "cancel",
          on_open_change: "open"
        },
        slots: [trigger(), content("Edit your name, email, and notification preferences.")]
      },
      %Variation{
        id: :simple,
        attributes: %{title: "Simple confirmation", simple: true, default_open: true},
        slots: [trigger(), content("Continue with this action?")]
      },
      %Variation{
        id: :fullscreen,
        attributes: %{title: "Fullscreen editor", fullscreen: true, default_open: true},
        slots: [trigger(), content("Full viewport content and editing tools.")]
      },
      %Variation{
        id: :not_centered,
        attributes: %{title: "Top positioned modal", align_center: false, default_open: true},
        slots: [trigger(), content("This modal opens 100px below the viewport top.")]
      },
      %Variation{
        id: :custom_footer,
        attributes: %{title: "Custom actions", default_open: true},
        slots: [
          trigger(),
          content("The default confirmation and cancel buttons are replaced."),
          "<:footer><.ar_button variant=\"text\" label=\"Skip\" /><.ar_button variant=\"primary\" label=\"Continue\" /></:footer>"
        ]
      },
      %Variation{
        id: :title_icon,
        attributes: %{title: "Dialog with title icon", default_open: true},
        slots: [
          trigger(),
          content("A custom icon is rendered before the title."),
          "<:title_icon><.ar_icon name=\"info_circle\" /></:title_icon>"
        ]
      },
      %Variation{
        id: :loading,
        attributes: %{
          title: "Saving changes",
          default_open: true,
          ok_loading: true,
          close_on_ok: false
        },
        slots: [
          trigger(),
          content("The confirmation button is loading and does not close the dialog.")
        ]
      },
      %Variation{
        id: :no_mask,
        attributes: %{title: "Non-modal dialog", show_mask: false, default_open: true},
        slots: [
          trigger(),
          content("The page behind this dialog remains interactive and scrollable.")
        ]
      },
      %Variation{
        id: :no_footer,
        attributes: %{title: "Content only", show_footer: false, default_open: true},
        slots: [trigger(), content("No footer actions are rendered.")]
      }
    ]
  end

  defp trigger do
    "<:trigger><.ar_button variant=\"primary\" label=\"Open modal\" /></:trigger>"
  end

  defp content(text) do
    "<p>#{text}</p>"
  end
end
