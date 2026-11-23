defmodule ArcoLive.SpaceTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Space

  test "renders horizontal center alignment with small spacing by default" do
    html = render_component(&Space.space/1, inner_block: text_slot(:inner_block, "内容"))

    assert html =~ ~s(class="ar-space")
    assert html =~ ~s(data-direction="horizontal")
    assert html =~ ~s(data-align="center")
    assert html =~ "--ar-space-row-gap:var(--ar-space-size-small)"
    assert html =~ "--ar-space-column-gap:var(--ar-space-size-small)"
    assert html =~ "内容"
    refute html =~ "data-wrap"
  end

  test "supports vertical direction and explicit alignment" do
    html =
      render_component(&Space.space/1,
        direction: "vertical",
        align: "start",
        inner_block: text_slot(:inner_block, "内容")
      )

    assert html =~ ~s(data-direction="vertical")
    assert html =~ ~s(data-align="start")
  end

  test "uses stretch as the vertical alignment default" do
    html =
      render_component(&Space.space/1,
        direction: "vertical",
        inner_block: text_slot(:inner_block, "内容")
      )

    assert html =~ ~s(data-align="stretch")
  end

  test "supports numeric and axis-specific spacing" do
    numeric = render_component(&Space.space/1, size: 32)
    assert numeric =~ "--ar-space-row-gap:32px"
    assert numeric =~ "--ar-space-column-gap:32px"

    axes = render_component(&Space.space/1, size: [12, 18], wrap: true)
    assert axes =~ "--ar-space-row-gap:18px"
    assert axes =~ "--ar-space-column-gap:12px"
    assert axes =~ ~s(data-wrap="true")
  end

  test "rejects invalid sizes" do
    assert_raise ArgumentError, ~r/size must be/, fn ->
      render_component(&Space.space/1, size: "unknown")
    end
  end

  test "renders separators between item slots" do
    html =
      render_component(&Space.space/1,
        item: Enum.map(~w(一 二 三), &text_slot(:item, &1)) |> List.flatten(),
        split: text_slot(:split, "|")
      )

    assert html =~ ~s(class="ar-space-item")
    assert Enum.count(Regex.scan(~r/ar-space-split/, html)) == 2
    assert html =~ "一"
    assert html =~ "二"
    assert html =~ "三"
  end

  test "merges custom classes and styles" do
    html =
      render_component(&Space.space/1,
        class: "toolbar",
        style: "color:red",
        inner_block: text_slot(:inner_block, "内容")
      )

    assert html =~ ~s(class="ar-space toolbar")
    assert html =~ "color:red"
  end

  test "exposes public enums" do
    assert Space.space_sizes() == ~w(mini small medium large)
    assert Space.space_directions() == ~w(horizontal vertical)
    assert Space.space_alignments() == ~w(start center end baseline)
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
