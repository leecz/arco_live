defmodule ArcoLive.Drawer do
  @moduledoc """
  Renders an accessible drawer using the native HTML `<dialog>` element.

  The shared dialog hook manages focus, Escape, backdrop dismissal, scroll locking,
  and controlled open state. Default actions use `ArcoLive.Button`.
  """

  use Phoenix.Component

  alias ArcoLive.Dialog

  @drawer_placements ~w(top right bottom left)

  def drawer_placements, do: @drawer_placements

  attr(:id, :string, required: true, doc: "Unique drawer ID used for title, body, and hook.")
  attr(:label, :string, default: "抽屉", doc: "Accessible name when no title is provided.")

  attr(:title, :string,
    default: nil,
    doc: "Visible drawer title. Title slot supports rich content."
  )

  attr(:open, :boolean,
    default: nil,
    doc: "Controlled open state. Nil uses `default_open` and local interaction."
  )

  attr(:default_open, :boolean,
    default: false,
    doc: "Opens the drawer on initial mount when uncontrolled."
  )

  attr(:closable, :boolean, default: true, doc: "Shows a close button.")
  attr(:close_on_esc, :boolean, default: true, doc: "Closes the drawer when Escape is pressed.")
  attr(:show_mask, :boolean, default: true, doc: "Shows the backdrop and makes the drawer modal.")
  attr(:close_on_mask_click, :boolean, default: true, doc: "Closes when the backdrop is clicked.")

  attr(:placement, :string,
    values: @drawer_placements,
    default: "right",
    doc: "Slides the drawer from the top, right, bottom, or left viewport edge."
  )

  attr(:width, :any, default: 250, doc: "Width for left/right drawers as pixels or a CSS size.")
  attr(:height, :any, default: 250, doc: "Height for top/bottom drawers as pixels or a CSS size.")

  attr(:show_footer, :boolean,
    default: false,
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
    doc: "Closes the drawer after the confirmation action."
  )

  attr(:on_ok, :string, default: nil, doc: "LiveView event emitted after confirmation.")
  attr(:on_cancel, :string, default: nil, doc: "LiveView event with the dismissal `reason`.")

  attr(:on_open_change, :string,
    default: nil,
    doc: "LiveView event with `open` after visibility changes."
  )

  attr(:rest, :global, doc: "Additional HTML attributes for the dialog element.")

  slot(:trigger,
    doc: "Trigger content outside the drawer. Receives data-part and data-dialog attributes."
  )

  slot(:title_slot, doc: "Rich title content used instead of the title attribute.")
  slot(:title_icon, doc: "Icon displayed before the title.")
  slot(:close_icon, doc: "Custom icon for the close button.")
  slot(:inner_block, required: true, doc: "Main drawer content.")
  slot(:footer, doc: "Custom footer replacing the default actions.")

  def drawer(assigns) do
    {class, rest} = Map.pop(assigns.rest, :class)
    {custom_style, rest} = Map.pop(rest, :style)
    open = if is_nil(assigns.open), do: assigns.default_open, else: assigns.open

    style =
      [
        "--ar-drawer-width: #{Dialog.css_size(assigns.width)}",
        "--ar-drawer-height: #{Dialog.css_size(assigns.height)}",
        custom_style
      ]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(";")

    dialog_assigns =
      assigns
      |> Map.merge(%{
        class: ["ar-drawer", class],
        style: style,
        rest: rest,
        kind: "drawer",
        open: open,
        align_center: false,
        fullscreen: false,
        simple: false,
        title_slot: assigns.title_slot
      })

    Dialog.dialog(dialog_assigns)
  end
end
