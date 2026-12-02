defmodule ArcoLive.StatisticTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Statistic

  test "renders a title, formatted value, prefix, suffix, and extra content" do
    html =
      render_component(&Statistic.statistic/1,
        id: "revenue",
        title: "Monthly revenue",
        value: 12345.6,
        precision: 2,
        group_separator: true,
        prefix: "¥",
        suffix: "CNY",
        extra: "Up 12% from last month",
        decimal_style: "font-size: 18px"
      )

    assert html =~ "Monthly revenue"
    assert html =~ ~s(data-part="integer">12,345</span>)
    assert html =~ ~s(data-part="decimal">.60</span>)
    assert html =~ "font-size: 18px"
    assert html =~ "¥"
    assert html =~ "CNY"
    assert html =~ "Up 12% from last month"
    assert html =~ ~s(phx-hook="ArcoLiveStatistic")
  end

  test "formats integers, negative values, decimals, and non-numeric text" do
    assert Statistic.format_value(1_234_567, nil, true) == %{integer: "1,234,567", decimal: nil}
    assert Statistic.format_value(-12345.6, 2, true) == %{integer: "-12,345", decimal: "60"}
    assert Statistic.format_value("98.125", 1, false) == %{integer: "98", decimal: "1"}

    assert Statistic.format_value("In progress", nil, false) == %{
             integer: "In progress",
             decimal: nil
           }
  end

  test "renders count-up configuration and an exact server-formatted final value" do
    html =
      render_component(&Statistic.statistic/1,
        id: "animated",
        value: 5000,
        count_up: true,
        count_from: 100.0,
        count_duration: 1200,
        group_separator: true
      )

    assert html =~ ~s(data-count-up="true")
    assert html =~ ~s(data-count-from="100.0")
    assert html =~ ~s(data-count-duration="1200")
    assert html =~ ~s(data-integer="5,000")
    assert html =~ ~s(data-state="idle")
  end

  test "supports rich title, prefix, suffix, and extra slots" do
    html =
      render_component(&Statistic.statistic/1,
        id: "slots",
        value: 95,
        title_slot: text_slot(:title_slot, "Rich title"),
        prefix_slot: text_slot(:prefix_slot, "Prefix icon"),
        suffix_slot: text_slot(:suffix_slot, "Percent"),
        extra_slot: text_slot(:extra_slot, "Rich extra")
      )

    assert html =~ "Rich title"
    assert html =~ "Prefix icon"
    assert html =~ "Percent"
    assert html =~ "Rich extra"
  end

  test "renders loading state and forwards class, value styles, and global attributes" do
    html =
      render_component(&Statistic.statistic/1,
        id: "loading",
        loading: true,
        value_style: "color: rgb(22 93 255)",
        decimal_style: "font-size: 18px",
        class: "custom-statistic",
        "data-test": "statistic"
      )

    assert html =~ ~s(aria-busy="true")
    assert html =~ ~s(role="status")
    assert html =~ ~s(aria-label="加载中")
    assert html =~ "color: rgb(22 93 255)"
    assert html =~ ~s(class="ar-statistic custom-statistic")
    assert html =~ ~s(data-test="statistic")
    refute html =~ ~s(data-part="number")
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
