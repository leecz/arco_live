defmodule ArcoLive.Modal do
  @moduledoc """
  Renders an accessible modal dialog using the native HTML `<dialog>` element.

  The shared dialog hook manages modal focus, Escape, backdrop dismissal, scroll locking,
  and controlled open state. Default actions use `ArcoLive.Button`.
  """

  use Phoenix.Component

  alias ArcoLive.Dialog

  attr(:id, :string, required: true, doc: "Unique dialog ID used for title, body, and hook.")
  attr(:label, :string, default: "对话框", doc: "Accessible name when no title is provided.")

  attr(:title, :string,
    default: nil,
    doc: "Visible dialog title. Title slot supports rich content."
  )

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled open state. Nil uses `default_open` and local interaction."
  )

  attr(:default_open, :boolean,
    default: false,
    doc: "Opens the modal on initial mount when uncontrolled."
  )

  attr(:closable, :boolean,
    default: nil,
    doc: "Shows a close button. Defaults to false in simple mode."
  )

  attr(:close_on_esc, :boolean, default: true, doc: "Closes the modal when Escape is pressed.")
  attr(:show_mask, :boolean, default: true, doc: "Shows the backdrop and makes the dialog modal.")
  attr(:close_on_mask_click, :boolean, default: true, doc: "Closes when the backdrop is clicked.")

  attr(:width, :any,
    default: 520,
    doc: "Dialog width as pixels or a CSS size. Ignored in fullscreen mode."
  )

  attr(:fullscreen, :boolean, default: false, doc: "Expands the dialog to the full viewport.")

  attr(:align_center, :boolean,
    default: true,
    doc: "Centers the dialog vertically and horizontally."
  )

  attr(:simple, :boolean,
    default: false,
    doc: "Removes header/footer dividers and centers default actions."
  )

  attr(:show_footer, :boolean,
    default: true,
    doc: "Shows default actions when no custom footer is provided."
  )

  attr(:show_ok, :boolean, default: true, doc: "Shows the default confirmation button.")
  attr(:show_cancel, :boolean, default: true, doc: "Shows the default cancel button.")
  attr(:ok_text, :string, default: "确定", doc: "Text for the confirmation button.")
  attr(:cancel_text, :string, default: "取消", doc: "Text for the cancel button.")

  attr(:ok_loading, :boolean,
    default: false,
    doc: "Shows a loading state on the confirmation button."
  )

  attr(:close_on_ok, :boolean,
    default: true,
    doc: "Closes the modal after the confirmation action."
  )

  attr(:on_ok, :string, default: nil, doc: "LiveView event emitted after confirmation.")
  attr(:on_cancel, :string, default: nil, doc: "LiveView event with the dismissal `reason`.")

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the dialog element.")

  slot(:trigger,
    doc: "Trigger content outside the dialog. Receives data-part and data-dialog attributes."
  )

  slot(:title_slot, doc: "Rich title content used instead of the title attribute.")
  slot(:title_icon, doc: "Icon displayed before the title.")
  slot(:close_icon, doc: "Custom icon for the close button.")
  slot(:inner_block, required: true, doc: "Main dialog content.")
  slot(:footer, doc: "Custom footer replacing the default actions.")

  def modal(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open
    closable = if is_nil(assigns.closable), do: !assigns.simple, else: assigns.closable
    width = if assigns.fullscreen, do: "100vw", else: Dialog.css_size(assigns.width)

    style =
      ["--ar-modal-width: #{width}", custom_style]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    dialog_assigns =
      assigns
      |> Map.merge(%{
        class: ["ar-modal", class],
        style: style,
        rest: rest,
        kind: "modal",
        placement: nil,
        open: open,
        closable: closable,
        title_slot: assigns.title_slot
      })

    Dialog.dialog(dialog_assigns)
  end
end
