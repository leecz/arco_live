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

  @doc "Renders a button group with `<.ar_button_group>`."
  def ar_button_group(assigns), do: ArcoLive.ButtonGroup.button_group(assigns)

  @doc "Renders a layout container with `<.ar_space>`."
  def ar_space(assigns), do: ArcoLive.Space.space(assigns)

  @doc "Renders a data table with `<.ar_table>`."
  def ar_table(assigns), do: ArcoLive.Table.table(assigns)

  @doc "Renders a single-line input with `<.ar_input>`."
  def ar_input(assigns), do: ArcoLive.Input.input(assigns)

  @doc "Renders a checkbox with `<.ar_checkbox>`."
  def ar_checkbox(assigns), do: ArcoLive.Checkbox.checkbox(assigns)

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

  @doc false
  def __components__ do
    %{
      ar_button: ArcoLive.Button.__components__().button,
      ar_icon: ArcoLive.Icon.__components__().icon,
      ar_button_group: ArcoLive.ButtonGroup.__components__().button_group,
      ar_space: ArcoLive.Space.__components__().space,
      ar_table: ArcoLive.Table.__components__().table,
      ar_input: ArcoLive.Input.__components__().input,
      ar_checkbox: ArcoLive.Checkbox.__components__().checkbox,
      ar_checkbox_group: ArcoLive.Checkbox.__components__().checkbox_group,
      ar_select: ArcoLive.Select.__components__().select,
      ar_radio: ArcoLive.Radio.__components__().radio,
      ar_radio_group: ArcoLive.Radio.__components__().radio_group,
      ar_switch: ArcoLive.Switch.__components__().switch,
      ar_slider: ArcoLive.Slider.__components__().slider,
      ar_form: ArcoLive.Form.__components__().form,
      ar_form_item: ArcoLive.Form.__components__().form_item,
      ar_date_picker: ArcoLive.DatePicker.__components__().date_picker,
      ar_date_range_picker: ArcoLive.DateRangePicker.__components__().date_range_picker,
      ar_tree: ArcoLive.Tree.__components__().tree,
      ar_tree_select: ArcoLive.TreeSelect.__components__().tree_select,
      ar_tag: ArcoLive.Tag.__components__().tag,
      ar_tabs: ArcoLive.Tabs.__components__().tabs,
      ar_pagination: ArcoLive.Pagination.__components__().pagination
    }
  end

  defmacro __using__(_opts) do
    quote do
      import ArcoLive,
        only: [
          ar_button: 1,
          ar_icon: 1,
          ar_button_group: 1,
          ar_space: 1,
          ar_table: 1,
          ar_input: 1,
          ar_checkbox: 1,
          ar_checkbox_group: 1,
          ar_select: 1,
          ar_radio: 1,
          ar_radio_group: 1,
          ar_switch: 1,
          ar_slider: 1,
          ar_form: 1,
          ar_form_item: 1,
          ar_date_picker: 1,
          ar_date_range_picker: 1,
          ar_tree: 1,
          ar_tree_select: 1,
          ar_tag: 1,
          ar_tabs: 1,
          ar_pagination: 1
        ]
    end
  end
end
