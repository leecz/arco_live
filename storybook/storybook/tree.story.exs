defmodule ArcoLive.Storybook.Tree do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  def function, do: &ArcoLive.ar_tree/1
  def container, do: {:div, class: "ar-storybook-tree-catalog"}

  def variations do
    [
      %Variation{
        id: :basic,
        attributes: %{
          nodes: nodes(),
          expanded_keys: ["documents"],
          selected_keys: ["guides"],
          on_expand: "expand",
          on_select: "select"
        }
      },
      %Variation{
        id: :multiple_checkable,
        description: "多选、父子联动和半选状态",
        attributes: %{
          nodes: nodes(),
          expanded_keys: ["documents"],
          selected_keys: ["documents", "downloads"],
          checked_keys: ["documents"],
          multiple: true,
          checkable: true,
          on_expand: "expand",
          on_select: "select",
          on_check: "check"
        }
      },
      %Variation{
        id: :show_line,
        description: "显示层级连接线和加减号展开图标",
        attributes: %{
          nodes: nodes(),
          expanded_keys: ["documents"],
          show_line: true
        }
      },
      %Variation{
        id: :strict_check,
        description: "父子独立复选，事件仅返回叶子节点",
        attributes: %{
          nodes: nodes(),
          expanded_keys: ["documents"],
          checked_keys: ["documents"],
          checkable: true,
          check_strictly: true,
          checked_strategy: "child",
          on_check: "check"
        }
      },
      %Variation{
        id: :click_actions,
        description: "点击节点同时展开、选中并复选",
        attributes: %{
          nodes: nodes(),
          checkable: true,
          action_on_click: ["select", "check", "expand"],
          on_expand: "expand",
          on_select: "select",
          on_check: "check"
        }
      },
      %Variation{
        id: :custom_node,
        description: "自定义节点内容，接收规范化节点数据",
        attributes: %{nodes: nodes(), expanded_keys: ["documents"]},
        slots: ["<:node :let={node}>{node.label}（层级 {node.level}）</:node>"]
      },
      %Variation{
        id: :async_loading,
        description: "is_leaf: false 的节点展开时请求子节点",
        attributes: %{
          nodes: [%{key: "remote", label: "远程节点", is_leaf: false}],
          loading_keys: [],
          on_load_more: "load"
        }
      },
      %Variation{
        id: :draggable,
        description: "专用手柄拖放，也支持 Alt+上下方向键发送放置事件",
        attributes: %{
          nodes: nodes(),
          expanded_keys: ["documents"],
          draggable: true,
          on_drag_start: "drag_start",
          on_drag_end: "drag_end",
          on_drop: "drop"
        }
      },
      %VariationGroup{
        id: :sizes,
        description: "mini、small、default、large",
        variations:
          for size <- ArcoLive.Tree.tree_sizes() do
            %Variation{
              id: String.to_atom(size),
              attributes: %{
                nodes: nodes(),
                expanded_keys: ["documents"],
                size: size
              }
            }
          end
      },
      %Variation{
        id: :disabled,
        description: "禁用节点不可选择或复选，但仍可展开父节点",
        attributes: %{nodes: nodes(), expanded_keys: ["documents"]}
      },
      %Variation{
        id: :rtl,
        attributes: %{
          nodes: nodes(),
          expanded_keys: ["documents"],
          selected_keys: ["guides"],
          dir: "rtl",
          "aria-label": "文件树"
        }
      }
    ]
  end

  defp nodes do
    [
      %{
        key: "documents",
        label: "文档",
        icon: "folder",
        children: [
          %{key: "guides", label: "指南", icon: "file"},
          %{key: "disabled", label: "不可用", disabled: true, icon: "file"}
        ]
      },
      %{key: "downloads", label: "下载", icon: "folder"}
    ]
  end
end
