defmodule ArcoLive.DateRangePickerTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.DateRangePicker
  alias Phoenix.HTML.FormField

  test "renders an inclusive, sorted range with native start and end values" do
    html =
      render_component(&DateRangePicker.date_range_picker/1,
        id: "booking",
        name: "booking",
        value: {"2024-06-20", "2024-06-10"},
        required: true,
        allow_clear: true
      )

    assert html =~ ~s(class="ar-date-picker ar-date-range-picker")
    assert html =~ ~s(data-mode="range")
    assert html =~ ~s(data-value="2024-06-10,2024-06-20")
    assert html =~ ~r/data-part="confirm"[^>]*>\s*确定\s*</
    assert html =~ ~r/data-part="range-value-start"[^>]*>\s*2024-06-10\s*</
    assert html =~ ~r/data-part="range-value-end"[^>]*>\s*2024-06-20\s*</
    assert Enum.count(Regex.scan(~r/data-part="panel"/, html)) == 2
    assert Enum.count(Regex.scan(~r/data-part="day"/, html)) == 84
    assert html =~ "2024年6月"
    assert html =~ "2024年7月"
    assert Enum.count(Regex.scan(~r/name="booking\[\]"/, html)) == 2
    assert html =~ ~r/id="booking-input-start"[^>]*value="2024-06-10"/
    assert html =~ ~r/id="booking-input-end"[^>]*value="2024-06-20"/
    assert Enum.count(Regex.scan(~r/data-in-range/, html)) == 11
    assert Enum.count(Regex.scan(~r/data-range-start/, html)) == 1
    assert Enum.count(Regex.scan(~r/data-range-end/, html)) == 1
    assert Enum.count(Regex.scan(~r/data-selected/, html)) == 2
    assert Enum.count(Regex.scan(~r/<input[^>]*required/, html)) == 2
    refute html =~ ~r/data-part="clear"[^>]*hidden/
  end

  test "renders Chinese placeholders and supports custom range labels" do
    html =
      render_component(&DateRangePicker.date_range_picker/1,
        id: "booking",
        name: "booking[]",
        allow_clear: true
      )

    assert html =~ "开始日期"
    assert html =~ "结束日期"
    assert Enum.count(Regex.scan(~r/name="booking\[\]"/, html)) == 2
    refute html =~ "booking[][]"
    refute html =~ ~r/id="booking-input-(start|end)"[^>]*value=/
    assert html =~ ~r/hidden data-part="clear"/
    assert html =~ ~r/<button[^>]*disabled[^>]*data-part="confirm"/

    custom =
      render_component(&DateRangePicker.date_range_picker/1,
        id: "booking",
        start_placeholder: "入住日期",
        end_placeholder: "退房日期",
        separator: "至",
        confirm_label: "完成"
      )

    assert custom =~ "入住日期"
    assert custom =~ "退房日期"
    assert custom =~ ~r/ar-date-picker-range-separator[^>]*>至</
    assert custom =~ ~r/data-part="confirm"[^>]*>\s*完成\s*</
  end

  test "derives a range from a Phoenix form field" do
    field = %FormField{
      id: "booking_dates",
      name: "booking[dates]",
      value: ["2024-06-10", "2024-06-20"],
      errors: [],
      field: :dates,
      form: nil
    }

    html = render_component(&DateRangePicker.date_range_picker/1, field: field)

    assert html =~ ~s(id="booking_dates")
    assert Enum.count(Regex.scan(~r/name="booking\[dates\]\[\]"/, html)) == 2
    assert html =~ ~s(data-value="2024-06-10,2024-06-20")
  end

  test "validates range completeness and bounds" do
    assert_raise ArgumentError, ~r/range value must include start and end/, fn ->
      render_component(&DateRangePicker.date_range_picker/1,
        id: "booking",
        value: ["2024-06-10", nil]
      )
    end

    assert_raise ArgumentError, ~r/value must not be before min/, fn ->
      render_component(&DateRangePicker.date_range_picker/1,
        id: "booking",
        value: ["2024-06-01", "2024-06-10"],
        min: "2024-06-05"
      )
    end
  end

  test "exposes public enums" do
    assert DateRangePicker.date_range_picker_sizes() == ~w(mini small default large)
    assert DateRangePicker.date_range_picker_statuses() == ~w(error warning)
  end
end
