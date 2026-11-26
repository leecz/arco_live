defmodule ArcoLive.DatePickerTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.DatePicker
  alias Phoenix.HTML.FormField

  test "renders a selected date, native input, and calendar" do
    html =
      render_component(&DatePicker.date_picker/1,
        id: "birthday",
        name: "birthday",
        label: "Birthday",
        value: ~D[2024-06-15]
      )

    assert html =~ ~s(id="birthday")
    assert html =~ ~s(type="date")
    assert html =~ ~s(value="2024-06-15")
    assert html =~ ~s(data-value="2024-06-15")
    assert html =~ ~s(data-locale="zh-CN")
    assert html =~ ~r/data-part="month-label"[^>]*>2024年6月</
    assert html =~ ~s(phx-hook="ArcoLiveDatePicker")
    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~r/hidden data-part="positioner"/
    assert Enum.count(Regex.scan(~r/data-part="day"/, html)) == 42
    assert Enum.count(Regex.scan(~r/data-selected/, html)) == 1
    assert html =~ ~s(aria-label="2024-06-15")
  end

  test "allows an explicit locale without deriving it from direction" do
    html =
      render_component(&DatePicker.date_picker/1,
        id: "date",
        value: ~D[2024-06-15],
        locale: "en-US",
        dir: "rtl"
      )

    assert html =~ ~s(data-locale="en-US")
    assert html =~ ~r/data-part="month-label"[^>]*>June 2024</
    assert html =~ ~r/data-part="weekday">Mon</
  end

  test "renders sizes, statuses, and custom week start" do
    for size <- DatePicker.date_picker_sizes() do
      assert render_component(&DatePicker.date_picker/1, id: "date", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- DatePicker.date_picker_statuses() do
      assert render_component(&DatePicker.date_picker/1, id: "date", status: status) =~
               ~s(data-status="#{status}")
    end

    html = render_component(&DatePicker.date_picker/1, id: "date", start_of_week: 0)
    assert html =~ ~r/data-part="weekday">周日</
    assert html =~ "请选择日期"
    assert html =~ ~s(data-start-of-week="0")
  end

  test "disables dates outside min and max" do
    html =
      render_component(&DatePicker.date_picker/1,
        id: "appointment",
        value: "2024-06-15",
        min: "2024-06-10",
        max: "2024-06-20"
      )

    assert html =~ ~s(data-min="2024-06-10")
    assert html =~ ~s(data-max="2024-06-20")
    assert html =~ ~r/data-date="2024-06-09"[^>]*disabled/
    assert html =~ ~r/data-date="2024-06-21"[^>]*disabled/
    refute html =~ ~r/data-date="2024-06-15"[^>]*disabled/
  end

  test "derives values and errors from a Phoenix form field" do
    field = %FormField{
      id: "user_birthday",
      name: "user[birthday]",
      value: "2024-06-15",
      errors: [{"is invalid", []}],
      field: :birthday,
      form: nil
    }

    html = render_component(&DatePicker.date_picker/1, field: field, label: "Birthday")

    assert html =~ ~s(id="user_birthday")
    assert html =~ ~s(name="user[birthday]")
    assert html =~ ~s(data-value="2024-06-15")
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(aria-describedby="user_birthday-error")
    assert html =~ "is invalid"
  end

  test "supports clear, default open, and root presentation attributes" do
    html =
      render_component(&DatePicker.date_picker/1,
        id: "date",
        value: "2024-06-15",
        allow_clear: true,
        default_open: true,
        class: "custom-date",
        dir: "rtl",
        on_change: "date-changed"
      )

    assert html =~ ~s(aria-label="清除日期")
    assert html =~ ~s(aria-label="选择日期")
    assert html =~ ~s(aria-label="上一月")
    assert html =~ ~s(aria-label="下一月")
    assert html =~ ~s(data-locale="zh-CN")
    refute html =~ ~r/data-part="clear"[^>]*hidden/
    refute html =~ ~r/data-part="positioner"[^>]*hidden/
    assert html =~ ~s(class="ar-date-picker custom-date")
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(data-on-change="date-changed")
  end

  test "validates dates, bounds, and week start" do
    assert_raise ArgumentError, ~r/value must be an ISO date/, fn ->
      render_component(&DatePicker.date_picker/1, id: "date", value: "invalid")
    end

    assert_raise ArgumentError, ~r/value must not be before min/, fn ->
      render_component(&DatePicker.date_picker/1,
        id: "date",
        value: "2024-06-01",
        min: "2024-06-10"
      )
    end

    assert_raise ArgumentError, ~r/start_of_week must be between 0 and 6/, fn ->
      render_component(&DatePicker.date_picker/1, id: "date", start_of_week: 7)
    end
  end

  test "normalizes and labels week, month, quarter, and year values" do
    cases = [
      {"week", "2024-06-10", "2024-W24"},
      {"month", "2024-06-01", "2024-06"},
      {"quarter", "2024-04-01", "2024-Q2"},
      {"year", "2024-01-01", "2024"}
    ]

    for {mode, value, label} <- cases do
      html =
        render_component(&DatePicker.date_picker/1,
          id: "date-#{mode}",
          mode: mode,
          value: "2024-06-15"
        )

      assert html =~ ~s(data-mode="#{mode}")
      assert html =~ ~s(data-value="#{value}")
      assert html =~ ~r/data-part="value"[^>]*>\s*#{label}\s*</
    end
  end

  test "renders week selection and period panel sizes" do
    week =
      render_component(&DatePicker.date_picker/1,
        id: "week",
        mode: "week",
        value: "2024-06-15"
      )

    assert Enum.count(Regex.scan(~r/data-selected/, week)) == 7

    for {mode, count} <- [{"month", 12}, {"quarter", 4}, {"year", 12}] do
      html =
        render_component(&DatePicker.date_picker/1,
          id: mode,
          mode: mode,
          value: "2024-06-15"
        )

      assert Enum.count(Regex.scan(~r/data-part="period"/, html)) == count
      refute html =~ ~r/data-part="day"/
    end
  end

  test "exposes public enums" do
    assert DatePicker.date_picker_sizes() == ~w(mini small default large)
    assert DatePicker.date_picker_statuses() == ~w(error warning)
    assert DatePicker.date_picker_modes() == ~w(date week month quarter year)
  end
end
