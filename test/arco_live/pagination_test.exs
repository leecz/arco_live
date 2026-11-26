defmodule ArcoLive.PaginationTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Pagination

  test "renders semantic navigation, page buttons, and current state" do
    html =
      render_component(&Pagination.pagination/1,
        id: "results",
        label: "Search results pages",
        total: 50,
        current: 2,
        on_change: "paginate"
      )

    assert html =~ ~r/<nav[^>]*aria-label="Search results pages"/
    assert html =~ ~s(class="ar-pagination")
    assert html =~ ~s(phx-hook="ArcoLivePagination")
    assert html =~ ~s(data-current="2")
    assert html =~ ~s(data-page-size="10")
    assert html =~ ~s(data-on-change="paginate")
    assert html =~ ~s(aria-label="上一页")
    assert html =~ ~s(aria-label="下一页")
    assert html =~ ~s(aria-label="第 2 页")
    assert html =~ ~s(aria-current="page")
    assert html =~ ~s(data-part="page" data-page="5")
  end

  test "clamps current page and handles an empty data set" do
    html =
      render_component(&Pagination.pagination/1,
        id: "empty",
        total: -10,
        default_current: 5,
        simple: true
      )

    assert html =~ ~s(data-total="0")
    assert html =~ ~s(data-current="0")
    assert html =~ ~s(data-part="page-count">0</span>)
    assert html =~ ~s(data-part="previous")
    assert html =~ ~s(data-part="next")

    clamped = render_component(&Pagination.pagination/1, id: "pages", total: 30, current: 99)
    assert clamped =~ ~s(data-current="3")
  end

  test "collapses page items with configurable buffer and jump targets" do
    assert Pagination.pagination_items(1, 20, 2) ==
             [1, 2, 3, 4, 5, {:jump, :next, 6}, 20]

    assert Pagination.pagination_items(10, 20, 2) ==
             [1, {:jump, :previous, 5}, 8, 9, 10, 11, 12, {:jump, :next, 15}, 20]

    assert Pagination.pagination_items(20, 20, 2) ==
             [1, {:jump, :previous, 15}, 16, 17, 18, 19, 20]

    assert Pagination.pagination_items(3, 8, 2) == Enum.to_list(1..8)
    assert Pagination.pagination_items(1, 0, 2) == []
  end

  test "supports every public size" do
    for size <- Pagination.pagination_sizes() do
      assert render_component(&Pagination.pagination/1, id: "pages", total: 30, size: size) =~
               ~s(data-size="#{size}")
    end
  end

  test "renders simple mode with editable or static current page" do
    html = render_component(&Pagination.pagination/1, id: "simple", total: 100, simple: true)
    assert html =~ ~s(data-part="jumper" data-simple="true")
    assert html =~ ~s(value="1")
    assert html =~ ~s(data-part="page-count">10</span>)
    refute html =~ ~s(data-part="page")

    static =
      render_component(&Pagination.pagination/1,
        id: "simple",
        total: 100,
        simple: true,
        show_jumper: false
      )

    assert static =~ ~s(data-part="simple-current">1</span>)
    refute static =~ ~s(data-part="jumper")
  end

  test "renders standard jumper and Arco page-size select" do
    html =
      render_component(&Pagination.pagination/1,
        id: "options",
        total: 100,
        page_size: 15,
        size_options: [20, 50],
        size_can_change: true,
        show_jumper: true,
        on_page_size_change: "resize"
      )

    assert html =~ ~s(for="options-page-size-trigger")
    assert html =~ ~s(id="options-page-size-trigger")
    assert html =~ ~s(data-part="page-size-container")
    assert html =~ ~s(data-part="hidden-select")
    assert html =~ ~s(phx-hook="ArcoLiveSelect")
    assert html =~ ~s(value="15" selected)
    assert html =~ ~s(value="20")
    assert html =~ ~s(value="50")
    assert html =~ "15 条/页"
    assert html =~ ~s(data-on-page-size-change="resize")
    assert html =~ ~s(for="options-jumper")
    assert html =~ ~s(inputmode="numeric")
    assert html =~ ~s(data-part="jumper" data-simple="false")
  end

  test "shows interpolated or custom total content with the visible range" do
    html =
      render_component(&Pagination.pagination/1,
        id: "total",
        total: 95,
        current: 10,
        show_total: true,
        total_text: "{start}-{end} / {total}"
      )

    assert html =~ "91-95 / 95"

    custom =
      render_component(&Pagination.pagination/1,
        id: "total",
        total: 50,
        current: 2,
        total_content: [
          %{
            __slot__: :total_content,
            inner_block: fn _, data -> "#{data.start}-#{data.end} of #{data.total}" end
          }
        ]
      )

    assert custom =~ "11-20 of 50"
  end

  test "hides a single page on request and disables all controls" do
    hidden =
      render_component(&Pagination.pagination/1,
        id: "single",
        total: 10,
        hide_on_single_page: true
      )

    assert hidden =~ ~r/<nav[^>]*hidden/

    disabled =
      render_component(&Pagination.pagination/1,
        id: "disabled",
        total: 100,
        disabled: true,
        size_can_change: true,
        show_jumper: true
      )

    assert disabled =~ ~s(data-disabled)

    assert disabled =~ ~s(id="disabled-page-size-trigger")
    assert disabled =~ ~s(data-part="hidden-select")

    assert disabled =~ ~s(data-part="jumper" data-simple="false")
  end

  test "renders custom icons, classes, styles, and global attributes" do
    html =
      render_component(&Pagination.pagination/1,
        id: "custom",
        total: 100,
        current: 6,
        class: "custom-pagination",
        style: "justify-content:center",
        "data-test": "pagination",
        previous_icon: text_slot(:previous_icon, "Back"),
        next_icon: text_slot(:next_icon, "Forward"),
        more_icon: text_slot(:more_icon, "More")
      )

    assert html =~ ~s(class="ar-pagination custom-pagination")
    assert html =~ ~s(style="justify-content:center")
    assert html =~ ~s(data-test="pagination")
    assert html =~ "Back"
    assert html =~ "Forward"
    assert html =~ "More"
  end

  test "rejects non-positive page sizes" do
    assert_raise ArgumentError, ~r/page_size must contain positive integers/, fn ->
      render_component(&Pagination.pagination/1, id: "invalid", total: 10, page_size: 0)
    end

    assert_raise ArgumentError, ~r/size_options must contain positive integers/, fn ->
      render_component(&Pagination.pagination/1,
        id: "invalid",
        total: 10,
        size_options: [10, -20]
      )
    end
  end

  defp text_slot(name, content) do
    [%{__slot__: name, inner_block: fn _, _ -> content end}]
  end
end
