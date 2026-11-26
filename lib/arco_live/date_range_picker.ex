defmodule ArcoLive.DateRangePicker do
  @moduledoc """
  Renders an inclusive date-range picker with two native form values and a calendar popup.

  `value` accepts `{start_date, end_date}` or a two-item list containing Date,
  DateTime, NaiveDateTime, or ISO 8601 date values. The shared date-picker hook
  stages range selection until confirmation and owns popup, navigation, and keyboard interaction.
  """

  use Phoenix.Component

  alias ArcoLive.DatePicker
  alias Phoenix.HTML.FormField

  @sizes DatePicker.date_picker_sizes()
  @statuses DatePicker.date_picker_statuses()

  def date_range_picker_sizes, do: @sizes
  def date_range_picker_statuses, do: @statuses

  attr(:id, :string, required: true, doc: "Unique root ID used by the hook and accessibility.")

  attr(:field, FormField,
    default: nil,
    doc: "A Phoenix form field used to derive picker assigns."
  )

  attr(:name, :string,
    default: nil,
    doc: "Native input name. Start and end values are submitted as `name[]`."
  )

  attr(:value, :any,
    default: nil,
    doc: "Selected `{start_date, end_date}` tuple or two-item list."
  )

  attr(:label, :string, default: nil, doc: "Visible label associated with the trigger.")

  attr(:start_placeholder, :string,
    default: "开始日期",
    doc: "Placeholder for the start-date field."
  )

  attr(:end_placeholder, :string,
    default: "结束日期",
    doc: "Placeholder for the end-date field."
  )

  attr(:separator, :string,
    default: "-",
    doc: "Visual separator between the start and end values."
  )

  attr(:hint, :string, default: nil, doc: "Persistent helper text linked to the trigger.")
  attr(:error, :string, default: nil, doc: "Error message displayed below the picker.")
  attr(:errors, :list, default: nil, doc: "Error messages, typically derived from a form field.")

  attr(:show_error_message, :boolean,
    default: true,
    doc: "Shows the first error message below the picker."
  )

  attr(:size, :string,
    values: @sizes,
    default: "default",
    doc: "Controls trigger height, padding, and text size."
  )

  attr(:status, :string,
    values: ["default" | @statuses],
    default: "default",
    doc: "Applies error or warning styling."
  )

  attr(:disabled, :boolean, default: false, doc: "Disables trigger and calendar interaction.")
  attr(:required, :boolean, default: false, doc: "Sets native required and trigger semantics.")

  attr(:show_required, :boolean,
    default: true,
    doc: "Shows a required indicator next to the label."
  )

  attr(:allow_clear, :boolean, default: false, doc: "Shows a button that clears both dates.")

  attr(:clear_label, :string,
    default: "清除日期",
    doc: "Accessible label for the clear button."
  )

  attr(:confirm_label, :string,
    default: "确定",
    doc: "Label for the button that commits the selected range and closes the calendar."
  )

  attr(:calendar_label, :string, default: "选择日期", doc: "Accessible calendar dialog label.")
  attr(:default_open, :boolean, default: false, doc: "Opens the calendar on initial mount.")
  attr(:min, :any, default: nil, doc: "Minimum selectable Date or ISO 8601 date.")
  attr(:max, :any, default: nil, doc: "Maximum selectable Date or ISO 8601 date.")

  attr(:start_of_week, :integer,
    default: 1,
    doc: "First weekday: 0 for Sunday, 1 for Monday, through 6."
  )

  attr(:locale, :string,
    default: "zh-CN",
    doc: "BCP 47 locale used for month and weekday names."
  )

  attr(:on_change, :string,
    default: nil,
    doc: "LiveView event with the confirmed `[start, end]` range or nil when cleared."
  )

  attr(:rest, :global, doc: "Additional attributes for the picker container.")

  def date_range_picker(assigns) do
    assigns
    |> assign(:mode, "range")
    |> assign(:placeholder, "请选择日期")
    |> assign(:range_start_placeholder, assigns.start_placeholder)
    |> assign(:range_end_placeholder, assigns.end_placeholder)
    |> assign(:range_separator, assigns.separator)
    |> assign(:confirm_label, assigns.confirm_label)
    |> DatePicker.render_date_picker()
  end
end
