defmodule ArcoLive.SliderTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Slider
  alias Phoenix.HTML.FormField

  test "renders a native range with label, tooltip, and form name" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        name: "volume",
        label: "Volume",
        value: 70,
        suffix: "%"
      )

    assert html =~ ~s(id="volume")
    assert html =~ ~r/<label[^>]*for="volume-input"/
    assert html =~ ~s(type="range")
    assert html =~ ~s(name="volume")
    assert html =~ ~s(value="70")
    assert html =~ ~s(aria-valuetext)
    assert html =~ ~s(data-suffix="%")
    assert html =~ ~s(phx-hook="ArcoLiveSlider")
    assert html =~ ~r/data-slider-tooltip[^>]*>70%/
  end

  test "derives assigns from a Phoenix form field" do
    field = %FormField{
      id: "user_volume",
      name: "user[volume]",
      value: 60,
      errors: [],
      field: :volume,
      form: nil
    }

    html = render_component(&Slider.slider/1, field: field)

    assert html =~ ~s(id="user_volume")
    assert html =~ ~s(name="user[volume]")
    assert html =~ ~s(value="60")
  end

  test "renders ticks and marks with percentage positions" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        min: 0,
        max: 100,
        step: 25,
        show_ticks: true,
        marks: %{0 => "0%", 50 => "50%", 100 => "100%"}
      )

    assert Enum.count(Regex.scan(~r/class="ar-slider-tick"/, html)) == 3
    assert Enum.count(Regex.scan(~r/data-slider-mark=/, html)) == 3
    assert html =~ "--ar-slider-position:50.0%"
    assert html =~ "50%"
  end

  test "uses mark ticks instead of step ticks when marks exist" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        show_ticks: true,
        marks: %{20 => "Low", 80 => "High"}
      )

    assert Enum.count(Regex.scan(~r/class="ar-slider-tick"/, html)) == 2
  end

  test "renders a native datalist for only_mark_value" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        only_mark_value: true,
        marks: %{0 => "Off", 50 => "Half", 100 => "Full"}
      )

    assert html =~ ~s(list="volume-marks")
    assert html =~ ~s(id="volume-marks")
    assert Enum.count(Regex.scan(~r/<option/, html)) == 3
  end

  test "uses a bottom-to-top value axis for vertical sliders by default" do
    html = render_component(&Slider.slider/1, id: "volume", vertical: true)

    assert html =~ ~s(data-orientation="vertical")
    assert html =~ ~r/<input[^>]*dir="rtl"/
  end

  test "supports vertical, reverse, and persistent tooltips" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        vertical: true,
        reverse: true,
        tooltip_visible: true
      )

    assert html =~ ~s(data-orientation="vertical")
    assert html =~ ~s(data-reverse)
    assert html =~ ~s(data-tooltip-visible)
    assert html =~ ~r/<input[^>]*dir="ltr"/
  end

  test "disables input and mark buttons" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        disabled: true,
        marks: %{50 => "Half"}
      )

    assert html =~ "disabled"
    assert html =~ ~r/<button[^>]*disabled[^>]*data-slider-mark/
  end

  test "links description and forwards root presentation attributes" do
    html =
      render_component(&Slider.slider/1,
        id: "volume",
        description: "Adjust playback volume",
        class: "volume-slider",
        style: "margin:0",
        dir: "rtl",
        "phx-input": "change"
      )

    assert html =~ ~s(aria-describedby="volume-description")
    assert html =~ "Adjust playback volume"
    assert html =~ ~s(class="ar-slider volume-slider")
    assert html =~ "margin:0"
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(phx-input="change")
  end

  test "validates range and step" do
    assert_raise ArgumentError, ~r/min must be less than max/, fn ->
      render_component(&Slider.slider/1, id: "invalid", min: 10, max: 10)
    end

    assert_raise ArgumentError, ~r/step must be greater than zero/, fn ->
      render_component(&Slider.slider/1, id: "invalid", step: 0)
    end
  end

  test "exposes public enums" do
    assert Slider.slider_orientations() == ~w(horizontal vertical)
  end
end
