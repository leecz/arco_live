defmodule ArcoLive.TreeSelectTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.TreeSelect
  alias Phoenix.HTML.FormField

  test "renders a selected nested value and native form control" do
    html = render_tree_select(value: "guides")

    assert html =~ ~s(class="ar-select ar-tree-select")
    assert html =~ ~s(phx-hook="ArcoLiveTreeSelect")
    assert html =~ ~s(role="combobox")
    assert html =~ ~s(aria-labelledby="category-label")
    assert html =~ ~s(aria-haspopup="tree")
    assert html =~ ~s(role="tree")
    assert html =~ ~r/data-part="label"[^>]*>\s*指南\s*</
    assert html =~ ~r/<option value="guides" selected>/
    assert html =~ ~s(name="category")
    assert html =~ ~s(data-value="guides")
    refute html =~ ~s(class="ar-select-spinner")
  end

  test "renders multiple tags and submits array values" do
    html =
      render_tree_select(
        mode: "multiple",
        value: ["guides", "downloads"],
        allow_clear: true
      )

    assert html =~ ~s(name="category[]" multiple)
    assert Enum.count(Regex.scan(~r/class="ar-select-tag"/, html)) == 2
    assert html =~ "指南"
    assert html =~ "下载"
    refute html =~ ~r/data-part="clear"[^>]*hidden/
    assert html =~ ~s(aria-label="清除选择")
  end

  test "expands nested groups and preserves selected values in hidden branches" do
    collapsed = render_tree_select(value: "guides")
    assert collapsed =~ ~r/id="category-node-0-group"[^>]*hidden/
    assert collapsed =~ "指南"

    expanded = render_tree_select(value: "guides", expanded_keys: ["documents"])
    refute expanded =~ ~r/id="category-node-0-group"[^>]*hidden/
    assert expanded =~ ~s(data-expanded-keys="documents")
  end

  test "renders placeholder, empty state, disabled, loading, and errors" do
    html = render_tree_select(value: nil, nodes: [], loading: true)
    assert html =~ "请选择"
    assert html =~ "暂无选项"
    assert html =~ "ar-select-spinner"

    html = render_tree_select(error: "请选择分类", required: true)
    assert html =~ ~s(data-status="error")
    assert html =~ ~s(role="alert")
    assert html =~ "请选择分类"
    assert html =~ ~s(aria-invalid="true")
  end

  test "derives assigns from a Phoenix form field" do
    field = %FormField{
      id: "user_category",
      name: "user[category]",
      value: "guides",
      errors: [],
      field: :category,
      form: nil
    }

    html = render_tree_select(field: field)
    assert html =~ ~s(id="user_category")
    assert html =~ ~s(name="user[category]")
    assert html =~ ~s(data-value="guides")
  end

  test "supports sizes, statuses, events, and RTL" do
    for size <- TreeSelect.tree_select_sizes() do
      assert render_tree_select(size: size) =~ ~s(data-size="#{size}")
    end

    for status <- TreeSelect.tree_select_statuses() do
      assert render_tree_select(status: status) =~ ~s(data-status="#{status}")
    end

    html = render_tree_select(on_value_change: "category-changed", dir: "rtl")
    assert html =~ ~s(data-on-value-change="category-changed")
    assert html =~ ~s(dir="rtl")
  end

  test "supports search, controlled popup, and visibility events" do
    html =
      render_tree_select(
        show_search: true,
        input_value: "指南",
        open: true,
        on_search: "search",
        on_input_value_change: "input-change",
        on_visible_change: "visible-change",
        on_expand: "expand"
      )

    assert html =~ ~s(type="search")
    assert html =~ ~s(value="指南")
    assert html =~ ~s(data-open="true")
    assert html =~ ~s(data-on-search="search")
    assert html =~ ~s(data-on-input-value-change="input-change")
    assert html =~ ~s(data-on-visible-change="visible-change")
    assert html =~ ~s(data-on-expand="expand")
  end

  test "supports checkable trees, half-checks, and result strategy" do
    html =
      render_tree_select(
        mode: "multiple",
        tree_checkable: true,
        tree_checked_strategy: "child",
        nodes: [
          %{
            key: "documents",
            label: "文档",
            children: [
              %{key: "guides", label: "指南"},
              %{key: "api", label: "API"}
            ]
          }
        ],
        value: ["guides"]
      )

    assert html =~ ~s(type="checkbox")
    assert html =~ ~r/data-indeterminate[^>]*data-key="documents"/
    assert html =~ ~s(data-tree-checked-strategy="child")
    assert html =~ ~s(data-value="guides")

    strict =
      render_tree_select(
        mode: "multiple",
        tree_checkable: true,
        tree_check_strictly: true,
        value: ["documents"]
      )

    refute strict =~ ~r/<input[^>]*\schecked[\s>][^>]*data-key="guides"/
  end

  test "limits and removes multiple tags" do
    html =
      render_tree_select(
        mode: "multiple",
        value: ["guides", "downloads"],
        max_tag_count: 1
      )

    assert Enum.count(Regex.scan(~r/data-part="tag"/, html)) == 1
    assert html =~ ~s(data-part="overflow")
    assert html =~ "+1"
    assert html =~ ~s(data-part="tag-remove")
    assert html =~ ~s(aria-label="删除 指南")

    without_remove =
      render_tree_select(mode: "multiple", value: ["guides"], removable_tags: false)

    refute without_remove =~ ~s(data-part="tag-remove")
  end

  test "supports custom fields, label_in_value, node content, and footer" do
    nodes = [%{id: "root", name: "根节点", nodes: [%{id: "child", name: "子节点"}]}]

    html =
      render_tree_select(
        nodes: nodes,
        field_names: %{key: :id, title: :name, children: :nodes},
        value: %{value: "child", label: "自定义值"},
        label_in_value: true,
        show_line: true,
        node: [
          %{__slot__: :node, inner_block: fn _, node -> "节点 #{node.label}" end}
        ],
        footer: [
          %{__slot__: :footer, inner_block: fn _, _ -> "自定义底部" end}
        ]
      )

    assert html =~ "子节点"
    assert html =~ "节点 子节点"
    assert html =~ "自定义底部"
    assert html =~ ~s(data-label-in-value)
    assert html =~ "ar-tree-show-line"
  end

  test "supports remote loading and selection events" do
    html =
      render_tree_select(
        nodes: [%{key: "remote", label: "远程节点", is_leaf: false}],
        loading_keys: ["remote"],
        on_load_more: "load",
        on_select: "select",
        on_deselect: "deselect",
        on_clear: "clear"
      )

    assert html =~ ~s(data-load-more)
    assert html =~ ~s(data-loading)
    assert html =~ ~s(data-on-load-more="load")
    assert html =~ ~s(data-on-select="select")
    assert html =~ ~s(data-on-deselect="deselect")
    assert html =~ ~s(data-on-clear="clear")
  end

  test "exposes public enums" do
    assert TreeSelect.tree_select_sizes() == ~w(mini small default large)
    assert TreeSelect.tree_select_statuses() == ~w(error warning)
    assert TreeSelect.tree_select_checked_strategies() == ~w(all parent child)
  end

  defp render_tree_select(overrides) do
    defaults =
      if overrides[:field],
        do: [nodes: nodes()],
        else: [id: "category", name: "category", label: "分类"]

    assigns = Keyword.merge(defaults, nodes: nodes()) |> Keyword.merge(overrides)
    render_component(&TreeSelect.tree_select/1, assigns)
  end

  defp nodes do
    [
      %{
        key: "documents",
        label: "文档",
        children: [%{key: "guides", label: "指南"}]
      },
      %{key: "downloads", label: "下载"}
    ]
  end
end
