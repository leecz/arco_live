defmodule ArcoLive.TableTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Table
  alias Phoenix.LiveView.{JS, LiveStream}

  test "renders semantic columns, rows, caption, and stable IDs by default" do
    html = render_table(caption: "Team members")

    assert html =~ "<caption>Team members</caption>"
    assert html =~ ~s(<th scope="col")
    assert html =~ ~s(id="users-row-1")
    assert html =~ "Jane"
    assert html =~ ~s(data-size="default")
    assert html =~ ~s(data-hover)
    assert html =~ ~s(data-border-wrapper)
  end

  test "supports every table size" do
    for size <- Table.table_sizes() do
      assert render_table(size: size) =~ ~s(data-size="#{size}")
    end
  end

  test "configures independent borders and the border_cell shortcut" do
    html = render_table(border: [wrapper: true, header_cell: true])

    assert html =~ ~s(data-border-wrapper)
    assert html =~ ~s(data-border-header-cell)
    refute html =~ ~s(data-border-body-cell)
    refute html =~ ~s(data-border-cell)

    html = render_table(border: false, border_cell: true)
    refute html =~ ~s(data-border-wrapper)
    assert html =~ ~s(data-border-cell)
    assert html =~ ~s(data-border-header-cell)
    assert html =~ ~s(data-border-body-cell)
  end

  test "supports stripes, hidden headers, disabled hover, and fixed layout" do
    html =
      render_table(
        stripe: true,
        show_header: false,
        hover: false,
        table_layout_fixed: true,
        rows: [%{id: 1, name: "Jane"}, %{id: 2, name: "Alisa"}]
      )

    refute html =~ "<thead"
    refute html =~ ~s(data-hover)
    assert html =~ ~s(data-layout="fixed")
    refute html =~ ~r/id="users-row-1"[^>]*data-stripe/
    assert html =~ ~r/id="users-row-2"[^>]*data-stripe/
  end

  test "renders column alignment, width, ellipsis, and custom styles" do
    html =
      render_table(
        col: [
          column("Name", :name,
            align: "right",
            width: 180,
            ellipsis: true,
            class: "name-column",
            header_style: "color:red",
            body_style: "color:blue"
          )
        ]
      )

    assert html =~ "width:180px"
    assert html =~ ~s(data-align="right")
    assert html =~ ~s(data-ellipsis)
    assert html =~ "name-column"
    assert html =~ "color:red"
    assert html =~ "color:blue"
  end

  test "renders accessible controlled sorting with the next direction" do
    html =
      render_table(
        col: [column("Name", :name, key: "name", sort: "sort-users", sort_order: "ascend")]
      )

    assert html =~ ~s(aria-sort="ascending")
    assert html =~ ~s(phx-click="sort-users")
    assert html =~ ~s(phx-value-key="name")
    assert html =~ ~s(phx-value-direction="descend")
    assert Enum.count(Regex.scan(~r/<svg class="ar-icon"/, html)) == 2

    descending =
      render_table(col: [column("Name", :name, sort: "sort-users", sort_order: "descend")])

    assert descending =~ ~s(aria-sort="descending")
    assert descending =~ ~s(phx-value-direction="ascend")
  end

  test "renders controlled checkbox selection and disabled rows" do
    html =
      render_table(
        selection: "checkbox",
        selected_rows: [1],
        select_event: "select-user",
        row_selectable: fn row -> row.id != 2 end,
        rows: [%{id: 1, name: "Jane"}, %{id: 2, name: "Alisa"}]
      )

    assert html =~ ~s(type="checkbox")
    assert html =~ ~s(aria-label="选择行: 1")
    assert html =~ "checked"
    assert html =~ "disabled"
    assert html =~ ~s(phx-click="select-user")
    assert html =~ ~s(phx-value-selected="false")
    assert html =~ ~s(data-selected)
  end

  test "uses a shared radio group name" do
    html = render_table(selection: "radio")
    assert html =~ ~s(type="radio")
    assert html =~ ~s(name="users-selection")
  end

  test "supports client-side row expansion" do
    html =
      render_table(expanded_content: slot(:expanded_content, fn row -> "About #{row.name}" end))

    assert html =~ ~s(aria-expanded="false")
    assert html =~ ~s(aria-controls="users-row-1-expanded")
    assert html =~ ~s(aria-label="切换行详情")
    assert html =~ "toggle_attr"
    assert html =~ "About Jane"
    assert html =~ ~s(data-state="collapsed")
  end

  test "supports server-owned expansion and initially expanded rows" do
    html =
      render_table(
        expanded_rows: [1],
        row_toggle: fn row -> JS.push("toggle-user", value: %{key: row.id}) end,
        expanded_content: slot(:expanded_content, fn row -> "About #{row.name}" end)
      )

    assert html =~ ~s(aria-expanded="true")
    assert html =~ ~s(data-state="expanded")
    assert html =~ "toggle-user"
    refute html =~ "toggle_attr"
  end

  test "omits disclosure controls and detail rows for non-expandable rows" do
    html =
      render_table(
        row_expandable: fn _row -> false end,
        expanded_content: slot(:expanded_content, fn _ -> "Row details" end)
      )

    refute html =~ "ar-table-expand-toggle"
    refute html =~ "Row details"

    assert [row] = Regex.run(~r/<tr id="users-row-1".*?<\/tr>/s, html)
    assert Enum.count(Regex.scan(~r/<td\b/, row)) == 2
  end

  test "renders default and custom empty states" do
    html = render_table(rows: [])
    assert html =~ "暂无数据"
    assert html =~ "ar-table-empty"

    rtl = render_table(rows: [], dir: "rtl")
    assert rtl =~ ~s(dir="rtl")
    assert rtl =~ "暂无数据"

    html = render_table(rows: [], empty: slot(:empty, fn -> "Nothing here" end))
    assert html =~ "Nothing here"
    refute html =~ "暂无数据"
  end

  test "renders loading state with accessible busy state" do
    html = render_table(loading: true)
    assert html =~ ~s(aria-busy="true")
    assert html =~ "加载中"
    assert html =~ "ar-table-spinner"

    custom = render_table(loading: true, loading_text: "Loading users")
    assert custom =~ "Loading users"
  end

  test "configures keyboard-accessible scrolling and sticky headers" do
    html = render_table(scroll: [x: 900, y: "20rem"])

    assert html =~ ~s(role="region")
    assert html =~ ~s(tabindex="0")
    assert html =~ ~s(aria-label="可滚动表格")
    assert html =~ "--ar-table-scroll-x:900px"
    assert html =~ "--ar-table-scroll-y:20rem"
    assert html =~ ~s(data-scroll-y)
    assert html =~ ~s(data-layout="fixed")
  end

  test "uses the caption as the scroll region name" do
    html = render_table(caption: "Team members", scroll: [x: true])
    assert html =~ ~s(aria-label="Team members")
    assert html =~ "--ar-table-scroll-x:max-content"
  end

  test "calculates left and right fixed column offsets" do
    html =
      render_table(
        scroll: [x: 800],
        col: [
          column("Name", :name, fixed: "left", width: 120),
          column("Email", :name, fixed: "left", width: 180),
          column("Actions", :name, fixed: "right", width: 100)
        ]
      )

    assert html =~ "--ar-table-fixed-offset:0px"
    assert html =~ "--ar-table-fixed-offset:120px"
    assert html =~ ~s(data-fixed="right")
  end

  test "rejects fixed columns without numeric widths" do
    assert_raise ArgumentError, ~r/fixed columns require/, fn ->
      render_table(col: [column("Name", :name, fixed: "left")])
    end
  end

  test "merges container and row classes and custom styles" do
    html =
      render_table(
        class: "team-table",
        style: "margin:0",
        row_class: fn row, index -> "#{row.name}-#{index}" end
      )

    assert html =~ ~s(class="ar-table team-table")
    assert html =~ "margin:0"
    assert html =~ "Jane-0"
  end

  test "renders native row navigation with one accessible link and overlays" do
    html =
      render_table(
        row_navigate: fn row -> "/users/#{row.id}" end,
        col: [column("Name", :name), column("Email", :name)]
      )

    assert html =~ ~s(href="/users/1")
    assert html =~ "ar-table-row-link"
    assert html =~ "ar-table-row-link-overlay"
    assert html =~ ~s(tabindex="-1")
  end

  test "forwards row click attributes only to non-expandable rows" do
    html = render_table(row_click: fn row -> %{"phx-click": "open", "phx-value-id": row.id} end)
    assert html =~ ~s(phx-click="open")

    html =
      render_table(
        row_click: fn _ -> %{"phx-click": "open"} end,
        expanded_content: slot(:expanded_content, fn _ -> "Details" end)
      )

    refute html =~ ~s(phx-click="open")
  end

  test "renders summary and footer slots" do
    html =
      render_table(
        summary: slot(:summary, fn rows -> "#{length(rows)} user" end),
        footer: slot(:footer, fn -> "Updated today" end)
      )

    assert html =~ "<tfoot>"
    assert html =~ "1 user"
    assert html =~ "Updated today"
  end

  test "supports LiveView streams and passes unwrapped rows to columns" do
    stream = LiveStream.new(:employees, 0, [%{id: 7, name: "Streamed Jane"}], [])
    html = render_table(rows: stream)

    assert html =~ ~s(id="employees-7")
    assert html =~ ~s(phx-update="stream")
    assert html =~ "Streamed Jane"
  end

  test "exposes public enums" do
    assert Table.table_sizes() == ~w(default middle small mini)
    assert Table.table_alignments() == ~w(left center right)
    assert Table.table_fixed_positions() == ~w(left right)
    assert Table.table_sort_orders() == ~w(ascend descend)
    assert Table.table_selection_types() == ~w(checkbox radio)
  end

  defp render_table(overrides) do
    assigns =
      [
        id: "users",
        rows: [%{id: 1, name: "Jane"}],
        col: [column("Name", :name)]
      ]
      |> Keyword.merge(overrides)

    render_component(&Table.table/1, assigns)
  end

  defp column(label, field, attributes \\ []) do
    Map.merge(
      %{
        __slot__: :col,
        label: label,
        inner_block: fn _, row -> to_string(Map.get(row, field)) end
      },
      Map.new(attributes)
    )
  end

  defp slot(name, inner_block) do
    [
      %{
        __slot__: name,
        inner_block: fn _, argument ->
          if is_function(inner_block, 0), do: inner_block.(), else: inner_block.(argument)
        end
      }
    ]
  end
end
