defmodule ArcoLive.TimePickerTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.TimePicker
  alias Phoenix.HTML.FormField

  test "renders a selected time, native input, and popup columns" do
    html =
      render_component(&TimePicker.time_picker/1,
        id: "appointment",
        name: "appointment",
        label: "Appointment",
        value: "09:30:15",
        allow_clear: true,
        on_change: "changed"
      )

    assert html =~ ~s(type="time")
    assert html =~ ~s(value="09:30:15")
    assert html =~ ~s(data-value="09:30:15")
    assert html =~ ~s(phx-hook="ArcoLiveTimePicker")
    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~s(data-part="positioner")
    assert html =~ ~s(data-unit="hour")
    assert html =~ ~s(data-unit="minute")
    assert html =~ ~s(data-unit="second")
    assert html =~ ~s(data-on-change="changed")
    assert html =~ ~s(aria-label="清除时间")
  end

  test "normalizes Time, DateTime, NaiveDateTime, and 12-hour strings" do
    assert TimePicker.normalize_time(~T[09:30:15.123456]) == ~T[09:30:15]
    assert TimePicker.normalize_time(~N[2024-06-15 09:30:15]) == ~T[09:30:15]
    assert TimePicker.normalize_time(~U[2024-06-15 09:30:15Z]) == ~T[09:30:15]
    assert TimePicker.normalize_time("02:30 PM") == ~T[14:30:00]
    assert TimePicker.normalize_time("12:00 AM") == ~T[00:00:00]
    assert TimePicker.normalize_time("09:30:15", false) == ~T[09:30:00]
  end

  test "renders 12-hour labels and period options" do
    html =
      render_component(&TimePicker.time_picker/1,
        id: "time",
        value: "14:30:00",
        use_12_hours: true,
        default_open: true
      )

    assert html =~ "02:30:00 PM"
    assert html =~ ~s(data-unit="period")
    assert Enum.count(Regex.scan(~r/data-unit="hour" data-value=/, html)) == 12

    assert html =~
             ~r/data-unit="hour" data-value="2"[^>]*aria-selected="true"|aria-selected="true"[^>]*data-unit="hour" data-value="2"/

    refute html =~ ~s(data-unit="hour" data-value="23")
    assert html =~ "AM"
    assert html =~ "PM"
    refute html =~ ~r/data-part="positioner"[^>]*hidden/
  end

  test "supports hiding seconds and applying step intervals" do
    without_seconds =
      render_component(&TimePicker.time_picker/1,
        id: "time",
        show_seconds: false,
        value: "09:30:15"
      )

    assert without_seconds =~ ~s(value="09:30")
    refute without_seconds =~ ~s(data-unit="second")

    stepped =
      render_component(&TimePicker.time_picker/1,
        id: "stepped",
        hour_step: 2,
        minute_step: 15,
        second_step: 20
      )

    assert Enum.count(Regex.scan(~r/data-unit="hour" data-value=/, stepped)) == 12
    assert Enum.count(Regex.scan(~r/data-unit="minute" data-value=/, stepped)) == 4
    assert Enum.count(Regex.scan(~r/data-unit="second" data-value=/, stepped)) == 3
  end

  test "disables or hides options outside min and max" do
    html =
      render_component(&TimePicker.time_picker/1,
        id: "bounded",
        value: "12:00:00",
        min: "09:00:00",
        max: "17:00:00"
      )

    assert html =~ ~s(data-min="09:00:00")
    assert html =~ ~s(data-max="17:00:00")
    assert html =~ ~r/data-unit="hour" data-value="8" disabled/
    assert html =~ ~r/data-unit="hour" data-value="18" disabled/

    hidden =
      render_component(&TimePicker.time_picker/1,
        id: "hidden",
        min: "09:00:00",
        max: "17:00:00",
        hide_disabled_options: true
      )

    assert hidden =~ ~r/data-unit="hour" data-value="8" disabled hidden/
  end

  test "derives form values and errors" do
    field = %FormField{
      id: "meeting_time",
      name: "meeting[time]",
      value: "09:30",
      errors: [{"is invalid", []}],
      field: :time,
      form: nil
    }

    html = render_component(&TimePicker.time_picker/1, field: field, label: "Meeting")
    assert html =~ ~s(id="meeting_time")
    assert html =~ ~s(name="meeting[time]")
    assert html =~ ~s(data-status="error")
    assert html =~ "is invalid"
  end

  test "supports every size, status, and extra slot" do
    for size <- TimePicker.time_picker_sizes() do
      assert render_component(&TimePicker.time_picker/1, id: "time", size: size) =~
               ~s(data-size="#{size}")
    end

    for status <- TimePicker.time_picker_statuses() do
      assert render_component(&TimePicker.time_picker/1, id: "time", status: status) =~
               ~s(data-status="#{status}")
    end

    html =
      render_component(&TimePicker.time_picker/1,
        id: "custom",
        extra: [%{__slot__: :extra, inner_block: fn _, _ -> "Custom footer" end}],
        class: "custom-time",
        "data-test": "time"
      )

    assert html =~ "Custom footer"
    assert html =~ ~s(class="ar-time-picker custom-time")
    assert html =~ ~s(data-test="time")
  end

  test "validates values, bounds, and step intervals" do
    assert_raise ArgumentError, ~r/value must be a valid time/, fn ->
      render_component(&TimePicker.time_picker/1, id: "time", value: "invalid")
    end

    assert_raise ArgumentError, ~r/value must not be before min/, fn ->
      render_component(&TimePicker.time_picker/1, id: "time", value: "08:00", min: "09:00")
    end

    assert_raise ArgumentError, ~r/min must not be after max/, fn ->
      render_component(&TimePicker.time_picker/1, id: "time", min: "17:00", max: "09:00")
    end

    assert_raise ArgumentError, ~r/hour_step must be a positive integer/, fn ->
      render_component(&TimePicker.time_picker/1, id: "time", hour_step: 0)
    end
  end
end
