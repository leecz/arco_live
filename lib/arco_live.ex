defmodule ArcoLive do
  @moduledoc """
  Arco Design inspired function components for Phoenix LiveView.

  Add `use ArcoLive` to a LiveView or component module to import all public
  components with the `ar_` prefix. Components can also be called through their
  implementation modules when needed.
  """

  @doc "Renders a button with `<.ar_button>`."
  def ar_button(assigns), do: ArcoLive.Button.button(assigns)

  @doc "Renders an icon with `<.ar_icon>`."
  def ar_icon(assigns), do: ArcoLive.Icon.icon(assigns)

  @doc "Renders an image with loading and preview states using `<.ar_image>`."
  def ar_image(assigns), do: ArcoLive.Image.image(assigns)

  @doc "Renders an image, text, or icon avatar with `<.ar_avatar>`."
  def ar_avatar(assigns), do: ArcoLive.Avatar.avatar(assigns)

  @doc "Renders a stacked avatar group with `<.ar_avatar_group>`."
  def ar_avatar_group(assigns), do: ArcoLive.Avatar.avatar_group(assigns)

  @doc "Renders a semantic content card with `<.ar_card>`."
  def ar_card(assigns), do: ArcoLive.Card.card(assigns)

  @doc "Renders card meta content with `<.ar_card_meta>`."
  def ar_card_meta(assigns), do: ArcoLive.Card.card_meta(assigns)

  @doc "Renders a segmented card grid region with `<.ar_card_grid>`."
  def ar_card_grid(assigns), do: ArcoLive.Card.card_grid(assigns)

  @doc "Renders a button group with `<.ar_button_group>`."
  def ar_button_group(assigns), do: ArcoLive.ButtonGroup.button_group(assigns)

  @doc "Renders a layout container with `<.ar_space>`."
  def ar_space(assigns), do: ArcoLive.Space.space(assigns)

  @doc "Renders a data table with `<.ar_table>`."
  def ar_table(assigns), do: ArcoLive.Table.table(assigns)

  @doc "Renders a single-line input with `<.ar_input>`."
  def ar_input(assigns), do: ArcoLive.Input.input(assigns)

  @doc "Renders a text input with suggestions using `<.ar_auto_complete>`."
  def ar_auto_complete(assigns), do: ArcoLive.AutoComplete.auto_complete(assigns)

  @doc "Renders a textarea with mention suggestions using `<.ar_mentions>`."
  def ar_mentions(assigns), do: ArcoLive.Mentions.mentions(assigns)

  @doc "Renders a segmented verification code input with `<.ar_verification_code>`."
  def ar_verification_code(assigns), do: ArcoLive.VerificationCode.verification_code(assigns)

  @doc "Renders a numeric input with `<.ar_input_number>`."
  def ar_input_number(assigns), do: ArcoLive.InputNumber.input_number(assigns)

  @doc "Renders a multi-value tag input with `<.ar_input_tag>`."
  def ar_input_tag(assigns), do: ArcoLive.InputTag.input_tag(assigns)

  @doc "Renders a checkbox with `<.ar_checkbox>`."
  def ar_checkbox(assigns), do: ArcoLive.Checkbox.checkbox(assigns)

  @doc "Renders a color picker with `<.ar_color_picker>`."
  def ar_color_picker(assigns), do: ArcoLive.ColorPicker.color_picker(assigns)

  @doc "Renders a checkbox group with `<.ar_checkbox_group>`."
  def ar_checkbox_group(assigns), do: ArcoLive.Checkbox.checkbox_group(assigns)

  @doc "Renders a select dropdown with `<.ar_select>`."
  def ar_select(assigns), do: ArcoLive.Select.select(assigns)

  @doc "Renders a radio input with `<.ar_radio>`."
  def ar_radio(assigns), do: ArcoLive.Radio.radio(assigns)

  @doc "Renders a radio group with `<.ar_radio_group>`."
  def ar_radio_group(assigns), do: ArcoLive.Radio.radio_group(assigns)

  @doc "Renders a switch with `<.ar_switch>`."
  def ar_switch(assigns), do: ArcoLive.Switch.switch(assigns)

  @doc "Renders a range slider with `<.ar_slider>`."
  def ar_slider(assigns), do: ArcoLive.Slider.slider(assigns)

  @doc "Renders a Phoenix form with `<.ar_form>`."
  def ar_form(assigns), do: ArcoLive.Form.form(assigns)

  @doc "Renders a form field wrapper with `<.ar_form_item>`."
  def ar_form_item(assigns), do: ArcoLive.Form.form_item(assigns)

  @doc "Renders a date picker with `<.ar_date_picker>`."
  def ar_date_picker(assigns), do: ArcoLive.DatePicker.date_picker(assigns)

  @doc "Renders a time picker with `<.ar_time_picker>`."
  def ar_time_picker(assigns), do: ArcoLive.TimePicker.time_picker(assigns)

  @doc "Renders a date range picker with `<.ar_date_range_picker>`."
  def ar_date_range_picker(assigns), do: ArcoLive.DateRangePicker.date_range_picker(assigns)

  @doc "Renders a tree with `<.ar_tree>`."
  def ar_tree(assigns), do: ArcoLive.Tree.tree(assigns)

  @doc "Renders a tree select with `<.ar_tree_select>`."
  def ar_tree_select(assigns), do: ArcoLive.TreeSelect.tree_select(assigns)

  @doc "Renders a tag with `<.ar_tag>`."
  def ar_tag(assigns), do: ArcoLive.Tag.tag(assigns)

  @doc "Renders tabs with `<.ar_tabs>`."
  def ar_tabs(assigns), do: ArcoLive.Tabs.tabs(assigns)

  @doc "Renders pagination with `<.ar_pagination>`."
  def ar_pagination(assigns), do: ArcoLive.Pagination.pagination(assigns)

  @doc "Renders a menu with `<.ar_menu>`."
  def ar_menu(assigns), do: ArcoLive.Menu.menu(assigns)

  @doc "Renders a breadcrumb trail with `<.ar_breadcrumb>`."
  def ar_breadcrumb(assigns), do: ArcoLive.Breadcrumb.breadcrumb(assigns)

  @doc "Renders a dropdown menu with `<.ar_dropdown>`."
  def ar_dropdown(assigns), do: ArcoLive.Dropdown.dropdown(assigns)

  @doc "Renders a modal dialog with `<.ar_modal>`."
  def ar_modal(assigns), do: ArcoLive.Modal.modal(assigns)

  @doc "Renders a drawer with `<.ar_drawer>`."
  def ar_drawer(assigns), do: ArcoLive.Drawer.drawer(assigns)

  @doc "Renders a tooltip with `<.ar_tooltip>`."
  def ar_tooltip(assigns), do: ArcoLive.Tooltip.tooltip(assigns)

  @doc "Renders an inline alert with `<.ar_alert>`."
  def ar_alert(assigns), do: ArcoLive.Alert.alert(assigns)

  @doc "Renders a transient message with `<.ar_message>`."
  def ar_message(assigns), do: ArcoLive.Message.message(assigns)

  @doc "Renders a rich notification with `<.ar_notification>`."
  def ar_notification(assigns), do: ArcoLive.Notification.notification(assigns)

  @doc "Renders a confirmation popover with `<.ar_popconfirm>`."
  def ar_popconfirm(assigns), do: ArcoLive.Popconfirm.popconfirm(assigns)

  @doc "Renders a formatted statistic with `<.ar_statistic>`."
  def ar_statistic(assigns), do: ArcoLive.Statistic.statistic(assigns)

  @doc "Renders a LiveView file upload with `<.ar_upload>`."
  def ar_upload(assigns), do: ArcoLive.Upload.upload(assigns)

  @doc false
  def __components__ do
    %{
      ar_button: ArcoLive.Button.__components__().button,
      ar_icon: ArcoLive.Icon.__components__().icon,
      ar_image: ArcoLive.Image.__components__().image,
      ar_avatar: ArcoLive.Avatar.__components__().avatar,
      ar_avatar_group: ArcoLive.Avatar.__components__().avatar_group,
      ar_card: ArcoLive.Card.__components__().card,
      ar_card_meta: ArcoLive.Card.__components__().card_meta,
      ar_card_grid: ArcoLive.Card.__components__().card_grid,
      ar_button_group: ArcoLive.ButtonGroup.__components__().button_group,
      ar_space: ArcoLive.Space.__components__().space,
      ar_table: ArcoLive.Table.__components__().table,
      ar_input: ArcoLive.Input.__components__().input,
      ar_auto_complete: ArcoLive.AutoComplete.__components__().auto_complete,
      ar_mentions: ArcoLive.Mentions.__components__().mentions,
      ar_verification_code: ArcoLive.VerificationCode.__components__().verification_code,
      ar_input_number: ArcoLive.InputNumber.__components__().input_number,
      ar_input_tag: ArcoLive.InputTag.__components__().input_tag,
      ar_checkbox: ArcoLive.Checkbox.__components__().checkbox,
      ar_color_picker: ArcoLive.ColorPicker.__components__().color_picker,
      ar_checkbox_group: ArcoLive.Checkbox.__components__().checkbox_group,
      ar_select: ArcoLive.Select.__components__().select,
      ar_radio: ArcoLive.Radio.__components__().radio,
      ar_radio_group: ArcoLive.Radio.__components__().radio_group,
      ar_switch: ArcoLive.Switch.__components__().switch,
      ar_slider: ArcoLive.Slider.__components__().slider,
      ar_form: ArcoLive.Form.__components__().form,
      ar_form_item: ArcoLive.Form.__components__().form_item,
      ar_date_picker: ArcoLive.DatePicker.__components__().date_picker,
      ar_time_picker: ArcoLive.TimePicker.__components__().time_picker,
      ar_date_range_picker: ArcoLive.DateRangePicker.__components__().date_range_picker,
      ar_tree: ArcoLive.Tree.__components__().tree,
      ar_tree_select: ArcoLive.TreeSelect.__components__().tree_select,
      ar_tag: ArcoLive.Tag.__components__().tag,
      ar_tabs: ArcoLive.Tabs.__components__().tabs,
      ar_pagination: ArcoLive.Pagination.__components__().pagination,
      ar_menu: ArcoLive.Menu.__components__().menu,
      ar_breadcrumb: ArcoLive.Breadcrumb.__components__().breadcrumb,
      ar_dropdown: ArcoLive.Dropdown.__components__().dropdown,
      ar_modal: ArcoLive.Modal.__components__().modal,
      ar_drawer: ArcoLive.Drawer.__components__().drawer,
      ar_tooltip: ArcoLive.Tooltip.__components__().tooltip,
      ar_alert: ArcoLive.Alert.__components__().alert,
      ar_message: ArcoLive.Message.__components__().message,
      ar_notification: ArcoLive.Notification.__components__().notification,
      ar_popconfirm: ArcoLive.Popconfirm.__components__().popconfirm,
      ar_statistic: ArcoLive.Statistic.__components__().statistic,
      ar_upload: ArcoLive.Upload.__components__().upload
    }
  end

  defmacro __using__(_opts) do
    quote do
      import ArcoLive,
        only: [
          ar_button: 1,
          ar_icon: 1,
          ar_image: 1,
          ar_avatar: 1,
          ar_avatar_group: 1,
          ar_card: 1,
          ar_card_meta: 1,
          ar_card_grid: 1,
          ar_button_group: 1,
          ar_space: 1,
          ar_table: 1,
          ar_input: 1,
          ar_auto_complete: 1,
          ar_mentions: 1,
          ar_verification_code: 1,
          ar_input_number: 1,
          ar_input_tag: 1,
          ar_checkbox: 1,
          ar_color_picker: 1,
          ar_checkbox_group: 1,
          ar_select: 1,
          ar_radio: 1,
          ar_radio_group: 1,
          ar_switch: 1,
          ar_slider: 1,
          ar_form: 1,
          ar_form_item: 1,
          ar_date_picker: 1,
          ar_time_picker: 1,
          ar_date_range_picker: 1,
          ar_tree: 1,
          ar_tree_select: 1,
          ar_tag: 1,
          ar_tabs: 1,
          ar_pagination: 1,
          ar_menu: 1,
          ar_breadcrumb: 1,
          ar_dropdown: 1,
          ar_modal: 1,
          ar_drawer: 1,
          ar_tooltip: 1,
          ar_alert: 1,
          ar_message: 1,
          ar_notification: 1,
          ar_popconfirm: 1,
          ar_statistic: 1,
          ar_upload: 1
        ]
    end
  end
end
