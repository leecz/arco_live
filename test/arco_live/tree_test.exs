defmodule ArcoLive.TreeTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias ArcoLive.Tree

  test "renders nested tree semantics and collapsed groups" do
    html = render_tree()

    assert html =~ ~s(id="files")
    assert html =~ ~s(role="tree")
    assert html =~ ~s(phx-hook="ArcoLiveTree")
    assert Enum.count(Regex.scan(~r/role="treeitem"/, html)) == 4
    assert html =~ ~s(role="group")
    assert html =~ ~r/id="files-node-0-group"[^>]*hidden/
    assert html =~ "文档"
    assert html =~ "指南"
    assert html =~ "下载"
    assert html =~ ~s(data-size="default")
  end

  test "renders expansion, selection, checks, and events" do
    html =
      render_tree(
        expanded_keys: ["documents"],
        selected_keys: ["guides"],
        checked_keys: ["documents", "downloads"],
        checkable: true,
        multiple: true,
        on_expand: "expand-node",
        on_select: "select-node",
        on_check: "check-node"
      )

    refute html =~ ~r/id="files-node-0-group"[^>]*hidden/
    assert html =~ ~r/aria-selected="true"[^>]*data-key="guides"/
    assert Enum.count(Regex.scan(~r/type="checkbox"/, html)) == 4
    assert Enum.count(Regex.scan(~r/checked/, html)) >= 2
    assert html =~ ~s(data-on-expand="expand-node")
    assert html =~ ~s(data-on-select="select-node")
    assert html =~ ~s(data-on-check="check-node")
    assert html =~ ~s(aria-multiselectable="true")
  end

  test "supports disabled nodes, sizes, non-block labels, and RTL" do
    html =
      render_tree(
        size: "small",
        block_node: false,
        dir: "rtl",
        "aria-label": "文件树"
      )

    assert html =~ ~s(data-size="small")
    assert html =~ ~s(dir="rtl")
    assert html =~ ~s(aria-label="文件树")
    assert html =~ ~r/disabled[^>]*data-key="disabled"/
    refute html =~ ~r/data-key="guides"[^>]*data-block/
  end

  test "shows connection lines and plus/minus icons" do
    html = render_tree(show_line: true, expanded_keys: ["documents"])

    assert html =~ ~s(ar-tree-show-line)
    assert html =~ ~s(ar-tree-switcher)
  end

  test "cascades checks and derives parent half-checked state" do
    html = render_tree(checkable: true, checked_keys: ["guides"])

    assert html =~ ~r/data-indeterminate[^>]*data-key="documents"/
    assert html =~ ~r/checked[^>]*data-key="guides"/

    strict = render_tree(checkable: true, check_strictly: true, checked_keys: ["documents"])
    refute strict =~ ~r/<input[^>]*\schecked[\s>][^>]*data-key="guides"/
  end

  test "supports custom field names and expands ancestors" do
    nodes = [
      %{
        id: "root",
        name: "根节点",
        nodes: [%{id: "child", name: "子节点"}]
      }
    ]

    html =
      render_tree(
        nodes: nodes,
        field_names: %{key: :id, title: :name, children: :nodes},
        expanded_keys: ["child"]
      )

    assert html =~ "根节点"
    assert html =~ "子节点"
    refute html =~ ~r/id="files-node-0-group"[^>]*hidden/

    without_parent =
      render_tree(
        nodes: nodes,
        field_names: %{key: :id, title: :name, children: :nodes},
        expanded_keys: ["child"],
        auto_expand_parent: false
      )

    assert without_parent =~ ~r/id="files-node-0-group"[^>]*hidden/
  end

  test "supports click actions and custom node slots" do
    html =
      render_tree(
        checkable: true,
        action_on_click: ["select", "check", "expand"],
        node: [
          %{
            __slot__: :node,
            inner_block: fn _, node -> "自定义 #{node.label}" end
          }
        ]
      )

    assert html =~ ~s(data-action-on-click="select,check,expand")
    assert html =~ "自定义 文档"
  end

  test "renders asynchronous loading and drag configuration" do
    nodes = [%{key: "remote", label: "远程节点", is_leaf: false}]

    html =
      render_tree(
        nodes: nodes,
        loading_keys: ["remote"],
        draggable: true,
        on_load_more: "load-children",
        on_drag_start: "drag-start",
        on_drag_end: "drag-end",
        on_drop: "drop-node"
      )

    assert html =~ ~s(aria-busy="true")
    assert html =~ ~s(data-on-load-more="load-children")
    assert html =~ ~s(data-load-more)
    assert html =~ ~s(draggable="true")
    assert html =~ ~s(aria-keyshortcuts="Alt+ArrowUp Alt+ArrowDown")
    assert html =~ ~s(data-on-drop="drop-node")
    assert html =~ ~s(id="files-node-0-group")
  end

  test "exposes checked strategy enums" do
    assert Tree.checked_strategies() == ~w(all parent child)
  end

  test "validates required and unique keys" do
    assert_raise ArgumentError, ~r/require a key/, fn ->
      render_tree(nodes: [%{label: "缺少 key"}])
    end

    assert_raise ArgumentError, ~r/must be unique/, fn ->
      render_tree(nodes: [%{key: "same", label: "一"}, %{key: "same", label: "二"}])
    end
  end

  test "exposes public enums" do
    assert Tree.tree_sizes() == ~w(mini small default large)
  end

  defp render_tree(overrides \\ []) do
    assigns =
      [id: "files", nodes: nodes()]
      |> Keyword.merge(overrides)

    render_component(&Tree.tree/1, assigns)
  end

  defp nodes do
    [
      %{
        key: "documents",
        label: "文档",
        children: [
          %{key: "guides", label: "指南"},
          %{key: "disabled", label: "不可用", disabled: true}
        ]
      },
      %{key: "downloads", label: "下载"}
    ]
  end
end
